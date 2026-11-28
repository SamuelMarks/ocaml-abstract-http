/**
 * @file mock_loopback_server.c
 * @brief Strict ISO C89 implementation of `mock_loopback_server.h` supporting
 * `/echo`, `/chunked`, `/redirect/<n>`, `/redirect/loop`, `/flaky/<n>`,
 * `/cookies`, `/multipart`, `/oauth2/token`..`introspect`, `/ws` (RFC 6455
 * SHA-1 + Base64),
 * `/sse` (`text/event-stream`), and `/hang`.
 */
#if !defined(_POSIX_C_SOURCE) && !defined(_WIN32)
#define _POSIX_C_SOURCE 200112L
#endif

#include "mock_loopback_server.h"

#include <ctype.h>
#include <errno.h>
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>

#if defined(_WIN32)
#include <winsock2.h>
#include <ws2tcpip.h>
#define CAH_CLOSE_SOCK(s) closesocket((SOCKET)(s))
#else
#include <arpa/inet.h>
#include <netinet/in.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <unistd.h>
#define CAH_CLOSE_SOCK(s) close(s)
#endif

/** @brief Active loopback server state. */
struct CahLoopbackServer {
  int listen_fd;           /**< Bound `127.0.0.1` listening socket. */
  int port;                /**< Ephemeral TCP port assigned by OS. */
  volatile int stop_flag;  /**< Non-zero when shutting down. */
  pthread_t accept_thread; /**< Background accept-loop thread. */
  pthread_mutex_t mtx;     /**< Protects `flaky_hits` and `active_clients`. */
  pthread_cond_t cond;     /**< Signals when `active_clients` reaches `0`. */
  int flaky_hits;          /**< Current hit counter for `/flaky/<n>`. */
  int active_clients;      /**< Count of in-flight client worker threads. */
};

/** @brief Per-connection worker thread argument. */
struct CahClientJob {
  struct CahLoopbackServer *srv; /**< Owning server instance. */
  int fd;                        /**< Connected client socket FD. */
};

/* --- Minimal Pure C89 SHA-1 & Base64 for RFC 6455 `Sec-WebSocket-Accept` ---
 */

/**
 * @brief 32-bit left rotation helper for SHA-1.
 * @param v 32-bit unsigned word.
 * @param bits Bit shift (`1..31`).
 * @return Rotated 32-bit word.
 */
static unsigned int sha1_rol(unsigned int v, unsigned int bits) {
  return ((v << bits) | (v >> (32u - bits))) & 0xFFFFFFFFu;
}

/**
 * @brief Processes one 64-byte SHA-1 block into `state[0..4]`.
 * @param state 5-word SHA-1 state array.
 * @param block 64-byte input block.
 */
static void sha1_transform(unsigned int state[5],
                           const unsigned char block[64]) {
  unsigned int w[80];
  unsigned int a, b, c, d, e;
  int i;
  for (i = 0; i < 16; i++) {
    w[i] = ((unsigned int)block[i * 4] << 24u) |
           ((unsigned int)block[i * 4 + 1] << 16u) |
           ((unsigned int)block[i * 4 + 2] << 8u) |
           ((unsigned int)block[i * 4 + 3]);
  }
  for (i = 16; i < 80; i++) {
    w[i] = sha1_rol(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1u);
  }
  a = state[0];
  b = state[1];
  c = state[2];
  d = state[3];
  e = state[4];
  for (i = 0; i < 80; i++) {
    unsigned int f, k, temp;
    if (i < 20) {
      f = (b & c) | ((~b & 0xFFFFFFFFu) & d);
      k = 0x5A827999u;
    } else if (i < 40) {
      f = b ^ c ^ d;
      k = 0x6ED9EBA1u;
    } else if (i < 60) {
      f = (b & c) | (b & d) | (c & d);
      k = 0x8F1BBCDCu;
    } else {
      f = b ^ c ^ d;
      k = 0xCA62C1D6u;
    }
    temp = (sha1_rol(a, 5u) + f + e + k + w[i]) & 0xFFFFFFFFu;
    e = d;
    d = c;
    c = sha1_rol(b, 30u);
    b = a;
    a = temp;
  }
  state[0] = (state[0] + a) & 0xFFFFFFFFu;
  state[1] = (state[1] + b) & 0xFFFFFFFFu;
  state[2] = (state[2] + c) & 0xFFFFFFFFu;
  state[3] = (state[3] + d) & 0xFFFFFFFFu;
  state[4] = (state[4] + e) & 0xFFFFFFFFu;
}

/**
 * @brief Computes 20-byte SHA-1 digest over `len` bytes at `data`.
 * @param data Input bytes.
 * @param len Input byte count (`< 512` for handshake keys).
 * @param out20 20-byte output digest buffer.
 */
static void sha1_compute(const unsigned char *data, size_t len,
                         unsigned char out20[20]) {
  unsigned int state[5];
  unsigned char pad[128];
  size_t total_blocks;
  size_t bit_len = len * 8u;
  size_t pad_len;
  int i;
  state[0] = 0x67452301u;
  state[1] = 0xEFCDAB89u;
  state[2] = 0x98BADCFEu;
  state[3] = 0x10325476u;
  state[4] = 0xC3D2E1F0u;
  while (len >= 64u) {
    sha1_transform(state, data);
    data += 64u;
    len -= 64u;
  }
  memset(pad, 0, sizeof(pad));
  if (len > 0u) {
    memcpy(pad, data, len);
  }
  pad[len] = 0x80u;
  total_blocks = (len + 9u <= 64u) ? 1u : 2u;
  pad_len = total_blocks * 64u;
  pad[pad_len - 4u] = (unsigned char)((bit_len >> 24u) & 0xFFu);
  pad[pad_len - 3u] = (unsigned char)((bit_len >> 16u) & 0xFFu);
  pad[pad_len - 2u] = (unsigned char)((bit_len >> 8u) & 0xFFu);
  pad[pad_len - 1u] = (unsigned char)(bit_len & 0xFFu);
  sha1_transform(state, pad);
  if (total_blocks == 2u) {
    sha1_transform(state, pad + 64u);
  }
  for (i = 0; i < 5; i++) {
    out20[i * 4] = (unsigned char)((state[i] >> 24u) & 0xFFu);
    out20[i * 4 + 1] = (unsigned char)((state[i] >> 16u) & 0xFFu);
    out20[i * 4 + 2] = (unsigned char)((state[i] >> 8u) & 0xFFu);
    out20[i * 4 + 3] = (unsigned char)(state[i] & 0xFFu);
  }
}

/**
 * @brief Base64-encodes `len` bytes from `in` into `out`.
 * @param in Source byte buffer.
 * @param len Source byte length.
 * @param out Destination NUL-terminated char buffer.
 */
static void base64_encode(const unsigned char *in, size_t len, char *out) {
  static const char tbl[] =
      "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
  size_t i = 0u;
  size_t o = 0u;
  while (i < len) {
    unsigned int b0 = in[i++];
    unsigned int b1 = (i < len) ? in[i++] : 0u;
    unsigned int b2 = (i < len) ? in[i++] : 0u;
    unsigned int triple = (b0 << 16u) | (b1 << 8u) | b2;
    out[o++] = tbl[(triple >> 18u) & 0x3Fu];
    out[o++] = tbl[(triple >> 12u) & 0x3Fu];
    out[o++] = (i > len + 1u) ? '=' : tbl[(triple >> 6u) & 0x3Fu];
    out[o++] = (i > len) ? '=' : tbl[triple & 0x3Fu];
  }
  /* Fix padding for 20-byte SHA-1 (len % 3 == 2 -> 1 '=' pad) */
  if (len % 3u == 1u) {
    out[o - 2u] = '=';
    out[o - 1u] = '=';
  } else if (len % 3u == 2u) {
    out[o - 1u] = '=';
  }
  out[o] = '\0';
}

/* --- Socket & HTTP Parsing Helpers --- */

/**
 * @brief Writes all `len` bytes to `fd`.
 * @param fd Connected socket descriptor.
 * @param buf Source buffer.
 * @param len Byte count.
 * @return `0` on success, `-1` on write error.
 */
/**
 * @brief Waits until `fd` is readable or `*stop_flag` becomes non-zero.
 * @param fd Connected socket descriptor.
 * @param stop_flag Server stop flag.
 * @return `0` when readable, `-1` if stopped or on select error.
 */
static int wait_readable_until_stop(int fd, const volatile int *stop_flag) {
  while (stop_flag == NULL || !*stop_flag) {
    fd_set rfds;
    struct timeval tv;
    int rc;
    FD_ZERO(&rfds);
    FD_SET(fd, &rfds);
    tv.tv_sec = 0;
    tv.tv_usec = 25000;
    rc = select(fd + 1, &rfds, NULL, NULL, &tv);
    if (rc > 0) {
      return 0;
    }
    if (rc < 0 && errno != EINTR) {
      return -1;
    }
  }
  return -1;
}

static int send_all(int fd, const void *buf, size_t len) {
  const char *p = (const char *)buf;
  size_t rem = len;
  while (rem > 0u) {
    int chunk = rem > 65536u ? 65536 : (int)rem;
    int n = (int)send(fd, p, (size_t)chunk, 0);
    if (n <= 0) {
      if (n < 0 && errno == EINTR) {
        continue;
      }
      return -1;
    }
    p += (size_t)n;
    rem -= (size_t)n;
  }
  return 0;
}

/**
 * @brief Reads exactly `len` bytes from `fd` unless `*stop_flag` is set.
 * @param fd Connected socket descriptor.
 * @param stop_flag Server stop flag.
 * @param buf Destination buffer.
 * @param len Exact byte count.
 * @return `0` on success, `-1` on EOF/stop/error.
 */
static int recv_exact(int fd, const volatile int *stop_flag, unsigned char *buf,
                      size_t len) {
  size_t got = 0u;
  while (got < len) {
    int want = (len - got) > 65536u ? 65536 : (int)(len - got);
    int n;
    if (wait_readable_until_stop(fd, stop_flag) != 0) {
      return -1;
    }
    n = (int)recv(fd, (char *)(buf + got), (size_t)want, 0);
    if (n <= 0) {
      if (n < 0 && errno == EINTR) {
        continue;
      }
      return -1;
    }
    got += (size_t)n;
  }
  return 0;
}

/**
 * @brief Case-insensitive prefix match over `n` ASCII characters.
 * @param a First string.
 * @param b Second string.
 * @param n Byte count.
 * @return `1` if equal ignoring ASCII case, else `0`.
 */
static int strncaseeq(const char *a, const char *b, size_t n) {
  size_t i;
  for (i = 0u; i < n; i++) {
    int ca = tolower((unsigned char)a[i]);
    int cb = tolower((unsigned char)b[i]);
    if (ca != cb) {
      return 0;
    }
    if (ca == '\0') {
      return 1;
    }
  }
  return 1;
}

/**
 * @brief Extracts a trimmed HTTP header value from raw header block `hdrs`.
 * @param hdrs NUL-terminated raw request header block.
 * @param name Header field name (without colon).
 * @param out Destination buffer.
 * @param cap Destination capacity.
 * @return `1` if found, `0` if absent.
 */
static int find_header(const char *hdrs, const char *name, char *out,
                       size_t cap) {
  size_t nlen = strlen(name);
  const char *p = strchr(hdrs, '\n');
  out[0] = '\0';
  while (p != NULL) {
    const char *line = p + 1;
    const char *eol = strchr(line, '\n');
    if (strncaseeq(line, name, nlen) && line[nlen] == ':') {
      const char *val = line + nlen + 1;
      size_t vlen;
      while (*val == ' ' || *val == '\t') {
        val++;
      }
      vlen = (eol != NULL) ? (size_t)(eol - val) : strlen(val);
      while (vlen > 0u && (val[vlen - 1u] == '\r' || val[vlen - 1u] == ' ' ||
                           val[vlen - 1u] == '\t')) {
        vlen--;
      }
      if (vlen >= cap) {
        vlen = cap - 1u;
      }
      memcpy(out, val, vlen);
      out[vlen] = '\0';
      return 1;
    }
    p = eol;
  }
  return 0;
}

/**
 * @brief Sends a complete HTTP/1.1 response with optional extra headers and
 * binary body.
 * @param fd Client socket.
 * @param status_line Status phrase (e.g. `"200 OK"`).
 * @param extra_hdrs Extra `"Key: Value\r\n"` headers (or `""`).
 * @param is_head `1` when request method was `HEAD` (suppresses body bytes).
 * @param body Binary body pointer (or `NULL`).
 * @param body_len Exact body byte count.
 */
static void send_http_response(int fd, const char *status_line,
                               const char *extra_hdrs, int is_head,
                               const void *body, size_t body_len) {
  char head[4096];
  int hlen = sprintf(head,
                     "HTTP/1.1 %.128s\r\n"
                     "Connection: close\r\n"
                     "Content-Length: %lu\r\n"
                     "%.2048s\r\n",
                     status_line, (unsigned long)body_len, extra_hdrs);
  if (hlen > 0) {
    (void)send_all(fd, head, (size_t)hlen);
  }
  if (!is_head && body != NULL && body_len > 0u) {
    (void)send_all(fd, body, body_len);
  }
}

/* --- RFC 6455 WebSocket Session Handler (`/ws`) --- */

/**
 * @brief Sends one unmasked server-to-client WebSocket frame.
 * @param fd Client socket.
 * @param fin_and_op First header byte (`(fin ? 0x80 : 0) | opcode`).
 * @param payload Frame payload bytes.
 * @param len Frame payload length.
 * @return `0` on success, `-1` on error.
 */
static int ws_send_server_frame(int fd, unsigned char fin_and_op,
                                const unsigned char *payload, size_t len) {
  unsigned char hdr[10];
  size_t hlen = 2u;
  hdr[0] = fin_and_op;
  if (len < 126u) {
    hdr[1] = (unsigned char)len;
  } else if (len <= 65535u) {
    hdr[1] = 126u;
    hdr[2] = (unsigned char)((len >> 8u) & 0xFFu);
    hdr[3] = (unsigned char)(len & 0xFFu);
    hlen = 4u;
  } else {
    size_t k;
    hdr[1] = 127u;
    for (k = 0u; k < 8u; k++) {
      hdr[2u + k] = (unsigned char)((len >> ((7u - k) * 8u)) & (size_t)0xFFu);
    }
    hlen = 10u;
  }
  if (send_all(fd, hdr, hlen) != 0) {
    return -1;
  }
  if (len > 0u && payload != NULL) {
    return send_all(fd, payload, len);
  }
  return 0;
}

/**
 * @brief Upgrades `/ws` to RFC 6455 and runs frame echo/ping/close loop.
 * @param srv Owning server.
 * @param fd Client socket.
 * @param raw_hdrs Raw HTTP upgrade headers.
 */
static void handle_websocket(struct CahLoopbackServer *srv, int fd,
                             const char *raw_hdrs) {
  char ws_key[128];
  char ws_proto[128];
  char combined[256];
  unsigned char sha[20];
  char accept_b64[64];
  char resp[512];
  int rlen;

  if (!find_header(raw_hdrs, "Sec-WebSocket-Key", ws_key, sizeof(ws_key))) {
    send_http_response(fd, "400 Bad Request", "", 0, "missing key", 11u);
    return;
  }
  sprintf(combined, "%.127s258EAFA5-E914-47DA-95CA-C5AB0DC85B11", ws_key);
  sha1_compute((const unsigned char *)combined, strlen(combined), sha);
  base64_encode(sha, 20u, accept_b64);

  if (find_header(raw_hdrs, "Sec-WebSocket-Protocol", ws_proto,
                  sizeof(ws_proto))) {
    char *comma = strchr(ws_proto, ',');
    if (comma != NULL) {
      *comma = '\0';
    }
    rlen = sprintf(resp,
                   "HTTP/1.1 101 Switching Protocols\r\n"
                   "Upgrade: websocket\r\n"
                   "Connection: Upgrade\r\n"
                   "Sec-WebSocket-Accept: %.63s\r\n"
                   "Sec-WebSocket-Protocol: %.127s\r\n\r\n",
                   accept_b64, ws_proto);
  } else {
    rlen = sprintf(resp,
                   "HTTP/1.1 101 Switching Protocols\r\n"
                   "Upgrade: websocket\r\n"
                   "Connection: Upgrade\r\n"
                   "Sec-WebSocket-Accept: %.63s\r\n\r\n",
                   accept_b64);
  }
  if (send_all(fd, resp, (size_t)rlen) != 0) {
    return;
  }

  while (!srv->stop_flag) {
    unsigned char hdr2[2];
    unsigned char fin_bit;
    unsigned char opcode;
    int masked;
    size_t plen;
    unsigned char mask_key[4];
    unsigned char *payload = NULL;
    size_t i;

    if (recv_exact(fd, &srv->stop_flag, hdr2, 2u) != 0) {
      break;
    }
    fin_bit = (unsigned char)(hdr2[0] & 0x80u);
    opcode = (unsigned char)(hdr2[0] & 0x0Fu);
    masked = (hdr2[1] & 0x80u) != 0u;
    plen = (size_t)(hdr2[1] & 0x7Fu);
    if (plen == 126u) {
      unsigned char ext2[2];
      if (recv_exact(fd, &srv->stop_flag, ext2, 2u) != 0) {
        break;
      }
      plen = ((size_t)ext2[0] << 8u) | (size_t)ext2[1];
    } else if (plen == 127u) {
      unsigned char ext8[8];
      size_t k;
      if (recv_exact(fd, &srv->stop_flag, ext8, 8u) != 0) {
        break;
      }
      plen = 0u;
      for (k = 0u; k < 8u; k++) {
        plen = (plen << 8u) | (size_t)ext8[k];
      }
    }
    if (masked) {
      if (recv_exact(fd, &srv->stop_flag, mask_key, 4u) != 0) {
        break;
      }
    }
    if (plen > 0u) {
      payload = (unsigned char *)malloc(plen);
      if (payload == NULL) {
        break;
      }
      if (recv_exact(fd, &srv->stop_flag, payload, plen) != 0) {
        free(payload);
        break;
      }
      if (masked) {
        for (i = 0u; i < plen; i++) {
          payload[i] = (unsigned char)(payload[i] ^ mask_key[i & 3u]);
        }
      }
    }

    if (opcode == 0x8u) {
      /* Close frame: echo status payload and terminate */
      (void)ws_send_server_frame(fd, 0x88u, payload, plen);
      free(payload);
      break;
    } else if (opcode == 0x9u) {
      /* Ping -> Pong */
      if (ws_send_server_frame(fd, 0x8Au, payload, plen) != 0) {
        free(payload);
        break;
      }
    } else if (opcode == 0xAu) {
      /* Pong -> ignore */
    } else {
      /* Text / Binary / Continuation */
      if (opcode == 0x1u && plen == 11u &&
          memcmp(payload, "server-ping", 11u) == 0) {
        static const unsigned char ping_msg[] = "ping";
        (void)ws_send_server_frame(fd, 0x89u, ping_msg, 4u);
      }
      if (ws_send_server_frame(fd, (unsigned char)(fin_bit | opcode), payload,
                               plen) != 0) {
        free(payload);
        break;
      }
    }
    free(payload);
  }
}

/* --- Per-Connection HTTP Dispatcher --- */

/**
 * @brief Reads a chunked HTTP/1.1 request body into a heap buffer.
 * @param fd Client socket.
 * @param initial Initial buffered bytes after `\r\n\r\n`.
 * @param init_len Initial byte count.
 * @param out_body Output receiving heap body buffer.
 * @param out_len Output receiving decoded body byte count.
 * @return `0` on success, `-1` on malformed framing.
 */
static int read_chunked_request_body(int fd, const unsigned char *initial,
                                     size_t init_len, unsigned char **out_body,
                                     size_t *out_len) {
  unsigned char *raw = (unsigned char *)malloc(init_len + 4096u);
  size_t raw_len = init_len;
  size_t raw_cap = init_len + 4096u;
  unsigned char *decoded = (unsigned char *)malloc(4096u);
  size_t dec_len = 0u;
  size_t dec_cap = 4096u;
  size_t pos = 0u;

  if (raw == NULL || decoded == NULL) {
    free(raw);
    free(decoded);
    return -1;
  }
  if (init_len > 0u) {
    memcpy(raw, initial, init_len);
  }
  for (;;) {
    char *crlf;
    unsigned long chunk_sz;
    size_t line_end_idx;
    while ((crlf = (char *)memchr(raw + pos, '\n', raw_len - pos)) == NULL) {
      int n;
      if (raw_len + 1024u > raw_cap) {
        raw_cap *= 2u;
        raw = (unsigned char *)realloc(raw, raw_cap);
      }
      n = (int)recv(fd, (char *)(raw + raw_len), 1024u, 0);
      if (n <= 0) {
        free(raw);
        free(decoded);
        return -1;
      }
      raw_len += (size_t)n;
    }
    line_end_idx = (size_t)((unsigned char *)crlf - raw) + 1u;
    chunk_sz = strtoul((const char *)(raw + pos), NULL, 16);
    pos = line_end_idx;
    if (chunk_sz == 0ul) {
      break;
    }
    while (raw_len - pos < (size_t)chunk_sz + 2u) {
      int n;
      if (raw_len + (size_t)chunk_sz + 64u > raw_cap) {
        raw_cap = raw_len + (size_t)chunk_sz + 1024u;
        raw = (unsigned char *)realloc(raw, raw_cap);
      }
      n = (int)recv(fd, (char *)(raw + raw_len), 1024u, 0);
      if (n <= 0) {
        free(raw);
        free(decoded);
        return -1;
      }
      raw_len += (size_t)n;
    }
    if (dec_len + (size_t)chunk_sz > dec_cap) {
      dec_cap = (dec_len + (size_t)chunk_sz) * 2u + 64u;
      decoded = (unsigned char *)realloc(decoded, dec_cap);
    }
    memcpy(decoded + dec_len, raw + pos, (size_t)chunk_sz);
    dec_len += (size_t)chunk_sz;
    pos += (size_t)chunk_sz + 2u;
  }
  free(raw);
  *out_body = decoded;
  *out_len = dec_len;
  return 0;
}

/**
 * @brief Handles one accepted loopback client connection.
 * @param arg Pointer to `struct CahClientJob`.
 * @return Always `NULL`.
 */
static void *client_worker_thread(void *arg) {
  struct CahClientJob *job = (struct CahClientJob *)arg;
  struct CahLoopbackServer *srv = job->srv;
  int fd = job->fd;
  unsigned char buf[16384];
  size_t used = 0u;
  size_t hdr_end = 0u;
  char method[16];
  char path[512];
  char hdr_block[8192];
  char cl_val[64];
  char te_val[64];
  unsigned char *body = NULL;
  size_t body_len = 0u;
  int is_head = 0;

  free(job);

  /* 1. Read until `\r\n\r\n` */
  while (used + 1u < sizeof(buf)) {
    int n;
    size_t i;
    if (wait_readable_until_stop(fd, &srv->stop_flag) != 0) {
      goto done;
    }
    n = (int)recv(fd, (char *)(buf + used), sizeof(buf) - 1u - used, 0);
    if (n <= 0) {
      if (n < 0 && errno == EINTR) {
        continue;
      }
      goto done;
    }
    used += (size_t)n;
    buf[used] = '\0';
    for (i = 0u; i + 3u < used; i++) {
      if (buf[i] == '\r' && buf[i + 1u] == '\n' && buf[i + 2u] == '\r' &&
          buf[i + 3u] == '\n') {
        hdr_end = i + 4u;
        break;
      }
    }
    if (hdr_end > 0u) {
      break;
    }
  }
  if (hdr_end == 0u) {
    goto done;
  }

  {
    size_t hcopy =
        hdr_end < sizeof(hdr_block) ? hdr_end : sizeof(hdr_block) - 1u;
    memcpy(hdr_block, buf, hcopy);
    hdr_block[hcopy] = '\0';
  }
  method[0] = '\0';
  path[0] = '\0';
  (void)sscanf(hdr_block, "%15s %511s", method, path);
  is_head = (strcmp(method, "HEAD") == 0);

  {
    char exp_val[64];
    if (find_header(hdr_block, "Expect", exp_val, sizeof(exp_val)) &&
        strstr(exp_val, "100-continue") != NULL) {
      static const char cont_resp[] = "HTTP/1.1 100 Continue\r\n\r\n";
      (void)send_all(fd, cont_resp, sizeof(cont_resp) - 1u);
    }
  }

  /* 2. Read request body (`Content-Length` or `Transfer-Encoding: chunked`) */
  if (find_header(hdr_block, "Transfer-Encoding", te_val, sizeof(te_val)) &&
      strstr(te_val, "chunked") != NULL) {
    if (read_chunked_request_body(fd, buf + hdr_end, used - hdr_end, &body,
                                  &body_len) != 0) {
      goto done;
    }
  } else if (find_header(hdr_block, "Content-Length", cl_val, sizeof(cl_val))) {
    size_t cl = (size_t)strtoul(cl_val, NULL, 10);
    size_t already = used - hdr_end;
    body_len = cl;
    if (cl > 0u) {
      body = (unsigned char *)malloc(cl + 1u);
      if (body == NULL) {
        goto done;
      }
      if (already >= cl) {
        memcpy(body, buf + hdr_end, cl);
      } else {
        if (already > 0u) {
          memcpy(body, buf + hdr_end, already);
        }
        if (recv_exact(fd, &srv->stop_flag, body + already, cl - already) !=
            0) {
          goto done;
        }
      }
      body[cl] = '\0';
    }
  }

  /* 3. Route request */
  if (strncmp(path, "/ws", 3u) == 0) {
    handle_websocket(srv, fd, hdr_block);
  } else if (strncmp(path, "/sse", 4u) == 0) {
    char last_id[128];
    char sse_hdr[] = "HTTP/1.1 200 OK\r\n"
                     "Content-Type: text/event-stream\r\n"
                     "Cache-Control: no-cache\r\n"
                     "Connection: close\r\n\r\n";
    (void)send_all(fd, sse_hdr, strlen(sse_hdr));
    if (find_header(hdr_block, "Last-Event-ID", last_id, sizeof(last_id))) {
      char ev[256];
      int elen = sprintf(
          ev, "id: evt-2\nevent: resumed\ndata: after-%.127s\n\n", last_id);
      if (elen > 0) {
        (void)send_all(fd, ev, (size_t)elen);
      }
    } else {
      static const char stream_payload[] = "\xEF\xBB\xBF: comment-heartbeat\n\n"
                                           "data: \n\n"
                                           "retry: 50\n"
                                           "id: evt-1\n"
                                           "event: greeting\n"
                                           "data: line1\n"
                                           "data: line2\n\n"
                                           "data: default-msg\n\n";
      (void)send_all(fd, stream_payload, sizeof(stream_payload) - 1u);
    }
  } else if (strncmp(path, "/chunked", 8u) == 0) {
    static const char chunk_resp[] =
        "HTTP/1.1 200 OK\r\n"
        "Transfer-Encoding: chunked\r\n"
        "Content-Type: application/octet-stream\r\n"
        "Connection: close\r\n\r\n"
        "5\r\nhello\r\n"
        "1\r\n \r\n"
        "5\r\nworld\r\n"
        "0\r\n\r\n";
    (void)send_all(fd, chunk_resp, sizeof(chunk_resp) - 1u);
  } else if (strcmp(path, "/redirect/loop") == 0) {
    char loc[256];
    sprintf(loc, "Location: http://127.0.0.1:%d/redirect/loop\r\n", srv->port);
    send_http_response(fd, "302 Found", loc, is_head, "", 0u);
  } else if (strncmp(path, "/redirect/", 10u) == 0) {
    int n = atoi(path + 10);
    char loc[256];
    if (n > 1) {
      sprintf(loc, "Location: http://127.0.0.1:%d/redirect/%d\r\n", srv->port,
              n - 1);
    } else {
      sprintf(loc, "Location: http://127.0.0.1:%d/echo\r\n", srv->port);
    }
    send_http_response(fd, "302 Found", loc, is_head, "", 0u);
  } else if (strncmp(path, "/flaky/", 7u) == 0) {
    int fail_n = atoi(path + 7);
    int cur;
    pthread_mutex_lock(&srv->mtx);
    cur = srv->flaky_hits;
    srv->flaky_hits++;
    pthread_mutex_unlock(&srv->mtx);
    if (cur < fail_n) {
      send_http_response(fd, "503 Service Unavailable", "Retry-After: 0\r\n",
                         is_head, "transient", 9u);
    } else {
      send_http_response(fd, "200 OK", "X-Flaky-Attempts: ok\r\n", is_head,
                         "recovered", 9u);
    }
  } else if (strncmp(path, "/cookies/set", 12u) == 0) {
    static const char set_ck[] =
        "Set-Cookie: sid=xyz789; Path=/; HttpOnly\r\n"
        "Set-Cookie: mode=strict; Path=/; SameSite=Strict\r\n";
    send_http_response(fd, "200 OK", set_ck, is_head, "cookies-set", 11u);
  } else if (strncmp(path, "/cookies", 8u) == 0) {
    char ck[512];
    char extra[600];
    (void)find_header(hdr_block, "Cookie", ck, sizeof(ck));
    sprintf(extra, "X-Received-Cookie: %.511s\r\n", ck);
    send_http_response(fd, "200 OK", extra, is_head, ck, strlen(ck));
  } else if (strncmp(path, "/multipart", 10u) == 0) {
    char ctype[256];
    char extra[256];
    int valid = 0;
    if (find_header(hdr_block, "Content-Type", ctype, sizeof(ctype)) &&
        strstr(ctype, "multipart/form-data") != NULL && body != NULL &&
        body_len > 0u) {
      valid = 1;
    }
    sprintf(extra, "X-Multipart-Valid: %d\r\nX-Multipart-Bytes: %lu\r\n", valid,
            (unsigned long)body_len);
    send_http_response(fd, valid ? "200 OK" : "400 Bad Request", extra, is_head,
                       body, body_len);
  } else if (strncmp(path, "/oauth2/", 8u) == 0) {
    char auth_hdr[256];
    char extra[512];
    const char *json = "{\"status\":\"ok\"}";
    (void)find_header(hdr_block, "Authorization", auth_hdr, sizeof(auth_hdr));
    sprintf(extra,
            "Content-Type: application/json\r\nX-Received-Auth: %.255s\r\n",
            auth_hdr);
    if (strncmp(path, "/oauth2/token", 13u) == 0) {
      json = "{\"access_token\":\"at_999\",\"token_type\":\"Bearer\","
             "\"expires_in\":3600,\"refresh_token\":\"rt_888\"}";
    } else if (strncmp(path, "/oauth2/device", 14u) == 0) {
      json = "{\"device_code\":\"dc_111\",\"user_code\":\"WXYZ-1234\","
             "\"verification_uri\":\"http://127.0.0.1/verify\",\"interval\":1}";
    } else if (strncmp(path, "/oauth2/introspect", 18u) == 0) {
      json = "{\"active\":true,\"scope\":\"api:read\"}";
    } else if (strncmp(path, "/oauth2/revoke", 14u) == 0) {
      json = "{}";
    }
    send_http_response(fd, "200 OK", extra, is_head, json, strlen(json));
  } else if (strncmp(path, "/hang", 5u) == 0) {
    int ticks = 0;
    while (!srv->stop_flag && ticks < 250) {
      struct timeval tv;
      fd_set rfds;
      FD_ZERO(&rfds);
      FD_SET(fd, &rfds);
      tv.tv_sec = 0;
      tv.tv_usec = 10000;
      if (select(fd + 1, &rfds, NULL, NULL, &tv) > 0) {
        char tmp[16];
        if (recv(fd, tmp, sizeof(tmp), 0) <= 0) {
          break;
        }
      }
      ticks++;
    }
  } else {
    /* Default & `/echo` route: echo method, path, custom header, and binary
     * body */
    char x_hdr[256];
    char auth_hdr[256];
    char extra[1536];
    const void *out_body = body;
    size_t out_len = body_len;
    char summary[600];
    (void)find_header(hdr_block, "X-Test-Header", x_hdr, sizeof(x_hdr));
    (void)find_header(hdr_block, "Authorization", auth_hdr, sizeof(auth_hdr));
    sprintf(extra,
            "X-Echo-Method: %.15s\r\n"
            "X-Echo-Path: %.511s\r\n"
            "X-Echo-Custom: %.255s\r\n"
            "X-Echo-Auth: %.255s\r\n"
            "X-Echo-Body-Len: %lu\r\n",
            method, path, x_hdr, auth_hdr, (unsigned long)body_len);
    if (body_len == 0u) {
      int slen = sprintf(summary, "%.15s %.511s", method, path);
      out_body = summary;
      out_len = slen > 0 ? (size_t)slen : 0u;
    }
    send_http_response(fd, "200 OK", extra, is_head, out_body, out_len);
  }

done:
  free(body);
  (void)CAH_CLOSE_SOCK(fd);
  pthread_mutex_lock(&srv->mtx);
  srv->active_clients--;
  if (srv->active_clients == 0) {
    pthread_cond_broadcast(&srv->cond);
  }
  pthread_mutex_unlock(&srv->mtx);
  return NULL;
}

/**
 * @brief Background accept loop spawning detached worker threads per client.
 * @param arg Pointer to `struct CahLoopbackServer`.
 * @return Always `NULL`.
 */
static void *accept_loop_thread(void *arg) {
  struct CahLoopbackServer *srv = (struct CahLoopbackServer *)arg;
  while (!srv->stop_flag) {
    fd_set rfds;
    struct timeval tv;
    int sel;
    FD_ZERO(&rfds);
    FD_SET(srv->listen_fd, &rfds);
    tv.tv_sec = 0;
    tv.tv_usec = 25000;
    sel = select(srv->listen_fd + 1, &rfds, NULL, NULL, &tv);
    if (sel > 0 && !srv->stop_flag) {
      struct sockaddr_in cli_addr;
      socklen_t cli_len = (socklen_t)sizeof(cli_addr);
      int cfd =
          (int)accept(srv->listen_fd, (struct sockaddr *)&cli_addr, &cli_len);
      if (cfd >= 0) {
        struct CahClientJob *job =
            (struct CahClientJob *)malloc(sizeof(struct CahClientJob));
        if (job != NULL) {
          pthread_t tid;
          pthread_attr_t attr;
          job->srv = srv;
          job->fd = cfd;
          pthread_mutex_lock(&srv->mtx);
          srv->active_clients++;
          pthread_mutex_unlock(&srv->mtx);
          pthread_attr_init(&attr);
          pthread_attr_setdetachstate(&attr, PTHREAD_CREATE_DETACHED);
          if (pthread_create(&tid, &attr, client_worker_thread, job) != 0) {
            pthread_mutex_lock(&srv->mtx);
            srv->active_clients--;
            pthread_mutex_unlock(&srv->mtx);
            free(job);
            (void)CAH_CLOSE_SOCK(cfd);
          }
          pthread_attr_destroy(&attr);
        } else {
          (void)CAH_CLOSE_SOCK(cfd);
        }
      }
    }
  }
  return NULL;
}

int cah_loopback_server_start(struct CahLoopbackServer **out_srv) {
  struct CahLoopbackServer *srv;
  struct sockaddr_in addr;
  socklen_t alen = (socklen_t)sizeof(addr);
  int opt = 1;

  if (out_srv == NULL) {
    return -1;
  }
#if defined(_WIN32)
  {
    WSADATA wsa;
    if (WSAStartup(MAKEWORD(2, 2), &wsa) != 0) {
      return -1;
    }
  }
#else
  (void)signal(SIGPIPE, SIG_IGN);
#endif
  srv =
      (struct CahLoopbackServer *)calloc(1u, sizeof(struct CahLoopbackServer));
  if (srv == NULL) {
    return -1;
  }
  srv->listen_fd = (int)socket(AF_INET, SOCK_STREAM, 0);
  if (srv->listen_fd < 0) {
    free(srv);
    return -1;
  }
  (void)setsockopt(srv->listen_fd, SOL_SOCKET, SO_REUSEADDR, (const char *)&opt,
                   (socklen_t)sizeof(opt));
  memset(&addr, 0, sizeof(addr));
  addr.sin_family = AF_INET;
  addr.sin_addr.s_addr = inet_addr("127.0.0.1");
  addr.sin_port = htons(0);
  if (bind(srv->listen_fd, (struct sockaddr *)&addr, (socklen_t)sizeof(addr)) !=
          0 ||
      listen(srv->listen_fd, 64) != 0 ||
      getsockname(srv->listen_fd, (struct sockaddr *)&addr, &alen) != 0) {
    (void)CAH_CLOSE_SOCK(srv->listen_fd);
    free(srv);
    return -1;
  }
  srv->port = (int)ntohs(addr.sin_port);
  pthread_mutex_init(&srv->mtx, NULL);
  pthread_cond_init(&srv->cond, NULL);
  if (pthread_create(&srv->accept_thread, NULL, accept_loop_thread, srv) != 0) {
    pthread_cond_destroy(&srv->cond);
    pthread_mutex_destroy(&srv->mtx);
    (void)CAH_CLOSE_SOCK(srv->listen_fd);
    free(srv);
    return -1;
  }
  *out_srv = srv;
  return 0;
}

int cah_loopback_server_port(const struct CahLoopbackServer *srv) {
  return (srv != NULL) ? srv->port : 0;
}

void cah_loopback_server_reset_flaky(struct CahLoopbackServer *srv) {
  if (srv != NULL) {
    pthread_mutex_lock(&srv->mtx);
    srv->flaky_hits = 0;
    pthread_mutex_unlock(&srv->mtx);
  }
}

void cah_loopback_server_stop(struct CahLoopbackServer *srv) {
  if (srv == NULL) {
    return;
  }
  srv->stop_flag = 1;
  (void)pthread_join(srv->accept_thread, NULL);
  (void)CAH_CLOSE_SOCK(srv->listen_fd);
  pthread_mutex_lock(&srv->mtx);
  while (srv->active_clients > 0) {
    pthread_cond_wait(&srv->cond, &srv->mtx);
  }
  pthread_mutex_unlock(&srv->mtx);
  pthread_cond_destroy(&srv->cond);
  pthread_mutex_destroy(&srv->mtx);
  free(srv);
}
