/**
 * @file mock_loopback_server.h
 * @brief Deterministic multi-threaded ISO C89 loopback (`127.0.0.1:0`)
 * HTTP/1.1, Chunked, Redirect, Retry, Cookie, Multipart, OAuth 2.0, RFC 6455
 * WebSocket, and WHATWG Server-Sent Events test server.
 */
#ifndef CAH_MOCK_LOOPBACK_SERVER_H
/** @brief Header guard for `mock_loopback_server.h`. */
#define CAH_MOCK_LOOPBACK_SERVER_H

#ifdef __cplusplus
extern "C" {
#endif

/** @brief Opaque handle to a running loopback server instance. */
struct CahLoopbackServer;

/**
 * @brief Starts a background loopback server bound to `127.0.0.1:0`.
 * @param out_srv Output pointer receiving the started server handle.
 * @return `0` on success, or `-1` on socket/thread initialization failure.
 */
int cah_loopback_server_start(struct CahLoopbackServer **out_srv);

/**
 * @brief Queries the OS-assigned TCP port (`1..65535`) of `srv`.
 * @param srv Running loopback server handle.
 * @return Bound TCP port, or `0` if `srv` is `NULL`.
 */
int cah_loopback_server_port(const struct CahLoopbackServer *srv);

/**
 * @brief Resets the `/flaky/<n>` attempt counter on `srv` to `0`.
 * @param srv Running loopback server handle.
 */
void cah_loopback_server_reset_flaky(struct CahLoopbackServer *srv);

/**
 * @brief Signals `srv` to stop, closes its listening socket, joins background
 * threads, and frees `srv`.
 * @param srv Loopback server handle to stop (`NULL`-safe).
 */
void cah_loopback_server_stop(struct CahLoopbackServer *srv);

#ifdef __cplusplus
}
#endif

#endif /* CAH_MOCK_LOOPBACK_SERVER_H */
