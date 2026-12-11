/**
 * @file test_cah_ocaml_bridge.c
 * @brief Exhaustive ISO C89 unit, live loopback, callback trampoline,
 * foreign-thread registration, and deterministic OOM fault-injection suite
 * covering `cah_ocaml_alloc.c`, `cah_ocaml_bridge.c`, and
 * `cah_ocaml_callbacks.c`.
 */
#if !defined(_POSIX_C_SOURCE) && !defined(_WIN32)
#define _POSIX_C_SOURCE 200112L
#endif
#ifdef NDEBUG
#undef NDEBUG
#endif

#include "cah_ocaml_alloc.h"
#include "cah_ocaml_bridge.h"
#include "cah_ocaml_callbacks.h"
#include "mock_loopback_server.h"
#include "mock_ocaml_runtime.h"

#include <assert.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#if defined(_WIN32)
#include <winsock2.h>
#include <ws2tcpip.h>
/** @brief Platform socket handle type for test helpers. */
typedef SOCKET cah_test_sock_t;
/** @brief Platform `send`/`recv` length type for test helpers. */
typedef int cah_test_iolen_t;
/** @brief Closes a test socket descriptor across POSIX and Winsock2. */
#define CAH_TEST_CLOSE_FD(s) closesocket((SOCKET)(s))
#else
#include <arpa/inet.h>
#include <netinet/in.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <unistd.h>
/** @brief Platform socket handle type for test helpers. */
typedef int cah_test_sock_t;
/** @brief Platform `send`/`recv` length type for test helpers. */
typedef size_t cah_test_iolen_t;
/** @brief Closes a test file/socket descriptor across POSIX and Winsock2. */
#define CAH_TEST_CLOSE_FD(s) close(s)
#endif

/**
 * @brief Cross-platform microsecond sleep helper.
 * @param usec Delay in microseconds.
 */
static void test_sleep_us(long usec) {
#if defined(_WIN32)
  DWORD ms = (DWORD)(usec / 1000L);
  Sleep(ms > 0u ? ms : 1u);
#else
  struct timeval tv;
  tv.tv_sec = usec / 1000000L;
  tv.tv_usec = (int)(usec % 1000000L);
  (void)select(0, NULL, NULL, NULL, &tv);
#endif
}

/**
 * @brief Creates a connected `(reader_fd, writer_fd)` descriptor pair for event
 * loop watcher tests (POSIX `pipe` on Unix, loopback TCP pair on Win32).
 * @param fds Two-element output descriptor array.
 * @return `0` on success, `-1` on failure.
 */
static int test_make_fd_pair(int fds[2]) {
#if defined(_WIN32)
  WSADATA wsa;
  SOCKET lfd;
  SOCKET cfd;
  SOCKET afd;
  struct sockaddr_in addr;
  int alen = (int)sizeof(addr);
  if (WSAStartup(MAKEWORD(2, 2), &wsa) != 0) {
    return -1;
  }
  lfd = socket(AF_INET, SOCK_STREAM, 0);
  if (lfd == INVALID_SOCKET) {
    return -1;
  }
  memset(&addr, 0, sizeof(addr));
  addr.sin_family = AF_INET;
  addr.sin_addr.s_addr = inet_addr("127.0.0.1");
  addr.sin_port = htons(0);
  if (bind(lfd, (struct sockaddr *)&addr, alen) != 0 || listen(lfd, 1) != 0 ||
      getsockname(lfd, (struct sockaddr *)&addr, &alen) != 0) {
    (void)closesocket(lfd);
    return -1;
  }
  cfd = socket(AF_INET, SOCK_STREAM, 0);
  if (cfd == INVALID_SOCKET ||
      connect(cfd, (struct sockaddr *)&addr, alen) != 0) {
    if (cfd != INVALID_SOCKET) {
      (void)closesocket(cfd);
    }
    (void)closesocket(lfd);
    return -1;
  }
  afd = accept(lfd, NULL, NULL);
  (void)closesocket(lfd);
  if (afd == INVALID_SOCKET) {
    (void)closesocket(cfd);
    return -1;
  }
  fds[0] = (int)afd;
  fds[1] = (int)cfd;
  return 0;
#else
  return pipe(fds);
#endif
}

/**
 * @brief Writes a single wake byte onto `fd` created by `test_make_fd_pair`.
 * @param fd Writer descriptor (`fds[1]`).
 */
static void test_write_wake_byte(int fd) {
#if defined(_WIN32)
  (void)send((SOCKET)fd, "x", 1, 0);
#else
  (void)write(fd, "x", 1u);
#endif
}

/**
 * @brief Extracts payload `v` from `(0, Some v)` returned by C constructors.
 * @param pair Tuple `(Val_int(0), Some v)`.
 * @return Unwrapped handle `value`.
 */
static value must_ok_opt(value pair) {
  assert(Int_val(Field(pair, 0)) == 0);
  assert(!Is_long(Field(pair, 1)));
  return Field(Field(pair, 1), 0);
}

/* =========================================================================
 * Section 1: Allocator, Helpers & Handle Box Lifecycle
 * ========================================================================= */

/** @brief Counter verifying custom `aux_free_fn` execution. */
static int g_aux_freed_count = 0;

/**
 * @brief Custom `aux_free_fn` incrementing `g_aux_freed_count` and freeing `p`.
 * @param p Auxiliary heap pointer.
 */
static void test_aux_free(void *p) {
  g_aux_freed_count++;
  CAH_OCAML_FREE(p);
}

/**
 * @brief Tests `cah_ocaml_alloc.c` (malloc/calloc/realloc/free, zero-size
 * normalization, countdown OOM, and thread-registration toggles).
 */
static void test_alloc_and_box_helpers(void) {
  void *p1;
  void *p2;
  char *dup_s = NULL;
  char *bin_s = NULL;
  size_t bin_len = 0u;
  value v_none = Val_int(0);
  value v_some_s;
  value v_bin;
  value v_h1;
  value v_h2;
  value v_cfg;

  cah_ocaml_test_reset_stats();
  p1 = cah_ocaml_malloc(0u);
  assert(p1 != NULL);
  p1 = cah_ocaml_realloc(p1, 0u);
  assert(p1 != NULL);
  p1 = cah_ocaml_realloc(p1, 32u);
  assert(p1 != NULL);
  cah_ocaml_free(p1);
  cah_ocaml_free(NULL);

  p2 = cah_ocaml_realloc(NULL, 16u);
  assert(p2 != NULL);
  cah_ocaml_free(p2);

  p1 = cah_ocaml_calloc(0u, 0u);
  assert(p1 != NULL);
  cah_ocaml_free(p1);

  cah_ocaml_test_set_fail_after(2);
  p1 = cah_ocaml_malloc(8u);
  assert(p1 != NULL);
  assert(cah_ocaml_malloc(8u) == NULL);
  cah_ocaml_free(p1);

  cah_ocaml_test_set_fail_after(1);
  assert(cah_ocaml_calloc(1u, 8u) == NULL);
  cah_ocaml_test_set_fail_after(1);
  assert(cah_ocaml_realloc(NULL, 8u) == NULL);
  cah_ocaml_test_set_fail_after(0);

  cah_ocaml_test_set_thread_reg_fail(1);
  assert(cah_ocaml_test_get_thread_reg_fail() == 1);
  cah_ocaml_test_set_thread_reg_fail(0);
  assert(cah_ocaml_test_get_thread_reg_fail() == 0);
  assert(cah_ocaml_test_live_allocs() == 0);

  /* cah_dup_string_opt & cah_dup_binary_string */
  assert(cah_dup_string_opt(v_none, &dup_s) == 0 && dup_s == NULL);
  v_some_s = cah_alloc_some(caml_copy_string("abc"));
  cah_ocaml_test_set_fail_after(1);
  assert(cah_dup_string_opt(v_some_s, &dup_s) == C_ABSTRACT_HTTP_ERR_NOMEM);
  assert(cah_dup_string_opt(v_some_s, &dup_s) == 0 &&
         strcmp(dup_s, "abc") == 0);
  CAH_OCAML_FREE(dup_s);

  v_bin = caml_alloc_initialized_string(4u, "a\0bc");
  cah_ocaml_test_set_fail_after(1);
  assert(cah_dup_binary_string(v_bin, &bin_s, &bin_len) ==
         C_ABSTRACT_HTTP_ERR_NOMEM);
  assert(cah_dup_binary_string(v_bin, &bin_s, &bin_len) == 0);
  assert(bin_len == 4u && memcmp(bin_s, "a\0bc", 4u) == 0);
  CAH_OCAML_FREE(bin_s);
  v_bin = caml_alloc_string(0u);
  assert(cah_dup_binary_string(v_bin, &bin_s, &bin_len) == 0 && bin_len == 0u);
  CAH_OCAML_FREE(bin_s);

  /* Custom box compare, hash, finalize, owner_domain, ptr, aux replacement */
  v_h1 = must_ok_opt(cah_ocaml_headers_create(Val_int(7)));
  v_h2 = must_ok_opt(cah_ocaml_headers_create(Val_int(7)));
  v_cfg = must_ok_opt(cah_ocaml_config_create(Val_int(3)));
  assert(Int_val(cah_ocaml_box_owner_domain(v_h1)) == 7);
  assert(Bool_val(cah_ocaml_box_is_closed(v_h1)) == 0);
  assert(Nativeint_val(cah_ocaml_box_ptr(v_h1)) != 0);
  assert(Int_val(cah_ocaml_unix_fd_to_int(Val_int(42))) == 42);

  /* Compare across different magic and different/equal c_ptr */
  assert(mock_ocaml_exercise_custom_ops(v_cfg, v_h1, 0) < 0);
  assert(mock_ocaml_exercise_custom_ops(v_h1, v_cfg, 0) > 0);
  assert(mock_ocaml_exercise_custom_ops(v_h1, v_h1, 0) == 0);
  assert(mock_ocaml_exercise_custom_ops(v_h1, v_h2, 0) != 0);
  assert(mock_ocaml_exercise_custom_ops(v_h2, v_h1, 0) != 0);
  /* Open handle with mismatched kind (`CAH_HDL_CONFIG != CAH_HDL_HEADERS`) */
  assert(Int_val(Field(cah_ocaml_headers_count(v_cfg), 0)) != 0);
  /* Unknown handle discriminant fallthrough on close */
  assert(Int_val(cah_ocaml_box_close(
             cah_box_alloc_handle(999u, 0, NULL, 0, NULL, NULL))) == 0);

  /* Aux set, replace with destructor, replace without destructor, close */
  g_aux_freed_count = 0;
  p1 = CAH_OCAML_MALLOC(8u);
  p2 = CAH_OCAML_MALLOC(8u);
  cah_box_set_aux(v_h1, p1, test_aux_free);
  assert(cah_box_get_aux(v_h1) == p1);
  cah_box_set_aux(v_h1, p1, test_aux_free); /* Same pointer -> not freed */
  assert(g_aux_freed_count == 0);
  cah_box_set_aux(v_h1, p2, NULL); /* Replaces p1 -> calls test_aux_free(p1) */
  assert(g_aux_freed_count == 1);
  cah_box_set_aux(v_h1, NULL, NULL); /* Old fn was NULL */
  CAH_OCAML_FREE(p2);
  p1 = CAH_OCAML_MALLOC(8u);
  cah_box_set_aux(v_h2, p1, NULL); /* Close when aux_free_fn == NULL */
  CAH_OCAML_FREE(p1);
  /* Overwrite aux on v_h1 with destructor so close exercises fn != NULL */
  p1 = CAH_OCAML_MALLOC(8u);
  cah_box_set_aux(v_h1, p1, test_aux_free);

  assert(Int_val(cah_ocaml_box_close(v_h1)) == 0);
  assert(Int_val(cah_ocaml_box_close(v_h1)) == 0); /* Idempotent second close */
  assert(Bool_val(cah_ocaml_box_is_closed(v_h1)) == 1);
  assert(Nativeint_val(cah_ocaml_box_ptr(v_h1)) == 0);
  assert(cah_box_get_aux(v_h1) == NULL);
  assert(g_aux_freed_count == 2);

  /* Exercise GC finalizer path directly on v_h2 and v_cfg */
  (void)mock_ocaml_exercise_custom_ops(v_h2, v_cfg, 1);
  (void)mock_ocaml_exercise_custom_ops(v_cfg, v_h2, 1);
  assert(cah_ocaml_test_live_allocs() == 0);
}

/* =========================================================================
 * Section 2: Headers, CookieJar, Parts, Config, Request, Auth, OAuth2, Response
 * ========================================================================= */

/**
 * @brief Exercises all non-network data structure, config, auth, OAuth2 URL,
 * and closed-handle / OOM paths in `cah_ocaml_bridge.c`.
 */
static void test_data_structures_and_config(void) {
  value v_hdrs;
  value v_jar;
  value v_parts;
  value v_cfg;
  value v_raw_cfg;
  value v_req;
  value v_res;
  value v_flag;
  value v_multi;
  value v_fut;
  value r;
  int step;
  intnat ba_dim[1];
  value v_ba;
  char tmp_file[128];

  /* OOM on constructors */
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(Field(cah_ocaml_config_create(Val_int(0)), 0)) != 0);
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(Field(cah_ocaml_headers_create(Val_int(0)), 0)) != 0);
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(Field(cah_ocaml_cookie_jar_create(Val_int(0)), 0)) != 0);
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(Field(cah_ocaml_parts_create(Val_int(0)), 0)) != 0);
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(Field(cah_ocaml_request_create(Val_int(0)), 0)) != 0);
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(Field(cah_ocaml_response_create(Val_int(0)), 0)) != 0);
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(Field(cah_ocaml_multi_create(Val_int(0)), 0)) != 0);
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(Field(cah_ocaml_future_create(Val_int(0)), 0)) != 0);
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(Field(cah_ocaml_cancel_flag_create(Val_int(0)), 0)) != 0);
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(Field(cah_ocaml_ipc_pipe_create(Val_int(0)), 0)) != 0);
  cah_ocaml_test_set_fail_after(0);

  /* Headers */
  v_hdrs = must_ok_opt(cah_ocaml_headers_create(Val_int(0)));
  assert(Int_val(cah_ocaml_headers_add(v_hdrs, caml_copy_string("X-A"),
                                       caml_copy_string("1"))) == 0);
  r = cah_ocaml_headers_get(v_hdrs, caml_copy_string("x-a"));
  assert(Int_val(Field(r, 0)) == 0 && !Is_long(Field(r, 1)));
  r = cah_ocaml_headers_get(v_hdrs, caml_copy_string("Missing"));
  assert(Int_val(Field(r, 0)) == 0 && Is_long(Field(r, 1)));
  assert(Int_val(Field(cah_ocaml_headers_count(v_hdrs), 1)) == 1);
  assert(!Is_long(Field(cah_ocaml_headers_nth(v_hdrs, Val_int(0)), 1)));
  assert(Is_long(Field(cah_ocaml_headers_nth(v_hdrs, Val_int(-1)), 1)));
  assert(Is_long(Field(cah_ocaml_headers_nth(v_hdrs, Val_int(5)), 1)));
  assert(Int_val(cah_ocaml_headers_remove(v_hdrs, caml_copy_string("X-A"))) ==
         0);
  (void)cah_ocaml_box_close(v_hdrs);
  /* Closed-handle branches on headers */
  assert(Int_val(cah_ocaml_headers_add(v_hdrs, caml_copy_string("K"),
                                       caml_copy_string("V"))) != 0);
  assert(Int_val(Field(cah_ocaml_headers_get(v_hdrs, caml_copy_string("K")),
                       0)) != 0);
  assert(Int_val(cah_ocaml_headers_remove(v_hdrs, caml_copy_string("K"))) != 0);
  assert(Int_val(Field(cah_ocaml_headers_count(v_hdrs), 0)) != 0);
  assert(Int_val(Field(cah_ocaml_headers_nth(v_hdrs, Val_int(0)), 0)) != 0);

  /* CookieJar */
  v_jar = must_ok_opt(cah_ocaml_cookie_jar_create(Val_int(0)));
  assert(Int_val(cah_ocaml_cookie_jar_set(v_jar, caml_copy_string("k"),
                                          caml_copy_string("v"))) == 0);
  assert(Int_val(cah_ocaml_cookie_jar_parse_set_cookie(
             v_jar, caml_copy_string("s=1; Domain=127.0.0.1; Path=/; Secure; "
                                     "HttpOnly; SameSite=Lax"))) == 0);
  r = cah_ocaml_cookie_jar_get(v_jar, caml_copy_string("k"));
  assert(Int_val(Field(r, 0)) == 0 && !Is_long(Field(r, 1)));
  r = cah_ocaml_cookie_jar_get(v_jar, caml_copy_string("absent"));
  assert(Int_val(Field(r, 0)) == 0 && Is_long(Field(r, 1)));
  r = cah_ocaml_cookie_jar_build_header(v_jar, Val_int(0));
  assert(Int_val(Field(r, 0)) == 0);
  r = cah_ocaml_cookie_jar_build_header(
      v_jar, cah_alloc_some(caml_copy_string("https://127.0.0.1/")));
  assert(Int_val(Field(r, 0)) == 0);
  assert(Int_val(Field(cah_ocaml_cookie_jar_count(v_jar), 1)) == 2);
  assert(!Is_long(Field(cah_ocaml_cookie_jar_nth(v_jar, Val_int(0)), 1)));
  assert(!Is_long(Field(cah_ocaml_cookie_jar_nth(v_jar, Val_int(1)), 1)));
  assert(Is_long(Field(cah_ocaml_cookie_jar_nth(v_jar, Val_int(-1)), 1)));
  assert(Is_long(Field(cah_ocaml_cookie_jar_nth(v_jar, Val_int(9)), 1)));

  /* Parts */
  v_parts = must_ok_opt(cah_ocaml_parts_create(Val_int(0)));
  assert(Int_val(Field(cah_ocaml_parts_count(v_parts), 1)) == 0);
  (void)cah_ocaml_box_close(v_parts);
  assert(Int_val(Field(cah_ocaml_parts_count(v_parts), 0)) != 0);

  /* Config apply_raw & read_raw (both with None & Some strings/CA/jar) */
  v_cfg = must_ok_opt(cah_ocaml_config_create(Val_int(0)));
  v_raw_cfg = caml_alloc(28u, 0);
  Field(v_raw_cfg, 0) = caml_copy_int64(1000);
  Field(v_raw_cfg, 1) = caml_copy_int64(500);
  Field(v_raw_cfg, 2) = caml_copy_int64(500);
  Field(v_raw_cfg, 3) = caml_copy_int64(500);
  Field(v_raw_cfg, 4) = Val_true;
  Field(v_raw_cfg, 5) = Val_true;
  Field(v_raw_cfg, 6) = Val_true;
  Field(v_raw_cfg, 7) = cah_alloc_some(caml_copy_string("UA/1.0"));
  Field(v_raw_cfg, 8) =
      cah_alloc_some(caml_copy_string("http://127.0.0.1:8080"));
  Field(v_raw_cfg, 9) = cah_alloc_some(caml_copy_string("puser"));
  Field(v_raw_cfg, 10) = cah_alloc_some(caml_copy_string("ppass"));
  Field(v_raw_cfg, 11) = Val_int(2);
  Field(v_raw_cfg, 12) = Val_int(1);
  Field(v_raw_cfg, 13) = cah_alloc_some(v_jar);
  Field(v_raw_cfg, 14) = Val_int(0);
  Field(v_raw_cfg, 15) = Val_int(1);
  Field(v_raw_cfg, 16) = Val_int(4);
  Field(v_raw_cfg, 17) = Val_int(3);
  Field(v_raw_cfg, 18) = Val_int(12);
  Field(v_raw_cfg, 19) = Val_false;
  Field(v_raw_cfg, 20) = cah_alloc_some(caml_copy_string("/etc/ssl/cert.pem"));
  Field(v_raw_cfg, 21) = caml_alloc_initialized_string(4u, "CERT");
  Field(v_raw_cfg, 22) = cah_alloc_some(caml_copy_string("/tmp/ccert.pem"));
  Field(v_raw_cfg, 23) = cah_alloc_some(caml_copy_string("/tmp/ckey.pem"));
  Field(v_raw_cfg, 24) = cah_alloc_some(caml_copy_string("sha256//AAAA"));
  Field(v_raw_cfg, 25) = Val_true;
  Field(v_raw_cfg, 26) = caml_copy_int64(30000);
  Field(v_raw_cfg, 27) = Val_int(8);

  for (step = 1; step <= 9; step++) {
    cah_ocaml_test_set_fail_after(step);
    assert(Int_val(cah_ocaml_config_apply_raw(v_cfg, v_raw_cfg)) ==
           C_ABSTRACT_HTTP_ERR_NOMEM);
  }
  cah_ocaml_test_set_fail_after(0);
  assert(Int_val(cah_ocaml_config_apply_raw(v_cfg, v_raw_cfg)) == 0);
  r = cah_ocaml_config_read_raw(v_cfg);
  assert(Int_val(Field(r, 0)) == 0 && !Is_long(Field(r, 1)));

  /* Test client_create copying full populated config (all 11 OOM steps) */
  for (step = 1; step <= 11; step++) {
    cah_ocaml_test_set_fail_after(step);
    assert(
        Int_val(Field(cah_ocaml_client_create(
                          Val_int(0),
                          cah_alloc_some(caml_copy_string("http://127.0.0.1")),
                          cah_alloc_some(v_cfg)),
                      0)) == C_ABSTRACT_HTTP_ERR_NOMEM);
  }
  cah_ocaml_test_set_fail_after(0);

  /* Also apply_raw with None jar & empty CA buffer + client_create copy */
  Field(v_raw_cfg, 7) = Val_int(0);
  Field(v_raw_cfg, 8) = Val_int(0);
  Field(v_raw_cfg, 9) = Val_int(0);
  Field(v_raw_cfg, 10) = Val_int(0);
  Field(v_raw_cfg, 13) = Val_int(0);
  Field(v_raw_cfg, 20) = Val_int(0);
  Field(v_raw_cfg, 21) = caml_alloc_string(0u);
  Field(v_raw_cfg, 22) = Val_int(0);
  Field(v_raw_cfg, 23) = Val_int(0);
  Field(v_raw_cfg, 24) = Val_int(0);
  assert(Int_val(cah_ocaml_config_apply_raw(v_cfg, v_raw_cfg)) == 0);
  r = cah_ocaml_config_read_raw(v_cfg);
  assert(Int_val(Field(r, 0)) == 0);
  {
    value v_cli_tmp = must_ok_opt(
        cah_ocaml_client_create(Val_int(0), Val_int(0), cah_alloc_some(v_cfg)));
    (void)cah_ocaml_box_close(v_cli_tmp);
  }
  /* OOM on base_url strdup in client_create */
  cah_ocaml_test_set_fail_after(2);
  assert(Int_val(Field(cah_ocaml_client_create(
                           Val_int(0),
                           cah_alloc_some(caml_copy_string("http://127.0.0.1")),
                           Val_int(0)),
                       0)) == C_ABSTRACT_HTTP_ERR_NOMEM);
  cah_ocaml_test_set_fail_after(0);

  /* Closed jar inside config_apply_raw -> error */
  (void)cah_ocaml_box_close(v_jar);
  Field(v_raw_cfg, 13) = cah_alloc_some(v_jar);
  assert(Int_val(cah_ocaml_config_apply_raw(v_cfg, v_raw_cfg)) != 0);
  /* Closed jar methods */
  assert(Int_val(cah_ocaml_cookie_jar_set(v_jar, caml_copy_string("a"),
                                          caml_copy_string("b"))) != 0);
  assert(Int_val(Field(cah_ocaml_cookie_jar_get(v_jar, caml_copy_string("a")),
                       0)) != 0);
  assert(Int_val(cah_ocaml_cookie_jar_parse_set_cookie(
             v_jar, caml_copy_string("a=b"))) != 0);
  assert(Int_val(Field(cah_ocaml_cookie_jar_build_header(v_jar, Val_int(0)),
                       0)) != 0);
  assert(Int_val(Field(cah_ocaml_cookie_jar_count(v_jar), 0)) != 0);
  assert(Int_val(Field(cah_ocaml_cookie_jar_nth(v_jar, Val_int(0)), 0)) != 0);

  (void)cah_ocaml_box_close(v_cfg);
  assert(Int_val(cah_ocaml_config_apply_raw(v_cfg, v_raw_cfg)) != 0);
  assert(Int_val(Field(cah_ocaml_config_read_raw(v_cfg), 0)) != 0);
  /* client_create with closed config -> error */
  assert(Int_val(Field(cah_ocaml_client_create(Val_int(0), Val_int(0),
                                               cah_alloc_some(v_cfg)),
                       0)) != 0);

  /* Cancel flag */
  v_flag = must_ok_opt(cah_ocaml_cancel_flag_create(Val_int(0)));
  assert(Int_val(cah_ocaml_cancel_flag_set(v_flag, Val_int(1))) == 0);
  assert(Int_val(Field(cah_ocaml_cancel_flag_get(v_flag), 1)) == 1);

  /* Request, Multipart, Auth, OAuth2 */
  v_req = must_ok_opt(cah_ocaml_request_create(Val_int(0)));
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(cah_ocaml_request_set_url(
             v_req, caml_copy_string("http://127.0.0.1/echo"))) ==
         C_ABSTRACT_HTTP_ERR_NOMEM);
  assert(Int_val(cah_ocaml_request_set_url(
             v_req, caml_copy_string("http://127.0.0.1/echo"))) == 0);
  assert(!Is_long(Field(cah_ocaml_request_get_url(v_req), 1)));
  assert(Int_val(cah_ocaml_request_set_method(v_req, Val_int(1))) == 0);
  assert(Int_val(Field(cah_ocaml_request_get_method(v_req), 1)) == 1);
  assert(Int_val(cah_ocaml_request_add_header(v_req, caml_copy_string("X-K"),
                                              caml_copy_string("V"))) == 0);
  assert(!Is_long(
      Field(cah_ocaml_request_get_header(v_req, caml_copy_string("x-k")), 1)));
  assert(Is_long(
      Field(cah_ocaml_request_get_header(v_req, caml_copy_string("none")), 1)));
  assert(!Is_long(Field(cah_ocaml_request_headers_list(v_req), 1)));

  /* Request body string, bytes, bigstring, empty, and OOM */
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(cah_ocaml_request_set_body_string(
             v_req, caml_copy_string("payload"))) == C_ABSTRACT_HTTP_ERR_NOMEM);
  assert(Int_val(cah_ocaml_request_set_body_string(
             v_req, caml_copy_string("payload"))) == 0);
  assert(Int_val(cah_ocaml_request_set_body_string(
             v_req, caml_alloc_string(0u))) == 0);
  assert(Int_val(cah_ocaml_request_set_body_bytes(
             v_req, caml_copy_string("abcdef"), Val_int(1), Val_int(3))) == 0);
  ba_dim[0] = 6;
  v_ba = caml_ba_alloc(CAML_BA_CHAR | CAML_BA_C_LAYOUT | CAML_BA_MANAGED, 1,
                       NULL, ba_dim);
  memcpy(Caml_ba_data_val(v_ba), "012345", 6u);
  assert(Int_val(cah_ocaml_request_set_body_bigstring(v_req, v_ba, Val_int(1),
                                                      Val_int(4))) == 0);
  assert(Int_val(Field(cah_ocaml_request_body_length(v_req), 1)) == 4);

  /* Cancel flag attach, detach, and closed flag */
  assert(Int_val(cah_ocaml_request_set_cancel_flag(
             v_req, cah_alloc_some(v_flag))) == 0);
  assert(Int_val(cah_ocaml_request_set_cancel_flag(v_req, Val_int(0))) == 0);
  (void)cah_ocaml_box_close(v_flag);
  assert(Int_val(cah_ocaml_cancel_flag_set(v_flag, Val_int(0))) != 0);
  assert(Int_val(Field(cah_ocaml_cancel_flag_get(v_flag), 0)) != 0);
  assert(Int_val(cah_ocaml_request_set_cancel_flag(
             v_req, cah_alloc_some(v_flag))) != 0);

  /* Multipart on request */
  assert(Int_val(cah_ocaml_request_add_part(v_req, caml_copy_string("f1"),
                                            Val_int(0), Val_int(0),
                                            caml_copy_string("val1"))) == 0);
  assert(Int_val(cah_ocaml_request_add_part(
             v_req, caml_copy_string("f2"),
             cah_alloc_some(caml_copy_string("a.bin")),
             cah_alloc_some(caml_copy_string("application/octet-stream")),
             caml_alloc_initialized_string(3u, "x\0y"))) == 0);
  assert(Int_val(cah_ocaml_request_add_part_header_last(
             v_req, caml_copy_string("X-Part"), caml_copy_string("ok"))) == 0);
  assert(Int_val(Field(cah_ocaml_request_parts_count(v_req), 1)) == 2);
  assert(Int_val(cah_ocaml_request_flatten_parts(v_req)) != 0);
  assert(Int_val(cah_ocaml_request_set_body_string(
             v_req, caml_alloc_string(0u))) == 0);
  assert(Int_val(cah_ocaml_request_flatten_parts(v_req)) == 0);

  /* Auth & all 9 OAuth2 grants + bytecode trampolines */
  assert(Int_val(cah_ocaml_auth_bearer(v_req, caml_copy_string("tok"))) == 0);
  assert(Int_val(cah_ocaml_auth_basic(v_req, caml_copy_string("YTox"))) == 0);
  assert(Int_val(cah_ocaml_auth_basic_userpwd(v_req, caml_copy_string("u"),
                                              caml_copy_string("p"))) == 0);
  {
    value s_url = caml_copy_string("http://127.0.0.1/oauth2/token");
    value s_str = caml_copy_string("val");
    value o_some = cah_alloc_some(s_str);
    value o_none = Val_int(0);
    value argv8[8];
    assert(Int_val(cah_ocaml_oauth2_password(v_req, s_url, s_str, s_str, o_some,
                                             o_some, o_some)) == 0);
    assert(Int_val(cah_ocaml_oauth2_password(v_req, s_url, s_str, s_str, o_none,
                                             o_none, o_none)) == 0);
    argv8[0] = v_req;
    argv8[1] = s_url;
    argv8[2] = s_str;
    argv8[3] = s_str;
    argv8[4] = o_none;
    argv8[5] = o_none;
    argv8[6] = o_none;
    (void)cah_ocaml_oauth2_password_bc(argv8, 7);
    argv8[3] = o_none;
    assert(Int_val(cah_ocaml_oauth2_refresh(v_req, s_url, s_str, o_some, o_some,
                                            o_some)) == 0);
    (void)cah_ocaml_oauth2_refresh_bc(argv8, 6);
    assert(Int_val(cah_ocaml_oauth2_auth_code(v_req, s_url, s_str, o_some,
                                              o_some, o_some, o_some)) == 0);
    (void)cah_ocaml_oauth2_auth_code_bc(argv8, 7);
    assert(Int_val(cah_ocaml_oauth2_client_creds(v_req, s_url, o_some, o_some,
                                                 o_some)) == 0);
    assert(Int_val(cah_ocaml_oauth2_client_creds(v_req, s_url, o_none, o_none,
                                                 o_none)) == 0);
    assert(Int_val(cah_ocaml_oauth2_jwt_bearer(v_req, s_url, s_str, o_some)) ==
           0);
    assert(Int_val(cah_ocaml_oauth2_jwt_bearer(v_req, s_url, s_str, o_none)) ==
           0);
    assert(Int_val(cah_ocaml_oauth2_device_auth(v_req, s_url, s_str, o_some)) ==
           0);
    assert(Int_val(cah_ocaml_oauth2_device_auth(v_req, s_url, s_str, o_none)) ==
           0);
    assert(Int_val(cah_ocaml_oauth2_device_token(v_req, s_url, s_str, s_str)) ==
           0);
    assert(Int_val(cah_ocaml_oauth2_revoke(v_req, s_url, s_str, o_some, o_some,
                                           o_some)) == 0);
    (void)cah_ocaml_oauth2_revoke_bc(argv8, 6);
    assert(Int_val(cah_ocaml_oauth2_introspect(v_req, s_url, s_str, o_some,
                                               o_some, o_some)) == 0);
    (void)cah_ocaml_oauth2_introspect_bc(argv8, 6);

    r = cah_ocaml_oauth2_build_url(s_url, s_str, caml_copy_string("code"),
                                   o_some, o_some, o_some, o_some, o_some);
    assert(Int_val(Field(r, 0)) == 0);
    argv8[0] = s_url;
    argv8[1] = s_str;
    argv8[2] = caml_copy_string("code");
    argv8[3] = o_none;
    argv8[4] = o_none;
    argv8[5] = o_none;
    argv8[6] = o_none;
    argv8[7] = o_none;
    (void)cah_ocaml_oauth2_build_url_bc(argv8, 8);
    /* Invalid empty url in build_url */
    r = cah_ocaml_oauth2_build_url(caml_copy_string(""), caml_copy_string(""),
                                   caml_copy_string(""), o_none, o_none, o_none,
                                   o_none, o_none);
    (void)r;
  }

  /* Multi & Future */
  v_multi = must_ok_opt(cah_ocaml_multi_create(Val_int(0)));
  assert(Int_val(cah_ocaml_multi_add(v_multi, v_req)) == 0);
  assert(Int_val(Field(cah_ocaml_multi_count(v_multi), 1)) == 1);
  v_fut = must_ok_opt(cah_ocaml_future_create(Val_int(0)));
  assert(Bool_val(Field(cah_ocaml_future_is_ready(v_fut), 1)) == 0);
  assert(Int_val(Field(cah_ocaml_future_error_code(v_fut), 1)) == 0);
  assert(Is_long(Field(cah_ocaml_future_take_response(Val_int(0), v_fut), 1)));
  assert(Int_val(cah_ocaml_future_cancel(v_fut)) == 0);
  assert(Int_val(cah_ocaml_future_await(v_fut)) != 0);

  /* IPC request/response codec + Response inspection */
  r = cah_ocaml_ipc_serialize_request(v_req);
  assert(Int_val(Field(r, 0)) == 0);
  {
    value v_req2 = must_ok_opt(cah_ocaml_request_create(Val_int(0)));
    assert(Int_val(cah_ocaml_ipc_deserialize_request(Field(r, 1), v_req2)) ==
           0);
    (void)cah_ocaml_box_close(v_req2);
    assert(Int_val(cah_ocaml_ipc_deserialize_request(Field(r, 1), v_req2)) !=
           0);
  }

  v_res = must_ok_opt(cah_ocaml_response_create(Val_int(0)));
  /* Empty response inspection */
  assert(Int_val(Field(cah_ocaml_response_status(v_res), 1)) == 0);
  assert(Is_long(
      Field(cah_ocaml_response_header(v_res, caml_copy_string("X")), 1)));
  assert(Is_long(Field(cah_ocaml_response_headers_list(v_res), 1)));
  assert(Int_val(Field(cah_ocaml_response_body_length(v_res), 1)) == 0);
  assert(caml_string_length(Field(cah_ocaml_response_body_string(v_res), 1)) ==
         0u);
  assert(!Is_long(Field(cah_ocaml_response_body_bigstring(v_res), 1)));
  r = cah_ocaml_ipc_serialize_response(v_res);
  assert(Int_val(Field(r, 0)) == 0);
  assert(Int_val(cah_ocaml_ipc_deserialize_response(Field(r, 1), v_res)) == 0);

#if defined(_WIN32)
  sprintf(tmp_file, "ocah_c_resp_%lu.bin",
          (unsigned long)GetCurrentProcessId());
#else
  sprintf(tmp_file, "/tmp/ocah_c_resp_%lu.bin", (unsigned long)getpid());
#endif
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(cah_ocaml_response_save_to_file(
             v_res, caml_copy_string(tmp_file))) == C_ABSTRACT_HTTP_ERR_NOMEM);
  assert(Int_val(cah_ocaml_response_save_to_file(
             v_res, caml_copy_string(tmp_file))) == 0);
  (void)remove(tmp_file);

  /* Close request, response, multi, future and test all closed-handle branches
   */
  (void)cah_ocaml_box_close(v_req);
  assert(Int_val(cah_ocaml_multi_add(v_multi, v_req)) != 0);
  (void)cah_ocaml_box_close(v_multi);
  (void)cah_ocaml_box_close(v_fut);
  (void)cah_ocaml_box_close(v_res);

  assert(Int_val(cah_ocaml_request_set_url(v_req, caml_copy_string("u"))) != 0);
  assert(Int_val(Field(cah_ocaml_request_get_url(v_req), 0)) != 0);
  assert(Int_val(cah_ocaml_request_set_method(v_req, Val_int(0))) != 0);
  assert(Int_val(Field(cah_ocaml_request_get_method(v_req), 0)) != 0);
  assert(Int_val(cah_ocaml_request_add_header(v_req, caml_copy_string("k"),
                                              caml_copy_string("v"))) != 0);
  assert(
      Int_val(Field(cah_ocaml_request_get_header(v_req, caml_copy_string("k")),
                    0)) != 0);
  assert(Int_val(Field(cah_ocaml_request_headers_list(v_req), 0)) != 0);
  assert(Int_val(cah_ocaml_request_set_body_string(
             v_req, caml_copy_string("x"))) != 0);
  assert(Int_val(cah_ocaml_request_set_body_bytes(
             v_req, caml_copy_string("x"), Val_int(0), Val_int(1))) != 0);
  assert(Int_val(cah_ocaml_request_set_body_bigstring(v_req, v_ba, Val_int(0),
                                                      Val_int(1))) != 0);
  assert(Int_val(Field(cah_ocaml_request_body_length(v_req), 0)) != 0);
  assert(Int_val(cah_ocaml_request_set_cancel_flag(v_req, Val_int(0))) != 0);
  assert(Int_val(cah_ocaml_request_add_part(v_req, caml_copy_string("n"),
                                            Val_int(0), Val_int(0),
                                            caml_copy_string("d"))) != 0);
  assert(Int_val(cah_ocaml_request_add_part_header_last(
             v_req, caml_copy_string("k"), caml_copy_string("v"))) != 0);
  assert(Int_val(cah_ocaml_request_flatten_parts(v_req)) != 0);
  assert(Int_val(Field(cah_ocaml_request_parts_count(v_req), 0)) != 0);
  assert(Int_val(cah_ocaml_auth_bearer(v_req, caml_copy_string("t"))) != 0);
  assert(Int_val(cah_ocaml_auth_basic(v_req, caml_copy_string("t"))) != 0);
  assert(Int_val(cah_ocaml_auth_basic_userpwd(v_req, caml_copy_string("u"),
                                              caml_copy_string("p"))) != 0);
  assert(Int_val(cah_ocaml_oauth2_password(
             v_req, caml_copy_string("u"), caml_copy_string("a"),
             caml_copy_string("b"), Val_int(0), Val_int(0), Val_int(0))) != 0);
  assert(Int_val(cah_ocaml_oauth2_refresh(v_req, caml_copy_string("u"),
                                          caml_copy_string("r"), Val_int(0),
                                          Val_int(0), Val_int(0))) != 0);
  assert(Int_val(cah_ocaml_oauth2_auth_code(
             v_req, caml_copy_string("u"), caml_copy_string("c"), Val_int(0),
             Val_int(0), Val_int(0), Val_int(0))) != 0);
  assert(Int_val(cah_ocaml_oauth2_client_creds(v_req, caml_copy_string("u"),
                                               Val_int(0), Val_int(0),
                                               Val_int(0))) != 0);
  assert(Int_val(cah_ocaml_oauth2_jwt_bearer(v_req, caml_copy_string("u"),
                                             caml_copy_string("j"),
                                             Val_int(0))) != 0);
  assert(Int_val(cah_ocaml_oauth2_device_auth(v_req, caml_copy_string("u"),
                                              caml_copy_string("c"),
                                              Val_int(0))) != 0);
  assert(Int_val(cah_ocaml_oauth2_device_token(v_req, caml_copy_string("u"),
                                               caml_copy_string("c"),
                                               caml_copy_string("d"))) != 0);
  assert(Int_val(cah_ocaml_oauth2_revoke(v_req, caml_copy_string("u"),
                                         caml_copy_string("t"), Val_int(0),
                                         Val_int(0), Val_int(0))) != 0);
  assert(Int_val(cah_ocaml_oauth2_introspect(v_req, caml_copy_string("u"),
                                             caml_copy_string("t"), Val_int(0),
                                             Val_int(0), Val_int(0))) != 0);
  assert(Int_val(Field(cah_ocaml_ipc_serialize_request(v_req), 0)) != 0);
  assert(Int_val(cah_ocaml_multi_add(v_multi, v_req)) != 0);
  assert(Int_val(Field(cah_ocaml_multi_count(v_multi), 0)) != 0);
  assert(Int_val(Field(cah_ocaml_future_is_ready(v_fut), 0)) != 0);
  assert(Int_val(Field(cah_ocaml_future_error_code(v_fut), 0)) != 0);
  assert(Int_val(Field(cah_ocaml_future_take_response(Val_int(0), v_fut), 0)) !=
         0);
  assert(Int_val(cah_ocaml_future_await(v_fut)) != 0);
  assert(Int_val(cah_ocaml_future_cancel(v_fut)) != 0);
  assert(Int_val(Field(cah_ocaml_response_status(v_res), 0)) != 0);
  assert(Int_val(Field(cah_ocaml_response_header(v_res, caml_copy_string("X")),
                       0)) != 0);
  assert(Int_val(Field(cah_ocaml_response_headers_list(v_res), 0)) != 0);
  assert(Int_val(Field(cah_ocaml_response_body_length(v_res), 0)) != 0);
  assert(Int_val(Field(cah_ocaml_response_body_string(v_res), 0)) != 0);
  assert(Int_val(Field(cah_ocaml_response_body_bigstring(v_res), 0)) != 0);
  assert(Int_val(cah_ocaml_response_save_to_file(v_res,
                                                 caml_copy_string("p"))) != 0);
  assert(Int_val(Field(cah_ocaml_ipc_serialize_response(v_res), 0)) != 0);
  assert(Int_val(cah_ocaml_ipc_deserialize_response(caml_copy_string(""),
                                                    v_res)) != 0);
}

/* =========================================================================
 * Section 3: Modalities, Custom Hook Trampolines & Foreign-Thread Faults
 * ========================================================================= */

/** @brief Generic 1-arg mock closure returning `Ok (Val_int(env_int))`. */
static value cb1_ok_int(void *env, value a1) {
  (void)a1;
  return mock_ocaml_result_ok(Val_int((int)(intptr_t)env));
}

/** @brief Generic 1-arg mock closure returning `Error (22, "inval")`. */
static value cb1_err_nonzero(void *env, value a1) {
  (void)env;
  (void)a1;
  return mock_ocaml_result_err(22, "inval");
}

/** @brief Generic 1-arg mock closure returning `Error (0, long_msg)`. */
static value cb1_err_zero_long(void *env, value a1) {
  char big[320];
  (void)env;
  (void)a1;
  memset(big, 'E', sizeof(big) - 1u);
  big[sizeof(big) - 1u] = '\0';
  return mock_ocaml_result_err(0, big);
}

/** @brief Generic 1-arg mock closure raising an OCaml exception. */
static value cb1_exn(void *env, value a1) {
  (void)env;
  (void)a1;
  return mock_make_exception_result(Val_unit);
}

/** @brief Generic 2-arg mock closure returning `Ok (Val_int(0))`. */
static value cb2_ok_zero(void *env, value a1, value a2) {
  (void)env;
  (void)a1;
  (void)a2;
  return mock_ocaml_result_ok(Val_int(0));
}

/** @brief Generic 2-arg mock closure returning `Error (0, "err")`. */
static value cb2_err_zero(void *env, value a1, value a2) {
  (void)env;
  (void)a1;
  (void)a2;
  return mock_ocaml_result_err(0, "err");
}

/** @brief Generic 3-arg mock closure returning `Ok (Val_int(0))`. */
static value cb3_ok_zero(void *env, value a1, value a2, value a3) {
  (void)env;
  (void)a1;
  (void)a2;
  (void)a3;
  return mock_ocaml_result_ok(Val_int(0));
}

/** @brief Actor name hook returning `"hooked-actor"`. */
static value cb1_actor_name(void *env, value a1) {
  (void)env;
  (void)a1;
  return mock_ocaml_result_ok(caml_copy_string("hooked-actor"));
}

/** @brief Process spawn hook returning `Ok (10, 20, 30)`. */
static value cb1_proc_spawn(void *env, value a1) {
  value t = caml_alloc_small(3u, 0);
  (void)env;
  (void)a1;
  Field(t, 0) = Val_int(10);
  Field(t, 1) = Val_int(20);
  Field(t, 2) = Val_int(30);
  return mock_ocaml_result_ok(t);
}

/** @brief Process read hook returning configurable string from `env`. */
static value cb2_proc_read(void *env, value a1, value a2) {
  const char *s = env != NULL ? (const char *)env : "ipc";
  (void)a1;
  (void)a2;
  return mock_ocaml_result_ok(caml_copy_string(s));
}

/** @brief TLS destructor recording invoked slot ID. */
static volatile int g_tls_dtor_ran = 0;

/** @brief Mock 1-arg TLS destructor closure. */
static value cb1_tls_dtor(void *env, value v_slot) {
  (void)env;
  g_tls_dtor_ran = Int_val(v_slot);
  return Val_unit;
}

/** @brief Thread entry exercising TLS set + thread-exit destructor. */
static void *tls_worker_fn(void *arg) {
  value v_key = (value)(intptr_t)arg;
  assert(Int_val(cah_ocaml_tls_set(v_key, Val_int(77))) == 0);
  assert(Int_val(Field(cah_ocaml_tls_get(v_key), 1)) == 77);
  return NULL;
}

/** @brief Coroutine entry yielding once then returning `Ok 0`. */
static value cb1_coro_yield_once(void *env, value v_u) {
  (void)env;
  (void)v_u;
  (void)cah_ocaml_coroutine_yield(Val_unit);
  return mock_ocaml_result_ok(Val_int(0));
}

/** @brief Synchronization state for Cond_handle wait/signal test. */
struct CondSync {
  value v_mtx;
  value v_cond;
  volatile int ready;
};

/** @brief Helper thread signaling `CondSync` once waiter enters `cond_wait`. */
static void *cond_signaler_fn(void *arg) {
  struct CondSync *cs = (struct CondSync *)arg;
  while (!cs->ready) {
    test_sleep_us(1000L);
  }
  test_sleep_us(5000L);
  (void)cah_ocaml_mutex_lock(cs->v_mtx);
  (void)cah_ocaml_cond_signal(cs->v_cond);
  (void)cah_ocaml_mutex_unlock(cs->v_mtx);
  return NULL;
}

/**
 * @brief Exercises EventLoop, Mutex, Cond, ThreadPool, TLS, Coroutine, Actor,
 * Process, CMP, and all custom hook / OOM / foreign-thread failure paths.
 */
static void test_modalities_and_hooks(void) {
  value v_loop;
  value v_ext_loop;
  value v_mtx;
  value v_cond;
  value v_pool;
  value v_ext_pool;
  value v_tls;
  value v_tls_nodtor;
  value v_co;
  value v_bus;
  value v_actor;
  value v_pipe;
  value v_cmp;
  value v_req;
  int pipe_fds[2];
  pthread_t th;

  (void)cah_ocaml_log_debug_safe(caml_copy_string("hello %s %n safe"));
  assert(Int_val(Field(cah_ocaml_loop_current_time_ms(Val_unit), 0)) == 0);

  /* 1. Native EventLoop + FD watcher + Timer + Closed branches */
  assert(Int_val(Field(cah_ocaml_event_loop_create(Val_int(0), Val_int(999)),
                       0)) != 0);
  v_loop = must_ok_opt(cah_ocaml_event_loop_create(Val_int(0), Val_int(-1)));
  {
    value v_sel =
        must_ok_opt(cah_ocaml_event_loop_create(Val_int(0), Val_int(1)));
    assert(Int_val(Field(cah_ocaml_loop_get_backend(v_sel), 0)) == 0);
    (void)cah_ocaml_box_close(v_sel);
  }
  assert(test_make_fd_pair(pipe_fds) == 0);
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(cah_ocaml_loop_add_fd(
             v_loop, Val_int(pipe_fds[0]), Val_int(1),
             mock_ocaml_make_closure2(cb2_ok_zero, NULL))) ==
         C_ABSTRACT_HTTP_ERR_NOMEM);
  cah_ocaml_test_set_fail_after(2);
  assert(Int_val(cah_ocaml_loop_add_fd(
             v_loop, Val_int(pipe_fds[0]), Val_int(1),
             mock_ocaml_make_closure2(cb2_ok_zero, NULL))) ==
         C_ABSTRACT_HTTP_ERR_NOMEM);
  assert(Int_val(cah_ocaml_loop_add_fd(
             v_loop, Val_int(pipe_fds[0]), Val_int(1),
             mock_ocaml_make_closure2(cb2_ok_zero, NULL))) == 0);
  assert(Int_val(cah_ocaml_loop_mod_fd(v_loop, Val_int(pipe_fds[0]),
                                       Val_int(1))) == 0);
  test_write_wake_byte(pipe_fds[1]);

  {
    value v_fresh_loop =
        must_ok_opt(cah_ocaml_event_loop_create(Val_int(0), Val_int(-1)));
    cah_ocaml_test_set_fail_after(1);
    assert(Int_val(Field(cah_ocaml_loop_add_timer(
                             v_fresh_loop, caml_copy_int64(0),
                             mock_ocaml_make_closure1(cb1_ok_int, NULL)),
                         0)) == C_ABSTRACT_HTTP_ERR_NOMEM);
    cah_ocaml_test_set_fail_after(2);
    assert(Int_val(Field(cah_ocaml_loop_add_timer(
                             v_fresh_loop, caml_copy_int64(0),
                             mock_ocaml_make_closure1(cb1_ok_int, NULL)),
                         0)) == C_ABSTRACT_HTTP_ERR_NOMEM);
    (void)cah_ocaml_box_close(v_fresh_loop);
  }
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(Field(cah_ocaml_loop_add_timer(
                           v_loop, caml_copy_int64(0),
                           mock_ocaml_make_closure1(cb1_ok_int, NULL)),
                       0)) == C_ABSTRACT_HTTP_ERR_NOMEM);
  {
    value tr = cah_ocaml_loop_add_timer(
        v_loop, caml_copy_int64(0), mock_ocaml_make_closure1(cb1_ok_int, NULL));
    value tr2 =
        cah_ocaml_loop_add_timer(v_loop, caml_copy_int64(5000),
                                 mock_ocaml_make_closure1(cb1_ok_int, NULL));
    assert(Int_val(Field(tr, 0)) == 0);
    assert(Int_val(cah_ocaml_loop_cancel_timer(v_loop, Field(tr2, 1))) == 0);
  }
  assert(Int_val(cah_ocaml_loop_tick(v_loop)) == 0);
  assert(Int_val(cah_ocaml_loop_wakeup(v_loop)) == 0);
  assert(Int_val(cah_ocaml_loop_remove_fd(v_loop, Val_int(pipe_fds[0]))) == 0);
  assert(Int_val(cah_ocaml_loop_stop(v_loop)) == 0);
  assert(Int_val(cah_ocaml_loop_run(v_loop)) == 0);
  assert(Int_val(cah_ocaml_loop_test_unstop(v_loop)) == 0);
  (void)CAH_TEST_CLOSE_FD(pipe_fds[0]);
  (void)CAH_TEST_CLOSE_FD(pipe_fds[1]);
  (void)cah_ocaml_box_close(v_loop);
  /* Closed loop checks */
  assert(Int_val(Field(cah_ocaml_loop_get_backend(v_loop), 0)) != 0);
  assert(Int_val(cah_ocaml_loop_run(v_loop)) != 0);
  assert(Int_val(cah_ocaml_loop_tick(v_loop)) != 0);
  assert(Int_val(cah_ocaml_loop_stop(v_loop)) != 0);
  assert(Int_val(cah_ocaml_loop_test_unstop(v_loop)) != 0);
  assert(Int_val(cah_ocaml_loop_add_fd(
             v_loop, Val_int(0), Val_int(1),
             mock_ocaml_make_closure2(cb2_ok_zero, NULL))) != 0);
  assert(Int_val(cah_ocaml_loop_mod_fd(v_loop, Val_int(0), Val_int(1))) != 0);
  assert(Int_val(cah_ocaml_loop_remove_fd(v_loop, Val_int(0))) != 0);
  assert(Int_val(Field(cah_ocaml_loop_add_timer(
                           v_loop, caml_copy_int64(0),
                           mock_ocaml_make_closure1(cb1_ok_int, NULL)),
                       0)) != 0);
  assert(Int_val(cah_ocaml_loop_cancel_timer(v_loop, Val_int(1))) != 0);
  assert(Int_val(cah_ocaml_loop_wakeup(v_loop)) != 0);

  /* External EventLoop hooks */
  {
    value h6 = caml_alloc_small(6u, 0);
    Field(h6, 0) = mock_ocaml_make_closure2(cb2_ok_zero, NULL);
    Field(h6, 1) = mock_ocaml_make_closure2(cb2_ok_zero, NULL);
    Field(h6, 2) = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    Field(h6, 3) = mock_ocaml_make_closure1(cb1_ok_int, (void *)5);
    Field(h6, 4) = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    Field(h6, 5) = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    cah_ocaml_test_set_fail_after(1);
    assert(Int_val(Field(cah_ocaml_loop_create_external(Val_int(0), h6), 0)) ==
           C_ABSTRACT_HTTP_ERR_NOMEM);
    v_ext_loop = must_ok_opt(cah_ocaml_loop_create_external(Val_int(0), h6));
    assert(Int_val(cah_ocaml_loop_add_fd(
               v_ext_loop, Val_int(1), Val_int(1),
               mock_ocaml_make_closure2(cb2_ok_zero, NULL))) == 0);
    assert(Int_val(cah_ocaml_loop_mod_fd(v_ext_loop, Val_int(1), Val_int(2))) ==
           0);
    assert(Int_val(cah_ocaml_loop_remove_fd(v_ext_loop, Val_int(1))) == 0);
    assert(Int_val(Field(cah_ocaml_loop_add_timer(
                             v_ext_loop, caml_copy_int64(10),
                             mock_ocaml_make_closure1(cb1_ok_int, NULL)),
                         1)) == 5);
    assert(Int_val(cah_ocaml_loop_cancel_timer(v_ext_loop, Val_int(5))) == 0);
    assert(Int_val(cah_ocaml_loop_wakeup(v_ext_loop)) == 0);
    (void)cah_ocaml_box_close(v_ext_loop);
    /* Error branch in cah_ext_loop_add_timer */
    Field(h6, 3) = mock_ocaml_make_closure1(cb1_err_nonzero, NULL);
    v_ext_loop = must_ok_opt(cah_ocaml_loop_create_external(Val_int(0), h6));
    assert(Int_val(Field(cah_ocaml_loop_add_timer(
                             v_ext_loop, caml_copy_int64(10),
                             mock_ocaml_make_closure1(cb1_ok_int, NULL)),
                         0)) == 22);
    (void)cah_ocaml_box_close(v_ext_loop);
  }

  /* 2. Mutex, Cond & ThreadPool (including foreign thread failure toggles!) */
  v_mtx = must_ok_opt(cah_ocaml_mutex_create(Val_int(0)));
  v_cond = must_ok_opt(cah_ocaml_cond_create(Val_int(0)));
  {
    struct CondSync cs;
    cs.v_mtx = v_mtx;
    cs.v_cond = v_cond;
    cs.ready = 0;
    assert(Int_val(cah_ocaml_mutex_lock(v_mtx)) == 0);
    assert(pthread_create(&th, NULL, cond_signaler_fn, &cs) == 0);
    cs.ready = 1;
    assert(Int_val(cah_ocaml_cond_wait(v_cond, v_mtx)) == 0);
    assert(Int_val(cah_ocaml_mutex_unlock(v_mtx)) == 0);
    (void)pthread_join(th, NULL);
  }
  assert(Int_val(cah_ocaml_cond_signal(v_cond)) == 0);
  assert(Int_val(cah_ocaml_cond_broadcast(v_cond)) == 0);
  (void)cah_ocaml_box_close(v_mtx);
  assert(Int_val(cah_ocaml_cond_wait(v_cond, v_mtx)) != 0);
  (void)cah_ocaml_box_close(v_cond);
  assert(Int_val(cah_ocaml_mutex_lock(v_mtx)) != 0);
  assert(Int_val(cah_ocaml_mutex_unlock(v_mtx)) != 0);
  assert(Int_val(cah_ocaml_cond_wait(v_cond, v_mtx)) != 0);
  assert(Int_val(cah_ocaml_cond_signal(v_cond)) != 0);
  assert(Int_val(cah_ocaml_cond_broadcast(v_cond)) != 0);

  assert(Int_val(Field(cah_ocaml_thread_pool_create(Val_int(0), Val_int(0)),
                       0)) != 0);
  v_pool = must_ok_opt(cah_ocaml_thread_pool_create(Val_int(0), Val_int(1)));
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(cah_ocaml_thread_pool_push(
             v_pool, mock_ocaml_make_closure1(cb1_ok_int, NULL))) ==
         C_ABSTRACT_HTTP_ERR_NOMEM);
  cah_ocaml_test_set_fail_after(2);
  assert(Int_val(cah_ocaml_thread_pool_push(
             v_pool, mock_ocaml_make_closure1(cb1_ok_int, NULL))) ==
         C_ABSTRACT_HTTP_ERR_NOMEM);
  assert(Int_val(cah_ocaml_thread_pool_push(
             v_pool, mock_ocaml_make_closure1(cb1_ok_int, NULL))) == 0);
  assert(Int_val(cah_ocaml_thread_pool_push(
             v_pool, mock_ocaml_make_closure1(cb1_err_zero_long, NULL))) == 0);
  assert(Int_val(cah_ocaml_thread_pool_push(
             v_pool, mock_ocaml_make_closure1(cb1_exn, NULL))) == 0);
  (void)cah_ocaml_box_close(v_pool);
  assert(Int_val(cah_ocaml_thread_pool_push(
             v_pool, mock_ocaml_make_closure1(cb1_ok_int, NULL))) != 0);

  /* Foreign thread registration failure branches (`cah_cb_enter_ocaml`) */
  cah_ocaml_test_set_thread_reg_fail(1);
  v_pool = must_ok_opt(cah_ocaml_thread_pool_create(Val_int(0), Val_int(1)));
  assert(Int_val(cah_ocaml_thread_pool_push(
             v_pool, mock_ocaml_make_closure1(cb1_ok_int, NULL))) == 0);
  (void)cah_ocaml_box_close(v_pool);
  cah_ocaml_test_set_thread_reg_fail(0);

  mock_ocaml_set_thread_register_rc(0);
  v_pool = must_ok_opt(cah_ocaml_thread_pool_create(Val_int(0), Val_int(1)));
  assert(Int_val(cah_ocaml_thread_pool_push(
             v_pool, mock_ocaml_make_closure1(cb1_ok_int, NULL))) == 0);
  (void)cah_ocaml_box_close(v_pool);
  mock_ocaml_set_thread_register_rc(1);

  /* External ThreadPool */
  cah_ocaml_test_set_fail_after(1);
  assert(
      Int_val(Field(cah_ocaml_thread_pool_create_external(
                        Val_int(0), mock_ocaml_make_closure1(cb1_ok_int, NULL)),
                    0)) == C_ABSTRACT_HTTP_ERR_NOMEM);
  v_ext_pool = must_ok_opt(cah_ocaml_thread_pool_create_external(
      Val_int(0), mock_ocaml_make_closure1(cb1_ok_int, NULL)));
  assert(Int_val(cah_ocaml_thread_pool_push(
             v_ext_pool, mock_ocaml_make_closure1(cb1_ok_int, NULL))) == 0);
  (void)cah_ocaml_box_close(v_ext_pool);
  /* External ThreadPool push gate returning Error */
  v_ext_pool = must_ok_opt(cah_ocaml_thread_pool_create_external(
      Val_int(0), mock_ocaml_make_closure1(cb1_err_nonzero, NULL)));
  assert(Int_val(cah_ocaml_thread_pool_push(
             v_ext_pool, mock_ocaml_make_closure1(cb1_ok_int, NULL))) == 22);
  (void)cah_ocaml_box_close(v_ext_pool);

  /* 3. TLS with & without destructor + thread exit (normal & reg-fail) */
  g_tls_dtor_ran = 0;
  v_tls = must_ok_opt(cah_ocaml_tls_key_create(
      Val_int(0),
      cah_alloc_some(mock_ocaml_make_closure1(cb1_tls_dtor, NULL))));
  v_tls_nodtor = must_ok_opt(cah_ocaml_tls_key_create(Val_int(0), Val_int(0)));
  assert(Int_val(cah_ocaml_tls_set(v_tls_nodtor, Val_int(12))) == 0);
  assert(Int_val(cah_ocaml_tls_set(v_tls_nodtor, Val_int(0))) == 0);
  assert(pthread_create(&th, NULL, tls_worker_fn, (void *)(intptr_t)v_tls) ==
         0);
  (void)pthread_join(th, NULL);
  assert(g_tls_dtor_ran == 77);
  cah_ocaml_test_set_thread_reg_fail(1);
  assert(pthread_create(&th, NULL, tls_worker_fn, (void *)(intptr_t)v_tls) ==
         0);
  (void)pthread_join(th, NULL);
  cah_ocaml_test_set_thread_reg_fail(0);
  (void)cah_ocaml_box_close(v_tls);
  (void)cah_ocaml_box_close(v_tls_nodtor);
  assert(Int_val(cah_ocaml_tls_set(v_tls, Val_int(1))) != 0);
  assert(Int_val(Field(cah_ocaml_tls_get(v_tls), 0)) != 0);

  /* 4. Coroutine native + custom hooks */
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(Field(cah_ocaml_coroutine_create(
                           Val_int(0), Val_int(0),
                           mock_ocaml_make_closure1(cb1_coro_yield_once, NULL)),
                       0)) == C_ABSTRACT_HTTP_ERR_NOMEM);
  v_co = must_ok_opt(cah_ocaml_coroutine_create(
      Val_int(0), Val_int(0),
      mock_ocaml_make_closure1(cb1_coro_yield_once, NULL)));
  assert(Bool_val(Field(cah_ocaml_coroutine_is_done(v_co), 1)) == 0);
  assert(Int_val(cah_ocaml_coroutine_resume(v_co)) == 0);
  assert(Bool_val(Field(cah_ocaml_coroutine_is_done(v_co), 1)) == 0);
  assert(Int_val(cah_ocaml_coroutine_resume(v_co)) == 0);
  assert(Bool_val(Field(cah_ocaml_coroutine_is_done(v_co), 1)) == 1);
  (void)cah_ocaml_box_close(v_co);
  assert(Int_val(cah_ocaml_coroutine_resume(v_co)) != 0);
  assert(Int_val(Field(cah_ocaml_coroutine_is_done(v_co), 0)) != 0);

  {
    value ch5 = caml_alloc_small(5u, 0);
    Field(ch5, 0) = mock_ocaml_make_closure1(cb1_ok_int, (void *)1);
    Field(ch5, 1) = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    Field(ch5, 2) = mock_ocaml_make_closure1(cb1_ok_int, (void *)1);
    Field(ch5, 3) = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    Field(ch5, 4) = mock_ocaml_make_closure1(cb1_ok_int, (void *)1);
    assert(Int_val(cah_ocaml_coroutine_set_hooks(cah_alloc_some(ch5))) == 0);
    cah_ocaml_test_set_fail_after(
        2); /* Fail CahExtCoro alloc in ext_coro_init */
    assert(Int_val(Field(cah_ocaml_coroutine_create(
                             Val_int(0), Val_int(0),
                             mock_ocaml_make_closure1(cb1_ok_int, NULL)),
                         0)) != 0);
    v_co = must_ok_opt(cah_ocaml_coroutine_create(
        Val_int(0), Val_int(0), mock_ocaml_make_closure1(cb1_ok_int, NULL)));
    assert(Int_val(cah_ocaml_coroutine_resume(v_co)) == 0);
    /* Second resume exercises ec->executed == 1 */
    assert(Int_val(cah_ocaml_coroutine_resume(v_co)) == 0);
    assert(Int_val(cah_ocaml_coroutine_yield(Val_unit)) == 0);
    assert(Bool_val(Field(cah_ocaml_coroutine_is_done(v_co), 1)) == 1);
    (void)cah_ocaml_box_close(v_co);
    /* Resume with run_body == 0 and error branches on resume / is_done */
    Field(ch5, 2) = mock_ocaml_make_closure1(cb1_ok_int, (void *)0);
    Field(ch5, 4) = mock_ocaml_make_closure1(cb1_err_nonzero, NULL);
    assert(Int_val(cah_ocaml_coroutine_set_hooks(cah_alloc_some(ch5))) == 0);
    v_co = must_ok_opt(cah_ocaml_coroutine_create(
        Val_int(0), Val_int(0), mock_ocaml_make_closure1(cb1_ok_int, NULL)));
    assert(Int_val(cah_ocaml_coroutine_resume(v_co)) == 0);
    assert(Int_val(Field(cah_ocaml_coroutine_is_done(v_co), 0)) == 22);
    Field(ch5, 2) = mock_ocaml_make_closure1(cb1_err_nonzero, NULL);
    assert(Int_val(cah_ocaml_coroutine_set_hooks(cah_alloc_some(ch5))) == 0);
    assert(Int_val(cah_ocaml_coroutine_resume(v_co)) == 22);
    (void)cah_ocaml_box_close(v_co);
    /* Error branch on init hook */
    Field(ch5, 0) = mock_ocaml_make_closure1(cb1_err_zero_long, NULL);
    assert(Int_val(cah_ocaml_coroutine_set_hooks(cah_alloc_some(ch5))) == 0);
    assert(Int_val(Field(cah_ocaml_coroutine_create(
                             Val_int(0), Val_int(0),
                             mock_ocaml_make_closure1(cb1_ok_int, NULL)),
                         0)) != 0);
    assert(Int_val(cah_ocaml_coroutine_set_hooks(Val_int(0))) == 0);
  }

  /* 5. Actor & MessageBus native + custom hooks */
  v_bus = must_ok_opt(cah_ocaml_message_bus_create(Val_int(0)));
  v_actor = must_ok_opt(cah_ocaml_actor_spawn(
      Val_int(0), v_bus, caml_copy_string("worker"), Val_int(42),
      mock_ocaml_make_closure2(cb2_ok_zero, NULL)));
  assert(Int_val(Field(cah_ocaml_actor_get_state_slot(v_actor), 1)) == 42);
  assert(strcmp(String_val(Field(cah_ocaml_actor_get_name(v_actor), 1)),
                "worker") == 0);
  assert(Int_val(cah_ocaml_actor_send(v_bus, cah_alloc_some(v_actor), v_actor,
                                      Val_int(1), Val_int(99))) == 0);
  assert(Int_val(Field(cah_ocaml_message_bus_process(v_bus), 1)) == 1);
  {
    value v_actor2 = must_ok_opt(cah_ocaml_actor_spawn(
        Val_int(0), v_bus, caml_copy_string("worker2"), Val_int(43),
        mock_ocaml_make_closure2(cb2_ok_zero, NULL)));
    assert(Int_val(cah_ocaml_actor_send(v_bus, cah_alloc_some(v_actor),
                                        v_actor2, Val_int(1), Val_int(7))) ==
           0);
    assert(Int_val(Field(cah_ocaml_message_bus_process(v_bus), 1)) == 1);
    (void)cah_ocaml_box_close(v_actor2);
    /* Closed sender with open receiver */
    assert(Int_val(cah_ocaml_actor_send(v_bus, cah_alloc_some(v_actor2),
                                        v_actor, Val_int(1), Val_int(0))) != 0);
  }
  /* Send then close actor before process -> hits slot == NULL in handler! */
  assert(Int_val(cah_ocaml_actor_send(v_bus, Val_int(0), v_actor, Val_int(1),
                                      Val_int(0))) == 0);
  (void)cah_ocaml_box_close(v_actor);
  (void)cah_ocaml_message_bus_process(v_bus);
  assert(Int_val(cah_ocaml_actor_send(v_bus, Val_int(0), v_actor, Val_int(1),
                                      Val_int(0))) != 0);
  assert(Int_val(Field(cah_ocaml_actor_get_state_slot(v_actor), 0)) != 0);
  assert(Int_val(Field(cah_ocaml_actor_get_name(v_actor), 0)) != 0);
  (void)cah_ocaml_box_close(v_bus);
  assert(Int_val(cah_ocaml_actor_send(v_bus, Val_int(0), v_actor, Val_int(1),
                                      Val_int(0))) != 0);
  assert(Int_val(Field(cah_ocaml_message_bus_process(v_bus), 0)) != 0);
  assert(Int_val(Field(cah_ocaml_actor_spawn(
                           Val_int(0), v_bus, caml_copy_string("w"), Val_int(1),
                           mock_ocaml_make_closure2(cb2_ok_zero, NULL)),
                       0)) != 0);

  {
    value ah7 = caml_alloc_small(7u, 0);
    Field(ah7, 0) = mock_ocaml_make_closure1(cb1_ok_int, (void *)1);
    Field(ah7, 1) = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    Field(ah7, 2) = mock_ocaml_make_closure1(cb1_ok_int, (void *)3);
    Field(ah7, 3) = mock_ocaml_make_closure3(cb3_ok_zero, NULL);
    Field(ah7, 4) = mock_ocaml_make_closure3(cb3_ok_zero, NULL);
    Field(ah7, 5) = mock_ocaml_make_closure1(cb1_ok_int, (void *)88);
    Field(ah7, 6) = mock_ocaml_make_closure1(cb1_actor_name, NULL);
    assert(Int_val(cah_ocaml_actor_set_hooks(cah_alloc_some(ah7))) == 0);
    v_bus = must_ok_opt(cah_ocaml_message_bus_create(Val_int(0)));
    v_actor = must_ok_opt(cah_ocaml_actor_spawn(
        Val_int(0), v_bus, caml_copy_string("ext"), Val_int(88),
        mock_ocaml_make_closure2(cb2_ok_zero, NULL)));
    assert(Int_val(cah_ocaml_actor_send(v_bus, Val_int(0), v_actor, Val_int(2),
                                        Val_int(5))) == 0);
    assert(Int_val(Field(cah_ocaml_message_bus_process(v_bus), 1)) == 3);
    assert(Int_val(Field(cah_ocaml_actor_get_state_slot(v_actor), 1)) == 88);
    assert(strcmp(String_val(Field(cah_ocaml_actor_get_name(v_actor), 1)),
                  "hooked-actor") == 0);
    (void)cah_ocaml_box_close(v_actor);
    (void)cah_ocaml_box_close(v_bus);
    /* Error branches on actor_spawn, get_state, get_name, and bus_init */
    Field(ah7, 3) = mock_ocaml_make_closure3(cb3_ok_zero, NULL);
    Field(ah7, 5) = mock_ocaml_make_closure1(cb1_err_nonzero, NULL);
    Field(ah7, 6) = mock_ocaml_make_closure1(cb1_err_nonzero, NULL);
    assert(Int_val(cah_ocaml_actor_set_hooks(cah_alloc_some(ah7))) == 0);
    v_bus = must_ok_opt(cah_ocaml_message_bus_create(Val_int(0)));
    v_actor = must_ok_opt(cah_ocaml_actor_spawn(
        Val_int(0), v_bus, caml_copy_string("ext2"), Val_int(1),
        mock_ocaml_make_closure2(cb2_ok_zero, NULL)));
    assert(Int_val(Field(cah_ocaml_actor_get_state_slot(v_actor), 0)) == 22);
    assert(Int_val(Field(cah_ocaml_actor_get_name(v_actor), 0)) == 22);
    (void)cah_ocaml_box_close(v_actor);
    (void)cah_ocaml_box_close(v_bus);
    Field(ah7, 0) = mock_ocaml_make_closure1(cb1_err_nonzero, NULL);
    assert(Int_val(cah_ocaml_actor_set_hooks(cah_alloc_some(ah7))) == 0);
    assert(Int_val(Field(cah_ocaml_message_bus_create(Val_int(0)), 0)) == 22);
    assert(Int_val(cah_ocaml_actor_set_hooks(Val_int(0))) == 0);
  }

  /* 6. Process & Ipc_pipe native + custom hooks */
  v_pipe = must_ok_opt(cah_ocaml_ipc_pipe_create(Val_int(0)));
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(cah_ocaml_ipc_pipe_write(v_pipe, caml_copy_string("hi"))) ==
         C_ABSTRACT_HTTP_ERR_NOMEM);
  assert(Int_val(cah_ocaml_ipc_pipe_write(v_pipe, caml_copy_string("hi"))) ==
         0);
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(Field(cah_ocaml_ipc_pipe_read(v_pipe, Val_int(2)), 0)) ==
         C_ABSTRACT_HTTP_ERR_NOMEM);
  assert(Int_val(Field(cah_ocaml_ipc_pipe_read(v_pipe, Val_int(2)), 0)) == 0);
  (void)cah_ocaml_box_close(v_pipe);
  assert(Int_val(cah_ocaml_ipc_pipe_write(v_pipe, caml_copy_string("hi"))) !=
         0);
  assert(Int_val(Field(cah_ocaml_ipc_pipe_read(v_pipe, Val_int(2)), 0)) != 0);

  /* Custom ProcessHooks: spawn, ipc_write, ipc_read, wait_and_free, box close
   */
  {
    value ph4 = caml_alloc_small(4u, 0);
    value sp;
    value tup;
    Field(ph4, 0) = mock_ocaml_make_closure1(cb1_proc_spawn, NULL);
    Field(ph4, 1) = mock_ocaml_make_closure1(cb1_ok_int, (void *)0);
    Field(ph4, 2) = mock_ocaml_make_closure2(cb2_ok_zero, NULL);
    Field(ph4, 3) = mock_ocaml_make_closure2(cb2_proc_read, (void *)"01234567");
    assert(Int_val(cah_ocaml_process_set_hooks(cah_alloc_some(ph4))) == 0);
    cah_ocaml_test_set_fail_after(1);
    assert(Int_val(Field(cah_ocaml_process_spawn(Val_int(0)), 0)) ==
           C_ABSTRACT_HTTP_ERR_NOMEM);
    cah_ocaml_test_set_fail_after(2);
    assert(Int_val(Field(cah_ocaml_process_spawn(Val_int(0)), 0)) ==
           C_ABSTRACT_HTTP_ERR_NOMEM);
    tup = must_ok_opt(cah_ocaml_process_spawn(Val_int(0)));
    assert(Int_val(cah_ocaml_ipc_pipe_write(Field(tup, 1),
                                            caml_copy_string("msg"))) == 0);
    assert(Int_val(cah_ocaml_ipc_pipe_write(Field(tup, 1),
                                            caml_alloc_string(0u))) == 0);
    /* got >= len (8 >= 5) */
    assert(Int_val(Field(cah_ocaml_ipc_pipe_read(Field(tup, 2), Val_int(5)),
                         0)) == 0);
    /* got < len (2 < 5) */
    Field(ph4, 3) = mock_ocaml_make_closure2(cb2_proc_read, (void *)"ab");
    assert(Int_val(cah_ocaml_process_set_hooks(cah_alloc_some(ph4))) == 0);
    assert(Int_val(Field(cah_ocaml_ipc_pipe_read(Field(tup, 2), Val_int(5)),
                         0)) == 0);
    /* got == 0 */
    Field(ph4, 3) = mock_ocaml_make_closure2(cb2_proc_read, (void *)"");
    assert(Int_val(cah_ocaml_process_set_hooks(cah_alloc_some(ph4))) == 0);
    assert(Int_val(Field(cah_ocaml_ipc_pipe_read(Field(tup, 2), Val_int(5)),
                         0)) == 0);
    /* ipc_read error */
    Field(ph4, 3) = mock_ocaml_make_closure2(cb2_err_zero, NULL);
    assert(Int_val(cah_ocaml_process_set_hooks(cah_alloc_some(ph4))) == 0);
    assert(Int_val(Field(cah_ocaml_ipc_pipe_read(Field(tup, 2), Val_int(5)),
                         0)) != 0);
    assert(Int_val(Field(cah_ocaml_process_wait_and_free(Field(tup, 0)), 0)) ==
           0);
    /* Second wait on closed process -> error */
    assert(Int_val(Field(cah_ocaml_process_wait_and_free(Field(tup, 0)), 0)) !=
           0);
    (void)cah_ocaml_box_close(Field(tup, 1));
    (void)cah_ocaml_box_close(Field(tup, 2));

    /* Also test CAH_HDL_PROCESS close via cah_ocaml_box_close directly */
    sp = must_ok_opt(cah_ocaml_process_spawn(Val_int(0)));
    assert(Int_val(cah_ocaml_box_close(Field(sp, 0))) == 0);
    (void)cah_ocaml_box_close(Field(sp, 1));
    (void)cah_ocaml_box_close(Field(sp, 2));

    /* Spawn failure branch */
    Field(ph4, 0) = mock_ocaml_make_closure1(cb1_err_zero_long, NULL);
    assert(Int_val(cah_ocaml_process_set_hooks(cah_alloc_some(ph4))) == 0);
    assert(Int_val(Field(cah_ocaml_process_spawn(Val_int(0)), 0)) != 0);
    assert(Int_val(cah_ocaml_process_set_hooks(Val_int(0))) == 0);
  }

  /* 7. CMP adapter, inject_config, ProgressBinding & callbacks */
  assert(Int_val(Field(cah_ocaml_cmp_modality_adapter(Val_int(0)), 0)) == 0);
  {
    value v_cfg = must_ok_opt(cah_ocaml_config_create(Val_int(0)));
    assert(Int_val(cah_ocaml_cmp_inject_config(Val_int(2), Val_int(1),
                                               Val_int(4), v_cfg)) == 0);
    (void)cah_ocaml_box_close(v_cfg);
    assert(Int_val(cah_ocaml_cmp_inject_config(Val_int(2), Val_int(1),
                                               Val_int(4), v_cfg)) != 0);
  }
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(Field(cah_ocaml_cmp_binding_create(Val_int(0), Val_int(1),
                                                    Val_int(2), Val_int(0),
                                                    Val_int(0)),
                       0)) == C_ABSTRACT_HTTP_ERR_NOMEM);
  cah_ocaml_test_set_fail_after(2);
  assert(Int_val(Field(cah_ocaml_cmp_binding_create(Val_int(0), Val_int(1),
                                                    Val_int(2), Val_int(0),
                                                    Val_int(0)),
                       0)) == C_ABSTRACT_HTTP_ERR_NOMEM);
  v_cmp = must_ok_opt(cah_ocaml_cmp_binding_create(
      Val_int(0), Val_int(1), Val_int(2),
      cah_alloc_some(mock_ocaml_make_closure2(cb2_ok_zero, NULL)),
      cah_alloc_some(mock_ocaml_make_closure3(cb3_ok_zero, NULL))));
  assert(Int_val(cah_ocaml_cmp_progress_adapter(cah_alloc_some(v_cmp),
                                                caml_copy_int64(50),
                                                caml_copy_int64(100))) == 0);
  assert(Int_val(cah_ocaml_cmp_progress_adapter(Val_int(0), caml_copy_int64(0),
                                                caml_copy_int64(0))) == 0);
  assert(Int_val(cah_ocaml_cmp_binding_set_cancel(v_cmp, Val_true)) == 0);
  assert(Int_val(cah_ocaml_cmp_progress_adapter(cah_alloc_some(v_cmp),
                                                caml_copy_int64(50),
                                                caml_copy_int64(100))) != 0);
  assert(Int_val(cah_ocaml_cmp_binding_set_cancel(v_cmp, Val_false)) == 0);

  /* Also exercise update_progress directly without framework_cb, and vice versa
   */
  {
    value v_cmp2 = must_ok_opt(cah_ocaml_cmp_binding_create(
        Val_int(0), Val_int(1), Val_int(2),
        cah_alloc_some(mock_ocaml_make_closure2(cb2_ok_zero, NULL)),
        Val_int(0)));
    value v_cmp3 = must_ok_opt(cah_ocaml_cmp_binding_create(
        Val_int(0), Val_int(1), Val_int(2), Val_int(0),
        cah_alloc_some(mock_ocaml_make_closure3(cb3_ok_zero, NULL))));
    assert(Int_val(cah_ocaml_cmp_progress_adapter(cah_alloc_some(v_cmp2),
                                                  caml_copy_int64(25),
                                                  caml_copy_int64(100))) == 0);
    assert(Int_val(cah_ocaml_cmp_progress_adapter(cah_alloc_some(v_cmp3),
                                                  caml_copy_int64(25),
                                                  caml_copy_int64(100))) == 0);
    (void)cah_ocaml_box_close(v_cmp2);
    (void)cah_ocaml_box_close(v_cmp3);
  }

  v_req = must_ok_opt(cah_ocaml_request_create(Val_int(0)));
  assert(Int_val(cah_ocaml_cmp_bind_request(v_req, cah_alloc_some(v_cmp))) ==
         0);
  assert(Int_val(cah_ocaml_cmp_bind_request(v_req, Val_int(0))) == 0);
  (void)cah_ocaml_box_close(v_cmp);
  assert(Int_val(cah_ocaml_cmp_binding_set_cancel(v_cmp, Val_true)) != 0);
  assert(Int_val(cah_ocaml_cmp_progress_adapter(cah_alloc_some(v_cmp),
                                                caml_copy_int64(0),
                                                caml_copy_int64(0))) != 0);
  assert(Int_val(cah_ocaml_cmp_bind_request(v_req, cah_alloc_some(v_cmp))) !=
         0);
  (void)cah_ocaml_box_close(v_req);
  assert(Int_val(cah_ocaml_cmp_bind_request(v_req, Val_int(0))) != 0);
}

/* =========================================================================
 * Section 4: Live Loopback HTTP, Streaming, Multi, Raw TLS, WS, SSE & OAuth2
 * ========================================================================= */

/** @brief Upload state for `read_chunk` callback test. */
struct UploadState {
  int step;
  int mode; /* 0 = normal, 1 = out-of-range byte count */
};

/** @brief Mock 2-arg `read_chunk` callback. */
static value cb2_read_chunk(void *env, value v_buf, value v_cap) {
  struct UploadState *us = (struct UploadState *)env;
  (void)v_cap;
  if (us->mode == 1) {
    return mock_ocaml_result_ok(Val_int(-5));
  }
  if (us->mode == 2) {
    return mock_ocaml_result_ok(Val_int(Int_val(v_cap) + 10));
  }
  if (us->step == 0) {
    us->step = 1;
    memcpy(Bytes_val(v_buf), "up-data", 7u);
    return mock_ocaml_result_ok(Val_int(7));
  }
  return mock_ocaml_result_ok(Val_int(0));
}

/** @brief Mock 3-arg WebSocket `on_message` callback setting cancel flag. */
static value cb3_ws_msg(void *env, value v_op, value v_bytes, value v_fin) {
  value v_flag = (value)(intptr_t)env;
  (void)v_op;
  (void)v_bytes;
  (void)v_fin;
  if (v_flag != Val_unit) {
    (void)cah_ocaml_cancel_flag_set(v_flag, Val_int(1));
  }
  return mock_ocaml_result_ok(Val_int(0));
}

/** @brief Mock 3-arg SSE `on_event` callback. */
static value cb3_sse_evt(void *env, value v_id, value v_ev, value v_data) {
  int *cnt = (int *)env;
  (void)v_id;
  (void)v_ev;
  (void)v_data;
  (*cnt)++;
  return mock_ocaml_result_ok(Val_int(0));
}

/** @brief Cleartext socket pass-through TLS `open` hook for testing `https://`
 * over loopback! */
static value cb2_tls_open(void *env, value v_fd, value v_host) {
  (void)env;
  (void)v_host;
  return mock_ocaml_result_ok(v_fd);
}

/** @brief Cleartext pass-through TLS `read` hook reading from `fd`. */
static value cb2_tls_read(void *env, value v_fd, value v_cap) {
  int fd = Int_val(v_fd);
  int cap = Int_val(v_cap);
  char buf[4096];
  int n;
  value tup = caml_alloc_small(2u, 0);
  (void)env;
  if (cap > (int)sizeof(buf)) {
    cap = (int)sizeof(buf);
  }
  n = (int)recv((cah_test_sock_t)fd, buf, (cah_test_iolen_t)cap, 0);
  Field(tup, 0) = (n > 0) ? caml_alloc_initialized_string((size_t)n, buf)
                          : caml_alloc_string(0u);
  Field(tup, 1) = Val_int(0);
  return mock_ocaml_result_ok(tup);
}

/** @brief Cleartext pass-through TLS `write` hook writing to `fd`. */
static value cb2_tls_write(void *env, value v_fd, value v_str) {
  int fd = Int_val(v_fd);
  size_t len = caml_string_length(v_str);
  int n = (len > 0u) ? (int)send((cah_test_sock_t)fd, String_val(v_str),
                                 (cah_test_iolen_t)len, 0)
                     : 0;
  value tup = caml_alloc_small(2u, 0);
  (void)env;
  Field(tup, 0) = Val_int(n > 0 ? n : 0);
  Field(tup, 1) = Val_int(0);
  return mock_ocaml_result_ok(tup);
}

/** @brief Background browser thread hitting OAuth2 localhost intercept port. */
static void *oauth2_browser_thread(void *arg) {
  int raw_port = *((int *)arg);
  int is_bad = raw_port < 0;
  int port = is_bad ? -raw_port : raw_port;
  int fd;
  struct sockaddr_in addr;
  char req[256];
  char buf[256];
  test_sleep_us(25000L);
  fd = (int)socket(AF_INET, SOCK_STREAM, 0);
  if (fd >= 0) {
    memset(&addr, 0, sizeof(addr));
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = inet_addr("127.0.0.1");
    addr.sin_port = htons((unsigned short)port);
    if (connect((cah_test_sock_t)fd, (struct sockaddr *)&addr,
                (socklen_t)sizeof(addr)) == 0) {
      int n = is_bad
                  ? sprintf(req, "POST / HTTP/1.1\r\n\r\n")
                  : sprintf(req,
                            "GET /?code=ac_777&state=st_1 HTTP/1.1\r\n"
                            "Host: 127.0.0.1:%d\r\nConnection: close\r\n\r\n",
                            port);
      (void)send((cah_test_sock_t)fd, req, (cah_test_iolen_t)n, 0);
      (void)recv((cah_test_sock_t)fd, buf, (cah_test_iolen_t)sizeof(buf), 0);
    }
    (void)CAH_TEST_CLOSE_FD(fd);
  }
  return NULL;
}

/**
 * @brief Exercises live loopback HTTP, streaming callbacks,
 * `client_send_multi`, `raw_send` + custom TLS hooks, WebSockets, SSE, and
 * OAuth2 intercept.
 */
static void test_live_loopback_transfers(void) {
  struct CahLoopbackServer *srv = NULL;
  int port;
  char base_url[128];
  char url[128];
  value v_cli;
  value v_raw;
  value v_loop;
  value v_pool;
  value v_bus;
  value v_req;
  value v_res;
  value r;

  assert(cah_loopback_server_start(&srv) == 0);
  port = cah_loopback_server_port(srv);
  assert(port > 0);
  cah_loopback_server_reset_flaky(srv);
  sprintf(base_url, "http://127.0.0.1:%d", port);

  assert(Int_val(cah_ocaml_global_init(Val_unit)) == 0);
  assert(Int_val(cah_ocaml_raw_global_init(Val_unit)) == 0);

  /* Client lifecycle, attachments, and closed branches */
  v_cli = must_ok_opt(cah_ocaml_client_create(
      Val_int(0), cah_alloc_some(caml_copy_string(base_url)), Val_int(0)));
  assert(!Is_long(Field(cah_ocaml_client_base_url(v_cli), 1)));
  assert(Int_val(cah_ocaml_client_set_base_url(
             v_cli, cah_alloc_some(caml_copy_string(base_url)))) == 0);

  v_loop = must_ok_opt(cah_ocaml_event_loop_create(Val_int(0), Val_int(-1)));
  v_pool = must_ok_opt(cah_ocaml_thread_pool_create(Val_int(0), Val_int(1)));
  v_bus = must_ok_opt(cah_ocaml_message_bus_create(Val_int(0)));
  assert(Int_val(cah_ocaml_client_set_loop(v_cli, cah_alloc_some(v_loop))) ==
         0);
  assert(Int_val(cah_ocaml_client_set_loop(v_cli, Val_int(0))) == 0);
  assert(Int_val(cah_ocaml_client_set_thread_pool(
             v_cli, cah_alloc_some(v_pool))) == 0);
  assert(Int_val(cah_ocaml_client_set_thread_pool(v_cli, Val_int(0))) == 0);
  assert(Int_val(cah_ocaml_client_set_message_bus(v_cli,
                                                  cah_alloc_some(v_bus))) == 0);
  assert(Int_val(cah_ocaml_client_set_message_bus(v_cli, Val_int(0))) == 0);
  (void)cah_ocaml_client_set_apple_nsurlsession(v_cli, Val_true);

  /* Closed loop/pool/bus attach errors */
  {
    value v_closed_loop =
        must_ok_opt(cah_ocaml_event_loop_create(Val_int(0), Val_int(-1)));
    (void)cah_ocaml_box_close(v_closed_loop);
    assert(Int_val(cah_ocaml_client_set_loop(
               v_cli, cah_alloc_some(v_closed_loop))) != 0);
  }
  (void)cah_ocaml_box_close(v_pool);
  (void)cah_ocaml_box_close(v_bus);
  assert(Int_val(cah_ocaml_client_set_thread_pool(
             v_cli, cah_alloc_some(v_pool))) != 0);
  assert(Int_val(cah_ocaml_client_set_message_bus(v_cli,
                                                  cah_alloc_some(v_bus))) != 0);

  /* 1. Live POST /echo with streaming callbacks & response inspection */
  v_req = must_ok_opt(cah_ocaml_request_create(Val_int(0)));
  /* Clear on fresh request (aux == NULL) + OOM on set_read_chunk &
   * set_on_progress */
  assert(Int_val(cah_ocaml_request_set_on_chunk(v_req, Val_int(0))) == 0);
  assert(Int_val(cah_ocaml_request_set_read_chunk(v_req, Val_int(0),
                                                  Val_int(0))) == 0);
  assert(Int_val(cah_ocaml_request_set_on_progress(v_req, Val_int(0))) == 0);
  assert(Int_val(cah_ocaml_ws_set_tls_hooks(v_req, Val_int(0))) == 0);
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(cah_ocaml_request_set_read_chunk(
             v_req, Val_int(1),
             cah_alloc_some(mock_ocaml_make_closure2(cb2_ok_zero, NULL)))) ==
         C_ABSTRACT_HTTP_ERR_NOMEM);
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(cah_ocaml_request_set_on_progress(
             v_req, cah_alloc_some(mock_ocaml_make_closure2(
                        cb2_ok_zero, NULL)))) == C_ABSTRACT_HTTP_ERR_NOMEM);
  cah_ocaml_test_set_fail_after(1);
  assert(Int_val(cah_ocaml_ws_set_tls_hooks(v_req, cah_alloc_some(Val_unit))) ==
         C_ABSTRACT_HTTP_ERR_NOMEM);

  /* Error on client_send (unresolvable / invalid empty URL with no base_url) */
  {
    value v_cli_nobase = must_ok_opt(
        cah_ocaml_client_create(Val_int(0), Val_int(0), Val_int(0)));
    assert(Int_val(Field(cah_ocaml_client_send(Val_int(0), v_cli_nobase, v_req),
                         0)) != 0);
    (void)cah_ocaml_box_close(v_cli_nobase);
  }

  sprintf(url, "http://127.0.0.1:%d/echo", port);
  (void)cah_ocaml_request_set_url(v_req, caml_copy_string(url));
  (void)cah_ocaml_request_set_method(v_req, Val_int(1));
  (void)cah_ocaml_request_set_body_string(
      v_req, caml_alloc_initialized_string(5u, "a\0bcd"));
  assert(Is_long(cah_ocaml_request_take_cb_error(v_req)));

  cah_ocaml_test_set_fail_after(1);
  assert(
      Int_val(cah_ocaml_request_set_on_chunk(
          v_req, cah_alloc_some(mock_ocaml_make_closure1(cb1_ok_int, NULL)))) ==
      C_ABSTRACT_HTTP_ERR_NOMEM);
  assert(Int_val(cah_ocaml_request_set_on_chunk(
             v_req,
             cah_alloc_some(mock_ocaml_make_closure1(cb1_ok_int, NULL)))) == 0);
  assert(Int_val(cah_ocaml_request_set_on_progress(
             v_req, cah_alloc_some(
                        mock_ocaml_make_closure2(cb2_ok_zero, NULL)))) == 0);
  /* Exercise 0-length on_chunk and read_chunk error / >buf_len directly */
  {
    struct HttpRequest *raw_req =
        (struct HttpRequest *)Nativeint_val(cah_ocaml_box_ptr(v_req));
    size_t out_n = 0u;
    char sbuf[4];
    assert(raw_req->on_chunk(raw_req->on_chunk_user_data, "", 0u) == 0);
    (void)cah_ocaml_request_set_read_chunk(
        v_req, Val_int(4),
        cah_alloc_some(mock_ocaml_make_closure2(cb2_err_zero, NULL)));
    assert(raw_req->read_chunk(raw_req->read_chunk_user_data, sbuf, 4u,
                               &out_n) != 0);
    (void)cah_ocaml_request_take_cb_error(v_req);
    (void)cah_ocaml_request_set_read_chunk(v_req, Val_int(0), Val_int(0));
  }
  v_res = must_ok_opt(cah_ocaml_client_send(Val_int(0), v_cli, v_req));
  assert(Int_val(Field(cah_ocaml_response_status(v_res), 1)) == 200);
  assert(Int_val(Field(cah_ocaml_response_header(
                           v_res, caml_copy_string("X-Echo-Method")),
                       0)) == 0);
  assert(Int_val(Field(cah_ocaml_response_headers_list(v_res), 0)) == 0);
  assert(caml_string_length(Field(cah_ocaml_response_body_string(v_res), 1)) ==
         0u);
  assert(!Is_long(Field(cah_ocaml_response_body_bigstring(v_res), 1)));
  (void)cah_ocaml_box_close(v_res);

  /* Clear streaming callbacks */
  assert(Int_val(cah_ocaml_request_set_on_chunk(v_req, Val_int(0))) == 0);
  assert(Int_val(cah_ocaml_request_set_on_progress(v_req, Val_int(0))) == 0);
  assert(Int_val(cah_ocaml_request_set_read_chunk(v_req, Val_int(0),
                                                  Val_int(0))) == 0);

  /* 2. Raw transport + read_chunk (normal & out-of-range error) + custom TLS!
   */
  v_raw = must_ok_opt(cah_ocaml_raw_transport_create(Val_int(0)));
  {
    value v_cfg = must_ok_opt(cah_ocaml_config_create(Val_int(0)));
    value v_closed_raw =
        must_ok_opt(cah_ocaml_raw_transport_create(Val_int(0)));
    assert(Int_val(cah_ocaml_raw_apply_config(v_raw, v_cfg)) == 0);
    (void)cah_ocaml_box_close(v_closed_raw);
    assert(Int_val(cah_ocaml_raw_apply_config(v_closed_raw, v_cfg)) != 0);
    (void)cah_ocaml_box_close(v_cfg);
    assert(Int_val(cah_ocaml_raw_apply_config(v_raw, v_cfg)) != 0);
  }
  {
    struct UploadState us;
    us.step = 0;
    us.mode = 0;
    (void)cah_ocaml_request_set_body_string(v_req, caml_alloc_string(0u));
    assert(Int_val(cah_ocaml_request_set_read_chunk(
               v_req, Val_int(7),
               cah_alloc_some(
                   mock_ocaml_make_closure2(cb2_read_chunk, &us)))) == 0);
    v_res = must_ok_opt(cah_ocaml_raw_send(Val_int(0), v_raw, v_req));
    assert(Int_val(Field(cah_ocaml_response_status(v_res), 1)) == 200);
    assert(!Is_long(Field(
        cah_ocaml_response_header(v_res, caml_copy_string("X-Echo-Method")),
        1)));
    assert(!Is_long(Field(cah_ocaml_response_headers_list(v_res), 1)));
    assert(caml_string_length(
               Field(cah_ocaml_response_body_string(v_res), 1)) == 7u);
    assert(!Is_long(Field(cah_ocaml_response_body_bigstring(v_res), 1)));
    (void)cah_ocaml_box_close(v_res);

    /* Out-of-range read_chunk (<0 and >buf_len) + take_cb_error */
    us.step = 0;
    us.mode = 1;
    assert(Int_val(Field(cah_ocaml_raw_send(Val_int(0), v_raw, v_req), 0)) !=
           0);
    assert(!Is_long(cah_ocaml_request_take_cb_error(v_req)));
    assert(Is_long(cah_ocaml_request_take_cb_error(v_req)));
    us.mode = 2;
    assert(Int_val(Field(cah_ocaml_raw_send(Val_int(0), v_raw, v_req), 0)) !=
           0);
    (void)cah_ocaml_request_take_cb_error(v_req);
    (void)cah_ocaml_request_set_read_chunk(v_req, Val_int(0), Val_int(0));
  }

  /* Callback exception on `on_chunk` over `raw_send` */
  (void)cah_ocaml_request_set_method(v_req, Val_int(0));
  sprintf(url, "http://127.0.0.1:%d/chunked", port);
  (void)cah_ocaml_request_set_url(v_req, caml_copy_string(url));
  (void)cah_ocaml_request_set_on_chunk(
      v_req, cah_alloc_some(mock_ocaml_make_closure1(cb1_exn, NULL)));
  assert(Int_val(Field(cah_ocaml_raw_send(Val_int(0), v_raw, v_req), 0)) != 0);
  assert(!Is_long(cah_ocaml_request_take_cb_error(v_req)));
  (void)cah_ocaml_request_set_on_chunk(v_req, Val_int(0));

  /* Custom TLS hooks over `https://127.0.0.1:<port>/echo`! */
  {
    value tls5 = caml_alloc_small(5u, 0);
    Field(tls5, 0) = mock_ocaml_make_closure2(cb2_tls_open, NULL);
    Field(tls5, 1) = mock_ocaml_make_closure1(cb1_ok_int, (void *)0);
    Field(tls5, 2) = mock_ocaml_make_closure2(cb2_tls_read, NULL);
    Field(tls5, 3) = mock_ocaml_make_closure2(cb2_tls_write, NULL);
    Field(tls5, 4) = mock_ocaml_make_closure1(cb1_ok_int, (void *)0);
    cah_ocaml_test_set_fail_after(1);
    assert(Int_val(cah_ocaml_raw_set_tls_hooks(v_raw, cah_alloc_some(tls5))) ==
           C_ABSTRACT_HTTP_ERR_NOMEM);
    assert(Int_val(cah_ocaml_raw_set_tls_hooks(v_raw, cah_alloc_some(tls5))) ==
           0);
    sprintf(url, "https://127.0.0.1:%d/echo", port);
    (void)cah_ocaml_request_set_url(v_req, caml_copy_string(url));
    (void)cah_ocaml_request_set_method(v_req, Val_int(1));
    (void)cah_ocaml_request_set_body_string(v_req, caml_copy_string("tls-hi"));
    cah_ocaml_test_set_fail_after(1); /* Fail CahTlsSessionWrap alloc */
    assert(Int_val(Field(cah_ocaml_raw_send(Val_int(0), v_raw, v_req), 0)) !=
           0);
    v_res = must_ok_opt(cah_ocaml_raw_send(Val_int(0), v_raw, v_req));
    assert(Int_val(Field(cah_ocaml_response_status(v_res), 1)) == 200);
    (void)cah_ocaml_box_close(v_res);

    /* TLS open hook returning Error */
    Field(tls5, 0) = mock_ocaml_make_closure2(cb2_err_zero, NULL);
    assert(Int_val(cah_ocaml_raw_set_tls_hooks(v_raw, cah_alloc_some(tls5))) ==
           0);
    assert(Int_val(Field(cah_ocaml_raw_send(Val_int(0), v_raw, v_req), 0)) !=
           0);
    assert(Int_val(cah_ocaml_raw_set_tls_hooks(v_raw, Val_int(0))) == 0);
  }

  /* 3. `client_send_multi` & `raw_send_multi` (including OOM & empty array) */
  sprintf(url, "http://127.0.0.1:%d/echo", port);
  (void)cah_ocaml_request_set_url(v_req, caml_copy_string(url));
  (void)cah_ocaml_request_set_method(v_req, Val_int(0));
  (void)cah_ocaml_request_set_body_string(v_req, caml_alloc_string(0u));
  {
    value arr0 = caml_alloc(0u, 0);
    value arr1 = caml_alloc(1u, 0);
    value arr2 = caml_alloc(2u, 0);
    value v_bad_req = must_ok_opt(cah_ocaml_request_create(Val_int(0)));
    value v_closed_req = must_ok_opt(cah_ocaml_request_create(Val_int(0)));
    value v_cli_nobase = must_ok_opt(
        cah_ocaml_client_create(Val_int(0), Val_int(0), Val_int(0)));
    (void)cah_ocaml_box_close(v_closed_req);
    Field(arr1, 0) = v_req;
    Field(arr2, 0) = v_req;
    Field(arr2, 1) = v_closed_req;
    /* Closed cli & mixed [open, closed] req array */
    assert(Int_val(Field(cah_ocaml_client_send_multi(Val_int(0), v_cli, arr2,
                                                     Val_int(0), Val_false),
                         0)) != 0);
    assert(Int_val(Field(cah_ocaml_client_send_multi(Val_int(0), v_cli, arr0,
                                                     Val_int(0), Val_false),
                         0)) != 0);
    cah_ocaml_test_set_fail_after(1);
    assert(Int_val(Field(cah_ocaml_client_send_multi(Val_int(0), v_cli, arr1,
                                                     Val_int(0), Val_false),
                         0)) != 0);
    cah_ocaml_test_set_fail_after(2);
    assert(Int_val(Field(cah_ocaml_client_send_multi(Val_int(0), v_cli, arr1,
                                                     Val_int(0), Val_false),
                         0)) != 0);
    cah_ocaml_test_set_fail_after(3);
    assert(Int_val(Field(cah_ocaml_client_send_multi(Val_int(0), v_cli, arr1,
                                                     Val_int(0), Val_false),
                         0)) != 0);
    /* Success with None progress */
    r = must_ok_opt(cah_ocaml_client_send_multi(Val_int(0), v_cli, arr1,
                                                Val_int(0), Val_false));
    {
      value f0 = Field(Field(r, 0), 0);
      value r_opt = cah_ocaml_future_take_response(Val_int(0), f0);
      assert(Int_val(Field(r_opt, 0)) == 0 && !Is_long(Field(r_opt, 1)));
      (void)cah_ocaml_box_close(Field(Field(r_opt, 1), 0));
      (void)cah_ocaml_box_close(f0);
    }
    /* Success with Some progress */
    r = must_ok_opt(cah_ocaml_client_send_multi(
        Val_int(0), v_cli, arr1,
        cah_alloc_some(mock_ocaml_make_closure2(cb2_ok_zero, NULL)),
        Val_false));
    {
      value f0 = Field(Field(r, 0), 0);
      value r_opt = cah_ocaml_future_take_response(Val_int(0), f0);
      assert(Int_val(Field(r_opt, 0)) == 0 && !Is_long(Field(r_opt, 1)));
      (void)cah_ocaml_box_close(Field(Field(r_opt, 1), 0));
      (void)cah_ocaml_box_close(f0);
    }
    /* Progress callback returning Error (rc != 0 && !Is_long(v_err_opt)) */
    {
      value pair_err = cah_ocaml_client_send_multi(
          Val_int(0), v_cli, arr1,
          cah_alloc_some(mock_ocaml_make_closure2(cb2_err_zero, NULL)),
          Val_false);
      value f0;
      value r_opt;
      assert(Int_val(Field(pair_err, 0)) != 0 && !Is_long(Field(pair_err, 1)));
      r = Field(Field(pair_err, 1), 0);
      f0 = Field(Field(r, 0), 0);
      r_opt = cah_ocaml_future_take_response(Val_int(0), f0);
      if (!Is_long(Field(r_opt, 1))) {
        (void)cah_ocaml_box_close(Field(Field(r_opt, 1), 0));
      }
      (void)cah_ocaml_box_close(f0);
    }
    /* Fail-fast with [valid_req, bad_req] -> futs[0]->response != NULL,
     * futs[1]->response == NULL */
    Field(arr2, 1) = v_bad_req;
    assert(
        Int_val(Field(cah_ocaml_client_send_multi(Val_int(0), v_cli_nobase,
                                                  arr2, Val_int(0), Val_true),
                      0)) != 0);
    (void)cah_ocaml_box_close(v_cli_nobase);
    assert(
        Int_val(Field(cah_ocaml_client_send_multi(Val_int(0), v_cli_nobase,
                                                  arr1, Val_int(0), Val_false),
                      0)) != 0);

    /* raw_send_multi: closed raw, closed loop, mixed [open, closed], bad url */
    {
      value v_cl_raw = must_ok_opt(cah_ocaml_raw_transport_create(Val_int(0)));
      value v_cl_loop =
          must_ok_opt(cah_ocaml_event_loop_create(Val_int(0), Val_int(-1)));
      (void)cah_ocaml_box_close(v_cl_raw);
      (void)cah_ocaml_box_close(v_cl_loop);
      assert(Int_val(Field(
                 cah_ocaml_raw_send_multi(Val_int(0), v_cl_raw, v_loop, arr1),
                 0)) != 0);
      assert(Int_val(Field(
                 cah_ocaml_raw_send_multi(Val_int(0), v_raw, v_cl_loop, arr1),
                 0)) != 0);
    }
    Field(arr2, 1) = v_closed_req;
    assert(
        Int_val(Field(cah_ocaml_raw_send_multi(Val_int(0), v_raw, v_loop, arr2),
                      0)) != 0);
    Field(arr1, 0) = v_bad_req;
    assert(
        Int_val(Field(cah_ocaml_raw_send_multi(Val_int(0), v_raw, v_loop, arr1),
                      0)) != 0);
    (void)cah_ocaml_box_close(v_bad_req);
    Field(arr1, 0) = v_req;

    assert(
        Int_val(Field(cah_ocaml_raw_send_multi(Val_int(0), v_raw, v_loop, arr0),
                      0)) != 0);
    cah_ocaml_test_set_fail_after(1);
    assert(
        Int_val(Field(cah_ocaml_raw_send_multi(Val_int(0), v_raw, v_loop, arr1),
                      0)) != 0);
    cah_ocaml_test_set_fail_after(2);
    assert(
        Int_val(Field(cah_ocaml_raw_send_multi(Val_int(0), v_raw, v_loop, arr1),
                      0)) != 0);
    r = must_ok_opt(cah_ocaml_raw_send_multi(Val_int(0), v_raw, v_loop, arr1));
    (void)cah_ocaml_loop_run(v_loop);
    {
      value f0 = Field(r, 0);
      value r_opt = cah_ocaml_future_take_response(Val_int(0), f0);
      if (!Is_long(Field(r_opt, 1))) {
        (void)cah_ocaml_box_close(Field(Field(r_opt, 1), 0));
      }
      (void)cah_ocaml_box_close(f0);
    }
  }

  /* 4. Live WebSocket sync_read_loop, send, close, ws_set_tls_hooks & bc */
  {
    value v_ws_req = must_ok_opt(cah_ocaml_request_create(Val_int(0)));
    value v_hdr_arr = caml_alloc(1u, 0);
    value v_flag = must_ok_opt(cah_ocaml_cancel_flag_create(Val_int(0)));
    value tls5 = caml_alloc_small(5u, 0);
    value argv6[6];
    Field(v_hdr_arr, 0) = caml_copy_string("X-WS-Test: 1");
    sprintf(url, "ws://127.0.0.1:%d/ws", port);
    (void)cah_ocaml_request_set_url(v_ws_req, caml_copy_string(url));
    /* Empty custom headers & None subprotocol */
    assert(Int_val(cah_ocaml_ws_init(v_ws_req, caml_alloc(0u, 0), Val_int(0),
                                     Val_true)) == 0);
    (void)cah_ocaml_ws_free(v_ws_req);
    cah_ocaml_test_set_fail_after(1);
    assert(Int_val(cah_ocaml_ws_init(v_ws_req, v_hdr_arr, Val_int(0),
                                     Val_true)) == C_ABSTRACT_HTTP_ERR_NOMEM);
    assert(Int_val(cah_ocaml_ws_init(v_ws_req, v_hdr_arr,
                                     cah_alloc_some(caml_copy_string("chat")),
                                     Val_true)) == 0);
    /* OOM on ws_async_setup before aux exists */
    cah_ocaml_test_set_fail_after(1);
    argv6[0] = v_cli;
    argv6[1] = v_ws_req;
    argv6[2] = mock_ocaml_make_closure3(cb3_ws_msg, (void *)(intptr_t)v_flag);
    argv6[3] = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    argv6[4] = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    argv6[5] = Val_true;
    assert(Int_val(cah_ocaml_ws_async_setup_bc(argv6, 6)) ==
           C_ABSTRACT_HTTP_ERR_NOMEM);
    Field(tls5, 0) = mock_ocaml_make_closure2(cb2_tls_open, NULL);
    Field(tls5, 1) = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    Field(tls5, 2) = mock_ocaml_make_closure2(cb2_tls_read, NULL);
    Field(tls5, 3) = mock_ocaml_make_closure2(cb2_tls_write, NULL);
    Field(tls5, 4) = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    assert(Int_val(cah_ocaml_ws_set_tls_hooks(v_ws_req,
                                              cah_alloc_some(tls5))) == 0);
    assert(Int_val(cah_ocaml_ws_set_tls_hooks(v_ws_req, Val_int(0))) == 0);

    /* Async connect + send + close on event loop! */
    (void)cah_ocaml_client_set_loop(v_cli, cah_alloc_some(v_loop));
    argv6[5] = Val_true;
    assert(Int_val(cah_ocaml_ws_async_setup_bc(argv6, 6)) == 0);
    cah_ocaml_test_set_fail_after(1);
    assert(Int_val(cah_ocaml_ws_send(v_ws_req, Val_int(1),
                                     caml_copy_string("hi"), Val_false)) ==
           C_ABSTRACT_HTTP_ERR_NOMEM);
    assert(Int_val(cah_ocaml_ws_send(v_ws_req, Val_int(1),
                                     caml_copy_string("server-ping"),
                                     Val_false)) == 0);
    (void)cah_ocaml_ws_send(v_ws_req, Val_int(1), caml_alloc_string(0u),
                            Val_false);
    (void)cah_ocaml_ws_send(v_ws_req, Val_int(2), caml_copy_string("bin"),
                            Val_true);
    test_sleep_us(25000L);
    (void)cah_ocaml_loop_tick(v_loop);
    (void)cah_ocaml_ws_send(v_ws_req, Val_int(8), caml_copy_string("\x03\xe8"),
                            Val_false);
    test_sleep_us(25000L);
    (void)cah_ocaml_loop_tick(v_loop);
    (void)cah_ocaml_ws_close(v_ws_req, Val_int(1000));
    test_sleep_us(25000L);
    (void)cah_ocaml_loop_tick(v_loop);
    /* Exercise sync_read_loop_bc with None, open v_flag, and closed v_flag */
    argv6[5] = Val_int(0);
    {
      value v_cl_cli = must_ok_opt(
          cah_ocaml_client_create(Val_int(0), Val_int(0), Val_int(0)));
      (void)cah_ocaml_box_close(v_cl_cli);
      argv6[0] = v_cl_cli;
      assert(Int_val(Field(cah_ocaml_ws_sync_read_loop_bc(argv6, 6), 0)) != 0);
      assert(Int_val(cah_ocaml_ws_async_setup_bc(argv6, 6)) != 0);
      argv6[0] = v_cli;
    }
    (void)cah_ocaml_cancel_flag_set(v_flag, Val_int(1));
    argv6[5] = cah_alloc_some(v_flag);
    (void)cah_ocaml_ws_sync_read_loop_bc(argv6, 6);
    assert(Int_val(cah_ocaml_ws_free(v_ws_req)) == 0);
    (void)cah_ocaml_client_set_loop(v_cli, Val_int(0));
    /* Exercise ws_async_register (`v_is_connect == false`) & sync None flag */
    {
      value v_cli_nb = must_ok_opt(
          cah_ocaml_client_create(Val_int(0), Val_int(0), Val_int(0)));
      (void)cah_ocaml_request_set_url(v_ws_req, caml_copy_string(""));
      argv6[0] = v_cli_nb;
      argv6[5] = Val_int(0);
      (void)cah_ocaml_ws_sync_read_loop_bc(argv6, 6);
      argv6[5] = Val_false;
      (void)cah_ocaml_ws_async_setup_bc(argv6, 6);
      (void)cah_ocaml_ws_free(v_ws_req);
      (void)cah_ocaml_box_close(v_cli_nb);
      argv6[0] = v_cli;
    }
    (void)cah_ocaml_box_close(v_flag);
    argv6[5] = cah_alloc_some(v_flag);
    assert(Int_val(Field(cah_ocaml_ws_sync_read_loop_bc(argv6, 6), 0)) != 0);
    (void)cah_ocaml_box_close(v_ws_req);
    /* Closed ws_req checks */
    assert(Int_val(cah_ocaml_ws_init(v_ws_req, v_hdr_arr, Val_int(0),
                                     Val_true)) != 0);
    assert(Int_val(cah_ocaml_ws_set_tls_hooks(v_ws_req, Val_int(0))) != 0);
    assert(Int_val(cah_ocaml_ws_send(v_ws_req, Val_int(1),
                                     caml_copy_string("x"), Val_false)) != 0);
    assert(Int_val(cah_ocaml_ws_close(v_ws_req, Val_int(1000))) != 0);
    assert(Int_val(cah_ocaml_ws_free(v_ws_req)) != 0);
    assert(Int_val(Field(cah_ocaml_ws_sync_read_loop_bc(argv6, 6), 0)) != 0);
    argv6[5] = Val_false;
    assert(Int_val(cah_ocaml_ws_async_setup_bc(argv6, 6)) != 0);
  }

  /* 5. Live SSE sync_read_loop, async_register & bc */
  {
    value v_sse_req = must_ok_opt(cah_ocaml_request_create(Val_int(0)));
    value v_flag = must_ok_opt(cah_ocaml_cancel_flag_create(Val_int(0)));
    int evt_cnt = 0;
    value argv6[6];
    sprintf(url, "http://127.0.0.1:%d/sse", port);
    (void)cah_ocaml_request_set_url(v_sse_req, caml_copy_string(url));
    assert(Int_val(cah_ocaml_sse_init(v_sse_req, Val_int(0), Val_int(50))) ==
           0);
    argv6[0] = v_cli;
    argv6[1] = v_sse_req;
    argv6[2] = mock_ocaml_make_closure3(cb3_sse_evt, &evt_cnt);
    argv6[3] = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    argv6[4] = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    argv6[5] = Val_int(0);
    /* OOM on sse_async_register before aux exists */
    cah_ocaml_test_set_fail_after(1);
    assert(Int_val(cah_ocaml_sse_async_register(v_cli, v_sse_req, argv6[2],
                                                argv6[3], argv6[4])) ==
           C_ABSTRACT_HTTP_ERR_NOMEM);
    (void)cah_ocaml_sse_sync_read_loop_bc(argv6, 6);
    assert(evt_cnt >= 2);
    /* Re-init with Some last_event_id */
    (void)cah_ocaml_sse_free(v_sse_req);
    assert(Int_val(cah_ocaml_sse_init(v_sse_req,
                                      cah_alloc_some(caml_copy_string("e0")),
                                      Val_int(50))) == 0);
    /* With Some open_flag and Some closed_flag + closed cli + error stream */
    (void)cah_ocaml_cancel_flag_set(v_flag, Val_int(1));
    argv6[5] = cah_alloc_some(v_flag);
    (void)cah_ocaml_sse_sync_read_loop_bc(argv6, 6);
    (void)cah_ocaml_box_close(v_flag);
    assert(Int_val(Field(cah_ocaml_sse_sync_read_loop_bc(argv6, 6), 0)) != 0);
    argv6[3] = mock_ocaml_make_closure1(cb1_err_nonzero, NULL);
    argv6[5] = Val_int(0);
    (void)cah_ocaml_request_set_url(v_sse_req, caml_copy_string(""));
    (void)cah_ocaml_sse_sync_read_loop_bc(argv6, 6);
    sprintf(url, "http://127.0.0.1:%d/sse", port);
    (void)cah_ocaml_request_set_url(v_sse_req, caml_copy_string(url));
    argv6[3] = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    {
      value v_cl_cli = must_ok_opt(
          cah_ocaml_client_create(Val_int(0), Val_int(0), Val_int(0)));
      (void)cah_ocaml_box_close(v_cl_cli);
      argv6[0] = v_cl_cli;
      assert(Int_val(Field(cah_ocaml_sse_sync_read_loop_bc(argv6, 6), 0)) != 0);
      assert(Int_val(cah_ocaml_sse_async_register(v_cl_cli, v_sse_req, argv6[2],
                                                  argv6[3], argv6[4])) != 0);
      argv6[0] = v_cli;
    }
    /* Async register check */
    (void)cah_ocaml_client_set_loop(v_cli, cah_alloc_some(v_loop));
    (void)cah_ocaml_sse_async_register(v_cli, v_sse_req, argv6[2], argv6[3],
                                       argv6[4]);
    (void)cah_ocaml_loop_run(v_loop);
    assert(Int_val(cah_ocaml_sse_free(v_sse_req)) == 0);
    (void)cah_ocaml_client_set_loop(v_cli, Val_int(0));
    (void)cah_ocaml_box_close(v_sse_req);
    assert(Int_val(cah_ocaml_sse_init(v_sse_req, Val_int(0), Val_int(50))) !=
           0);
    assert(Int_val(cah_ocaml_sse_free(v_sse_req)) != 0);
    assert(Int_val(Field(cah_ocaml_sse_sync_read_loop_bc(argv6, 6), 0)) != 0);
    assert(Int_val(cah_ocaml_sse_async_register(v_cli, v_sse_req, argv6[2],
                                                argv6[3], argv6[4])) != 0);
  }

  /* 6. Live OAuth2 localhost_intercept */
  {
    int probe_fd = (int)socket(AF_INET, SOCK_STREAM, 0);
    struct sockaddr_in baddr;
    socklen_t blen = (socklen_t)sizeof(baddr);
    int oa_port = 0;
    pthread_t bth;
    memset(&baddr, 0, sizeof(baddr));
    baddr.sin_family = AF_INET;
    baddr.sin_addr.s_addr = inet_addr("127.0.0.1");
    baddr.sin_port = htons(0);
    (void)bind((cah_test_sock_t)probe_fd, (struct sockaddr *)&baddr, blen);
    (void)getsockname((cah_test_sock_t)probe_fd, (struct sockaddr *)&baddr,
                      &blen);
    oa_port = (int)ntohs(baddr.sin_port);
    (void)CAH_TEST_CLOSE_FD(probe_fd);
    {
      int neg_port = -oa_port;
      assert(pthread_create(&bth, NULL, oauth2_browser_thread, &neg_port) == 0);
      assert(Int_val(Field(cah_ocaml_oauth2_intercept(
                               Val_int(oa_port),
                               caml_copy_string("HTTP/1.1 200 OK\r\n\r\n")),
                           0)) != 0);
      (void)pthread_join(bth, NULL);
    }

    cah_ocaml_test_set_fail_after(1);
    assert(Int_val(Field(cah_ocaml_oauth2_intercept(
                             Val_int(oa_port),
                             caml_copy_string("HTTP/1.1 200 OK\r\n\r\nDone")),
                         0)) == C_ABSTRACT_HTTP_ERR_NOMEM);
    assert(pthread_create(&bth, NULL, oauth2_browser_thread, &oa_port) == 0);
    r = cah_ocaml_oauth2_intercept(
        Val_int(oa_port),
        caml_copy_string("HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nOK"));
    (void)pthread_join(bth, NULL);
    assert(Int_val(Field(r, 0)) == 0 && !Is_long(Field(r, 1)));
  }

  /* Close remaining handles and exercise closed client/raw branches */
  (void)cah_ocaml_box_close(v_req);
  (void)cah_ocaml_box_close(v_loop);
  (void)cah_ocaml_box_close(v_raw);
  (void)cah_ocaml_box_close(v_cli);

  assert(Int_val(Field(cah_ocaml_client_base_url(v_cli), 0)) != 0);
  assert(Int_val(cah_ocaml_client_set_base_url(v_cli, Val_int(0))) != 0);
  assert(Int_val(cah_ocaml_client_set_loop(v_cli, Val_int(0))) != 0);
  assert(Int_val(cah_ocaml_client_set_thread_pool(v_cli, Val_int(0))) != 0);
  assert(Int_val(cah_ocaml_client_set_message_bus(v_cli, Val_int(0))) != 0);
  assert(Int_val(cah_ocaml_client_set_apple_nsurlsession(v_cli, Val_true)) !=
         0);
  assert(Int_val(Field(cah_ocaml_client_send(Val_int(0), v_cli, v_req), 0)) !=
         0);
  assert(Int_val(Field(cah_ocaml_raw_send(Val_int(0), v_raw, v_req), 0)) != 0);
  assert(Int_val(cah_ocaml_raw_set_tls_hooks(v_raw, Val_int(0))) != 0);
  assert(Int_val(cah_ocaml_request_set_on_chunk(v_req, Val_int(0))) != 0);
  assert(Int_val(cah_ocaml_request_set_read_chunk(v_req, Val_int(0),
                                                  Val_int(0))) != 0);
  assert(Int_val(cah_ocaml_request_set_on_progress(v_req, Val_int(0))) != 0);

  assert(Int_val(cah_ocaml_raw_global_cleanup(Val_unit)) == 0);
  assert(Int_val(cah_ocaml_global_cleanup(Val_unit)) == 0);
  cah_loopback_server_stop(srv);
  cah_loopback_server_stop(NULL);
}

/** @brief Bundle passed to `unregistered_fault_worker` to test
 * `!cah_cb_enter_ocaml`. */
struct UnregFaultCtx {
  struct HttpRequest *req;
  struct ModalityEventLoop *ext_loop;
  struct AbstractHttpMessageBus *ext_bus;
  struct AbstractHttpActor *ext_actor;
  struct AbstractHttpIpcPipe *ext_pipe;
  struct HttpRawTlsHooks tls_hooks;
  void *tls_sess;
  struct CmpProgressBinding *cmp_upd;
  struct CmpProgressBinding *cmp_fw;
  struct HttpClient *ws_cli;
  struct HttpRequest *ws_req;
  struct HttpRequest *sse_req;
};

/** @brief Mock TLS read hook returning configurable string from `env`. */
static value cb2_tls_read_fixed(void *env, value v_sess, value v_cap) {
  const char *s = (const char *)env;
  value tup = caml_alloc_small(2u, 0);
  (void)v_sess;
  (void)v_cap;
  Field(tup, 0) = caml_copy_string(s);
  Field(tup, 1) = Val_int(0);
  return mock_ocaml_result_ok(tup);
}

/** @brief No-op timer callback satisfying non-NULL parameter validation. */
static c_abstract_http_error_t dummy_timer_cb(struct ModalityEventLoop *loop,
                                              int tid, void *ud) {
  (void)loop;
  (void)tid;
  (void)ud;
  return C_ABSTRACT_HTTP_SUCCESS;
}

/** @brief No-op actor callback satisfying non-NULL parameter validation. */
static c_abstract_http_error_t dummy_actor_cb(struct AbstractHttpActor *actor,
                                              struct AbstractHttpMessage *msg) {
  (void)actor;
  (void)msg;
  return C_ABSTRACT_HTTP_SUCCESS;
}

/**
 * @brief Worker thread that stays `CAH_LOCK_UNREGISTERED` (`thread_reg_fail =
 * 1`) and exercises `!cah_cb_enter_ocaml(&prev)` across all C-to-OCaml
 * trampolines.
 * @param arg Pointer to `struct UnregFaultCtx`.
 * @return Always `NULL`.
 */
static void *unregistered_fault_worker(void *arg) {
  struct UnregFaultCtx *ctx = (struct UnregFaultCtx *)arg;
  size_t out_n = 0u;
  int out_i = 0;
  char buf[8];
  void *sess = NULL;
  struct AbstractHttpActor *act_out = NULL;
  struct AbstractHttpProcess *proc_out = NULL;
  struct AbstractHttpIpcPipe p2c;
  struct AbstractHttpIpcPipe c2p;
  struct AbstractHttpMessage msg;
  const char *name_out = NULL;
  c_abstract_http_error_t rc;

  /* 1-3: Request streaming trampolines */
  assert(ctx->req->on_chunk(ctx->req->on_chunk_user_data, "x", 1u) ==
         C_ABSTRACT_HTTP_ERR_SYSCALL);
  assert(ctx->req->read_chunk(ctx->req->read_chunk_user_data, buf, 4u,
                              &out_n) == C_ABSTRACT_HTTP_ERR_SYSCALL);
  assert(ctx->req->on_progress(1u, 2u, ctx->req->on_progress_user_data) ==
         C_ABSTRACT_HTTP_ERR_SYSCALL);

  /* Shared helpers (`invoke_unit`, `invoke_int1`, `invoke_int2`, `invoke_int3`)
   * plus `ext_loop_add_timer`, `ext_actor_spawn`, `ext_actor_get_name`,
   * `ext_proc_*` */
  rc = http_loop_wakeup(ctx->ext_loop);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);
  rc = http_loop_remove_fd(ctx->ext_loop, 1);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);
  rc = http_loop_mod_fd(ctx->ext_loop, 1, 1);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);
  rc = http_loop_add_timer(ctx->ext_loop, 5L, dummy_timer_cb, NULL, &out_i);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);

  msg.type = 1;
  msg.payload = NULL;
  msg.sender = NULL;
  msg.receiver = ctx->ext_actor;
  rc = abstract_http_actor_send(ctx->ext_bus, &msg);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);
  rc = abstract_http_actor_spawn(ctx->ext_bus, "u", dummy_actor_cb, NULL,
                                 &act_out);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);
  rc = abstract_http_actor_get_name(ctx->ext_actor, &name_out);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);

  rc = abstract_http_process_spawn(&proc_out, &p2c, &c2p);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);
  rc = abstract_http_ipc_write(ctx->ext_pipe->write_handle, "a", 1u);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);
  rc = abstract_http_ipc_read(ctx->ext_pipe->read_handle, buf, 1u);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);

  /* TLS open, read, write */
  rc = ctx->tls_hooks.open(ctx->tls_hooks.provider_data, 1, "h", NULL, &sess);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);
  rc = ctx->tls_hooks.read(ctx->tls_sess, buf, 4u, &out_n, &out_i);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);
  rc = ctx->tls_hooks.write(ctx->tls_sess, "x", 1u, &out_n, &out_i);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);

  /* CMP update_progress & framework_cb */
  rc = cmp_http_progress_adapter(50u, 100u, ctx->cmp_upd);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);
  rc = cmp_http_progress_adapter(50u, 100u, ctx->cmp_fw);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);

  /* WS & SSE event trampolines on fresh unregistered thread */
  rc = ctx->sse_req->on_chunk(ctx->sse_req->on_chunk_user_data, "data: hi\n\n",
                              10u);
  assert(rc == C_ABSTRACT_HTTP_ERR_SYSCALL);
  {
    int attempt;
    int hit_ws_syscall = 0;
    for (attempt = 0; attempt < 50; attempt++) {
      rc = http_loop_tick(ctx->ws_cli->loop);
      if (rc == C_ABSTRACT_HTTP_ERR_SYSCALL) {
        hit_ws_syscall = 1;
        break;
      }
      test_sleep_us(5000L);
    }
    assert(hit_ws_syscall == 1);
  }
  return NULL;
}

/** @brief Mock 3-arg callback for actor_spawn error branch. */
static value cb3_err_nonzero(void *env, value a1, value a2, value a3) {
  (void)env;
  (void)a1;
  (void)a2;
  (void)a3;
  return mock_ocaml_result_err(22, "err3");
}

/**
 * @brief Exercises direct `HttpRawTlsHooks` edge branches (`n > cap`, `n == 0`,
 * `len == 0`, error returns) and foreign-thread `!cah_cb_enter_ocaml` paths.
 */
static void test_unregistered_thread_and_tls_hooks(void) {
  struct CahLoopbackServer *srv = NULL;
  int port;
  char url[128];
  struct CahOcamlCallbackSlot tls_slots[5];
  struct HttpRawTlsHooks thooks;
  value tls5 = caml_alloc_small(5u, 0);
  void *sess = NULL;
  char buf[4];
  size_t out_n = 0u;
  int out_w = 0;
  size_t i;
  c_abstract_http_error_t rc;

  /* 1. Direct TLS hook vtable branches */
  Field(tls5, 0) = mock_ocaml_make_closure2(cb2_tls_open, NULL);
  Field(tls5, 1) = mock_ocaml_make_closure1(cb1_ok_int, (void *)0);
  Field(tls5, 2) =
      mock_ocaml_make_closure2(cb2_tls_read_fixed, (void *)"01234567");
  Field(tls5, 3) = mock_ocaml_make_closure2(cb2_tls_write, NULL);
  Field(tls5, 4) = mock_ocaml_make_closure1(cb1_ok_int, (void *)0);
  memset(tls_slots, 0, sizeof(tls_slots));
  cah_fill_tls_hooks(tls_slots, tls5, &thooks);
  rc = thooks.open(thooks.provider_data, -1, "localhost", NULL, &sess);
  assert(rc == 0 && sess != NULL);
  /* read: n > cap (8 > 4) */
  rc = thooks.read(sess, buf, 4u, &out_n, &out_w);
  assert(rc == 0 && out_n == 4u);
  /* read: n == 0 */
  cah_cb_slot_init(&tls_slots[2],
                   mock_ocaml_make_closure2(cb2_tls_read_fixed, (void *)""),
                   "tls_read");
  rc = thooks.read(sess, buf, 4u, &out_n, &out_w);
  assert(rc == 0 && out_n == 0u);
  /* read: Error */
  cah_cb_slot_init(&tls_slots[2], mock_ocaml_make_closure2(cb2_err_zero, NULL),
                   "tls_read");
  rc = thooks.read(sess, buf, 4u, &out_n, &out_w);
  assert(rc != 0);
  /* write: len == 0 */
  rc = thooks.write(sess, "", 0u, &out_n, &out_w);
  assert(rc == 0 && out_n == 0u);
  /* write: Error */
  cah_cb_slot_init(&tls_slots[3], mock_ocaml_make_closure2(cb2_err_zero, NULL),
                   "tls_write");
  rc = thooks.write(sess, "a", 1u, &out_n, &out_w);
  assert(rc != 0);

  /* Also actor_spawn hook returning Error */
  {
    value ah7 = caml_alloc_small(7u, 0);
    value v_bus;
    Field(ah7, 0) = mock_ocaml_make_closure1(cb1_ok_int, (void *)1);
    Field(ah7, 1) = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    Field(ah7, 2) = mock_ocaml_make_closure1(cb1_ok_int, (void *)0);
    Field(ah7, 3) = mock_ocaml_make_closure3(cb3_err_nonzero, NULL);
    Field(ah7, 4) = mock_ocaml_make_closure3(cb3_ok_zero, NULL);
    Field(ah7, 5) = mock_ocaml_make_closure1(cb1_ok_int, (void *)0);
    Field(ah7, 6) = mock_ocaml_make_closure1(cb1_actor_name, NULL);
    assert(Int_val(cah_ocaml_actor_set_hooks(cah_alloc_some(ah7))) == 0);
    v_bus = must_ok_opt(cah_ocaml_message_bus_create(Val_int(0)));
    assert(
        Int_val(Field(cah_ocaml_actor_spawn(
                          Val_int(0), v_bus, caml_copy_string("x"), Val_int(0),
                          mock_ocaml_make_closure2(cb2_ok_zero, NULL)),
                      0)) == 22);
    (void)cah_ocaml_box_close(v_bus);
    assert(Int_val(cah_ocaml_actor_set_hooks(Val_int(0))) == 0);
  }

  /* 2. Unregistered worker thread exercising `!cah_cb_enter_ocaml(&prev)` */
  assert(cah_loopback_server_start(&srv) == 0);
  port = cah_loopback_server_port(srv);
  assert(Int_val(cah_ocaml_global_init(Val_unit)) == 0);
  {
    struct UnregFaultCtx uctx;
    pthread_t uth;
    value h6 = caml_alloc_small(6u, 0);
    value ah7 = caml_alloc_small(7u, 0);
    value ph4 = caml_alloc_small(4u, 0);
    value v_req = must_ok_opt(cah_ocaml_request_create(Val_int(0)));
    value v_ext_loop;
    value v_bus;
    value v_actor;
    value v_ptup;
    value v_cmp_u;
    value v_cmp_f;
    value v_cli = must_ok_opt(
        cah_ocaml_client_create(Val_int(0), Val_int(0), Val_int(0)));
    value v_loop =
        must_ok_opt(cah_ocaml_event_loop_create(Val_int(0), Val_int(-1)));
    value v_ws_req = must_ok_opt(cah_ocaml_request_create(Val_int(0)));
    value v_sse_req = must_ok_opt(cah_ocaml_request_create(Val_int(0)));
    value argv6[6];

    (void)cah_ocaml_request_set_on_chunk(
        v_req, cah_alloc_some(mock_ocaml_make_closure1(cb1_ok_int, NULL)));
    (void)cah_ocaml_request_set_read_chunk(
        v_req, Val_int(4),
        cah_alloc_some(mock_ocaml_make_closure2(cb2_ok_zero, NULL)));
    (void)cah_ocaml_request_set_on_progress(
        v_req, cah_alloc_some(mock_ocaml_make_closure2(cb2_ok_zero, NULL)));

    Field(h6, 0) = mock_ocaml_make_closure2(cb2_ok_zero, NULL);
    Field(h6, 1) = mock_ocaml_make_closure2(cb2_ok_zero, NULL);
    Field(h6, 2) = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    Field(h6, 3) = mock_ocaml_make_closure1(cb1_ok_int, (void *)1);
    Field(h6, 4) = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    Field(h6, 5) = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    v_ext_loop = must_ok_opt(cah_ocaml_loop_create_external(Val_int(0), h6));

    Field(ah7, 0) = mock_ocaml_make_closure1(cb1_ok_int, (void *)1);
    Field(ah7, 1) = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    Field(ah7, 2) = mock_ocaml_make_closure1(cb1_ok_int, (void *)0);
    Field(ah7, 3) = mock_ocaml_make_closure3(cb3_ok_zero, NULL);
    Field(ah7, 4) = mock_ocaml_make_closure3(cb3_ok_zero, NULL);
    Field(ah7, 5) = mock_ocaml_make_closure1(cb1_ok_int, (void *)0);
    Field(ah7, 6) = mock_ocaml_make_closure1(cb1_actor_name, NULL);
    (void)cah_ocaml_actor_set_hooks(cah_alloc_some(ah7));
    v_bus = must_ok_opt(cah_ocaml_message_bus_create(Val_int(0)));
    v_actor = must_ok_opt(cah_ocaml_actor_spawn(
        Val_int(0), v_bus, caml_copy_string("a"), Val_int(0),
        mock_ocaml_make_closure2(cb2_ok_zero, NULL)));

    Field(ph4, 0) = mock_ocaml_make_closure1(cb1_proc_spawn, NULL);
    Field(ph4, 1) = mock_ocaml_make_closure1(cb1_ok_int, (void *)0);
    Field(ph4, 2) = mock_ocaml_make_closure2(cb2_ok_zero, NULL);
    Field(ph4, 3) = mock_ocaml_make_closure2(cb2_proc_read, NULL);
    (void)cah_ocaml_process_set_hooks(cah_alloc_some(ph4));
    v_ptup = must_ok_opt(cah_ocaml_process_spawn(Val_int(0)));

    v_cmp_u = must_ok_opt(cah_ocaml_cmp_binding_create(
        Val_int(0), Val_int(1), Val_int(2),
        cah_alloc_some(mock_ocaml_make_closure2(cb2_ok_zero, NULL)),
        Val_int(0)));
    v_cmp_f = must_ok_opt(cah_ocaml_cmp_binding_create(
        Val_int(0), Val_int(1), Val_int(2), Val_int(0),
        cah_alloc_some(mock_ocaml_make_closure3(cb3_ok_zero, NULL))));

    /* Connect WS on main thread, send echo frame so worker loop_tick hits
     * ws_msg */
    sprintf(url, "ws://127.0.0.1:%d/ws", port);
    (void)cah_ocaml_request_set_url(v_ws_req, caml_copy_string(url));
    (void)cah_ocaml_ws_init(v_ws_req, caml_alloc(0u, 0), Val_int(0), Val_true);
    (void)cah_ocaml_client_set_loop(v_cli, cah_alloc_some(v_loop));
    argv6[0] = v_cli;
    argv6[1] = v_ws_req;
    argv6[2] = mock_ocaml_make_closure3(cb3_ok_zero, NULL);
    argv6[3] = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    argv6[4] = mock_ocaml_make_closure1(cb1_ok_int, NULL);
    argv6[5] = Val_true;
    assert(Int_val(cah_ocaml_ws_async_setup_bc(argv6, 6)) == 0);
    assert(Int_val(cah_ocaml_ws_send(v_ws_req, Val_int(1),
                                     caml_copy_string("hi"), Val_false)) == 0);
    test_sleep_us(25000L);

    sprintf(url, "http://127.0.0.1:%d/sse", port);
    (void)cah_ocaml_request_set_url(v_sse_req, caml_copy_string(url));
    (void)cah_ocaml_sse_init(v_sse_req, Val_int(0), Val_int(50));

    uctx.req = (struct HttpRequest *)Nativeint_val(cah_ocaml_box_ptr(v_req));
    uctx.ext_loop = (struct ModalityEventLoop *)Nativeint_val(
        cah_ocaml_box_ptr(v_ext_loop));
    uctx.ext_bus = (struct AbstractHttpMessageBus *)Nativeint_val(
        cah_ocaml_box_ptr(v_bus));
    uctx.ext_actor =
        (struct AbstractHttpActor *)Nativeint_val(cah_ocaml_box_ptr(v_actor));
    uctx.ext_pipe = (struct AbstractHttpIpcPipe *)Nativeint_val(
        cah_ocaml_box_ptr(Field(v_ptup, 1)));
    uctx.tls_hooks = thooks;
    uctx.tls_sess = sess;
    uctx.cmp_upd =
        (struct CmpProgressBinding *)Nativeint_val(cah_ocaml_box_ptr(v_cmp_u));
    uctx.cmp_fw =
        (struct CmpProgressBinding *)Nativeint_val(cah_ocaml_box_ptr(v_cmp_f));
    uctx.ws_cli = (struct HttpClient *)Nativeint_val(cah_ocaml_box_ptr(v_cli));
    uctx.ws_req =
        (struct HttpRequest *)Nativeint_val(cah_ocaml_box_ptr(v_ws_req));
    uctx.sse_req =
        (struct HttpRequest *)Nativeint_val(cah_ocaml_box_ptr(v_sse_req));

    {
      value v_sse_cli = must_ok_opt(
          cah_ocaml_client_create(Val_int(0), Val_int(0), Val_int(0)));
      value v_sse_loop =
          must_ok_opt(cah_ocaml_event_loop_create(Val_int(0), Val_int(-1)));
      (void)cah_ocaml_client_set_loop(v_sse_cli, cah_alloc_some(v_sse_loop));
      (void)cah_ocaml_sse_async_register(
          v_sse_cli, v_sse_req, mock_ocaml_make_closure3(cb3_ok_zero, NULL),
          mock_ocaml_make_closure1(cb1_ok_int, NULL),
          mock_ocaml_make_closure1(cb1_ok_int, NULL));
      cah_ocaml_test_set_thread_reg_fail(1);
      assert(pthread_create(&uth, NULL, unregistered_fault_worker, &uctx) == 0);
      (void)pthread_join(uth, NULL);
      cah_ocaml_test_set_thread_reg_fail(0);
      (void)cah_ocaml_sse_free(v_sse_req);
      (void)cah_ocaml_client_set_loop(v_sse_cli, Val_int(0));
      (void)cah_ocaml_box_close(v_sse_loop);
      (void)cah_ocaml_box_close(v_sse_cli);
    }

    (void)cah_ocaml_sse_free(v_sse_req);
    (void)cah_ocaml_ws_free(v_ws_req);
    (void)cah_ocaml_client_set_loop(v_cli, Val_int(0));
    (void)cah_ocaml_box_close(v_sse_req);
    (void)cah_ocaml_box_close(v_ws_req);
    (void)cah_ocaml_box_close(v_loop);
    (void)cah_ocaml_box_close(v_cli);
    (void)cah_ocaml_box_close(v_cmp_f);
    (void)cah_ocaml_box_close(v_cmp_u);
    (void)cah_ocaml_box_close(Field(v_ptup, 0));
    (void)cah_ocaml_box_close(Field(v_ptup, 1));
    (void)cah_ocaml_box_close(Field(v_ptup, 2));
    (void)cah_ocaml_process_set_hooks(Val_int(0));
    (void)cah_ocaml_box_close(v_actor);
    (void)cah_ocaml_box_close(v_bus);
    (void)cah_ocaml_actor_set_hooks(Val_int(0));
    (void)cah_ocaml_box_close(v_ext_loop);
    (void)cah_ocaml_box_close(v_req);
  }
  rc = thooks.close(sess);
  assert(rc == 0);
  for (i = 0u; i < 5u; i++) {
    cah_cb_slot_clear(&tls_slots[i]);
  }
  (void)cah_ocaml_global_cleanup(Val_unit);
  cah_loopback_server_stop(srv);
}

/**
 * @brief Main test runner verifying zero live leaks and zero active roots.
 * @return `0` on 100% pass.
 */
int main(void) {
  cah_ocaml_test_reset_stats();
  test_alloc_and_box_helpers();
  test_data_structures_and_config();
  test_modalities_and_hooks();
  test_live_loopback_transfers();
  test_unregistered_thread_and_tls_hooks();
  assert(mock_ocaml_active_roots() == 0);
  assert(cah_ocaml_test_live_allocs() == 0);
  mock_ocaml_reset_arena();
  printf("[PASS] test_cah_ocaml_bridge: bridge, callbacks, loopback & OOM "
         "verified.\n");
  return 0;
}
