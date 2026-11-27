/**
 * @file cah_ocaml_bridge.h
 * @brief Strict ISO C89 OCaml 5.5 custom-block handle manager, domain-safe
 * blocking I/O bridge, and binary-safe marshaling primitives.
 */
#ifndef CAH_OCAML_BRIDGE_H
/** @brief Header guard for `cah_ocaml_bridge.h`. */
#define CAH_OCAML_BRIDGE_H

#if !defined(__cplusplus) &&                                                   \
    (!defined(__STDC_VERSION__) || __STDC_VERSION__ < 199901L) &&              \
    !defined(inline)
#if defined(_MSC_VER)
/** @brief ISO C89 inline compatibility shim for MSVC. */
#define inline __inline
#elif defined(__GNUC__) || defined(__clang__)
/** @brief ISO C89 inline compatibility shim for GCC/Clang. */
#define inline __inline__
#else
/** @brief ISO C89 fallback empty inline compatibility shim. */
#define inline
#endif
#endif

#ifdef CDD_OCAML_STUB_STANDALONE
#include "mock_ocaml_runtime.h"
#else
/** @brief Restrict OCaml C headers to prefixed `caml_*` namespace. */
#define CAML_NAME_SPACE
#include <caml/alloc.h>
#include <caml/bigarray.h>
#include <caml/callback.h>
#include <caml/custom.h>
#include <caml/memory.h>
#include <caml/mlvalues.h>
#include <caml/threads.h>
#endif

#include <c_abstract_http/c_abstract_http.h>
#include <c_abstract_http/log.h>

#if defined(__GNUC__) || defined(__clang__)
/**
 * @brief C89 `-pedantic`-clean wrapper around OCaml 5's `Wosize_val` macro
 * (whose `<caml/mlvalues.h>` expansion uses `1ull`).
 * @param v Non-immediate OCaml block value.
 */
#define CAH_WOSIZE_VAL(v) (__extension__ Wosize_val(v))
#else
/**
 * @brief Wrapper around OCaml 5's `Wosize_val` macro.
 * @param v Non-immediate OCaml block value.
 */
#define CAH_WOSIZE_VAL(v) Wosize_val(v)
#endif

#ifdef __cplusplus
extern "C" {
#endif

/**
 * @brief Distinct runtime handle discriminants stored in `CahOcamlBox::magic`.
 */
enum CahOcamlHandleKind {
  CAH_HDL_CONFIG = 1,        /**< `struct HttpConfig *` */
  CAH_HDL_CLIENT = 2,        /**< `struct HttpClient *` */
  CAH_HDL_HEADERS = 3,       /**< `struct HttpHeaders *` */
  CAH_HDL_COOKIE_JAR = 4,    /**< `struct HttpCookieJar *` */
  CAH_HDL_PARTS = 5,         /**< `struct HttpParts *` */
  CAH_HDL_REQUEST = 6,       /**< `struct HttpRequest *` */
  CAH_HDL_RESPONSE = 7,      /**< `struct HttpResponse *` */
  CAH_HDL_RAW_TRANSPORT = 8, /**< `struct HttpTransportContext *` */
  CAH_HDL_MULTI = 9,         /**< `struct HttpMultiRequest *` */
  CAH_HDL_FUTURE = 10,       /**< `struct HttpFuture *` */
  CAH_HDL_CANCEL_FLAG = 11,  /**< `volatile int *` cancellation slot */
  CAH_HDL_EVENT_LOOP = 12,   /**< `struct ModalityEventLoop *` */
  CAH_HDL_MUTEX = 13,        /**< `struct AbstractHttpMutex *` */
  CAH_HDL_COND = 14,         /**< `struct AbstractHttpCond *` */
  CAH_HDL_THREAD_POOL = 15,  /**< `struct AbstractHttpThreadPool *` */
  CAH_HDL_TLS_KEY = 16,      /**< `struct AbstractHttpTlsKey *` */
  CAH_HDL_COROUTINE = 17,    /**< `struct AbstractHttpCoroutine *` */
  CAH_HDL_MESSAGE_BUS = 18,  /**< `struct AbstractHttpMessageBus *` */
  CAH_HDL_ACTOR = 19,        /**< `struct AbstractHttpActor *` */
  CAH_HDL_PROCESS = 20,      /**< `struct AbstractHttpProcess *` */
  CAH_HDL_IPC_PIPE = 21,     /**< `struct AbstractHttpIpcPipe *` */
  CAH_HDL_CMP_BINDING = 22   /**< `struct CmpProgressBinding *` */
};

/**
 * @brief Payload stored inside OCaml `Custom_tag` blocks for every C handle.
 */
struct CahOcamlBox {
  unsigned int magic;     /**< Active tag from `enum CahOcamlHandleKind`. */
  volatile int is_closed; /**< Non-zero once closed or GC-finalized. */
  int owner_domain_id;    /**< Owning OCaml 5.5 domain identifier. */
  int c_ptr_owned_by_cah; /**< `1` if allocated via `CAH_OCAML_*`. */
  void *c_ptr;            /**< Underlying C struct or opaque pointer. */
  void *aux_root;         /**< Optional callback/hook state pointer. */
  void (*aux_free_fn)(void *); /**< Optional destructor for `aux_root`. */
};

/**
 * @brief Allocates a fresh OCaml `Custom_tag` handle wrapping `c_ptr`.
 * @param kind Handle tag from `enum CahOcamlHandleKind`.
 * @param domain_id Owning OCaml 5.5 domain ID.
 * @param c_ptr Non-null C pointer to wrap.
 * @param owned_by_cah `1` if `c_ptr` must be released via `CAH_OCAML_FREE`.
 * @param aux_root Optional auxiliary callback bundle pointer.
 * @param aux_free_fn Optional destructor invoked on `aux_root` during close.
 * @return Newly allocated OCaml custom block value.
 */
value cah_box_alloc_handle(unsigned int kind, int domain_id, void *c_ptr,
                           int owned_by_cah, void *aux_root,
                           void (*aux_free_fn)(void *));

/**
 * @brief Validates an open `CahOcamlBox` of `expected_kind` and extracts
 * `c_ptr`.
 * @param v_box OCaml custom block value.
 * @param expected_kind Expected `enum CahOcamlHandleKind` tag.
 * @param out_ptr Output pointer receiving `box->c_ptr`.
 * @return `C_ABSTRACT_HTTP_SUCCESS` when open and matching, else error code.
 */
c_abstract_http_error_t cah_box_unwrap(value v_box, unsigned int expected_kind,
                                       void **out_ptr);

/**
 * @brief Replaces any `aux_root` attached to `v_box` (releasing any prior
 * `aux_root` first).
 * @param v_box Target OCaml custom block value.
 * @param aux_root New auxiliary state pointer (or `NULL`).
 * @param aux_free_fn Destructor for `aux_root` (or `NULL`).
 */
void cah_box_set_aux(value v_box, void *aux_root, void (*aux_free_fn)(void *));

/**
 * @brief Retrieves `aux_root` from an open `v_box` without detaching it.
 * @param v_box Target OCaml custom block value.
 * @return `box->aux_root` pointer or `NULL`.
 */
void *cah_box_get_aux(value v_box);

/**
 * @brief Builds an OCaml `(int * 'a option)` 2-tuple (`(rc, Some v)` when
 * `rc == 0`, else `(rc, None)`).
 * @param rc C status code.
 * @param v_payload Payload value wrapped in `Some` only when `rc == 0`.
 * @return OCaml 2-tuple `(rc, option)`.
 */
value cah_pair_rc_opt(int rc, value v_payload);

/**
 * @brief Builds an OCaml `(int * 'a)` 2-tuple `(Val_int(rc), v_second)`.
 * @param rc C integer status code.
 * @param v_second Second tuple element.
 * @return OCaml 2-tuple `(rc, v_second)`.
 */
value cah_pair_rc_val(int rc, value v_second);

/**
 * @brief Allocates an OCaml `Some v` block (`Tag 0`, size `1`).
 * @param v Inner OCaml value.
 * @return `Some v` (or `None` is `Val_int(0)`).
 */
value cah_alloc_some(value v);

/**
 * @brief Duplicates an optional OCaml string (`None` -> `NULL`, `Some s` ->
 * C heap NUL-terminated copy via `CAH_OCAML_MALLOC`).
 * @param v_opt OCaml `string option`.
 * @param out_str Output pointer receiving `NULL` or heap string.
 * @return `0` on success, or `C_ABSTRACT_HTTP_ERR_NOMEM` on OOM.
 */
int cah_dup_string_opt(value v_opt, char **out_str);

/**
 * @brief Duplicates a binary OCaml string of `caml_string_length(v_str)` bytes
 * onto the C heap via `CAH_OCAML_MALLOC` (always NUL-padded at `len`).
 * @param v_str OCaml `string` value.
 * @param out_buf Output pointer receiving heap copy.
 * @param out_len Output pointer receiving exact byte length.
 * @return `0` on success, or `C_ABSTRACT_HTTP_ERR_NOMEM` on OOM.
 */
int cah_dup_binary_string(value v_str, char **out_buf, size_t *out_len);

/* --- OCaml `external` Primitives: Box Lifecycle --- */

/**
 * @brief Idempotently closes any `CahOcamlBox` handle.
 * @param v_box OCaml handle block.
 * @return Tagged C status integer (`0` on success or if already closed).
 */
value cah_ocaml_box_close(value v_box);

/**
 * @brief Checks whether `v_box` has been closed.
 * @param v_box OCaml handle block.
 * @return `Val_true` if closed, `Val_false` if open.
 */
value cah_ocaml_box_is_closed(value v_box);

/**
 * @brief Queries the owning OCaml 5.5 domain ID stored in `v_box`.
 * @param v_box OCaml handle block.
 * @return Tagged domain ID integer.
 */
value cah_ocaml_box_owner_domain(value v_box);

/**
 * @brief Queries the raw C pointer address stored in `v_box` (`0n` if closed).
 * @param v_box OCaml handle block.
 * @return Boxed `nativeint` pointer value.
 */
value cah_ocaml_box_ptr(value v_box);

/* --- OCaml `external` Primitives: Handle Constructors --- */

/**
 * @brief Allocates and initializes a boxed `HttpConfig`.
 * @param v_dom Owning domain ID.
 * @return `(rc, config_box option)`.
 */
value cah_ocaml_config_create(value v_dom);

/**
 * @brief Allocates and initializes a boxed `HttpHeaders`.
 * @param v_dom Owning domain ID.
 * @return `(rc, headers_box option)`.
 */
value cah_ocaml_headers_create(value v_dom);

/**
 * @brief Allocates and initializes a boxed `HttpCookieJar`.
 * @param v_dom Owning domain ID.
 * @return `(rc, jar_box option)`.
 */
value cah_ocaml_cookie_jar_create(value v_dom);

/**
 * @brief Allocates and initializes a boxed `HttpParts`.
 * @param v_dom Owning domain ID.
 * @return `(rc, parts_box option)`.
 */
value cah_ocaml_parts_create(value v_dom);

/**
 * @brief Allocates and initializes a boxed `HttpRequest`.
 * @param v_dom Owning domain ID.
 * @return `(rc, req_box option)`.
 */
value cah_ocaml_request_create(value v_dom);

/**
 * @brief Allocates and initializes a boxed `HttpResponse`.
 * @param v_dom Owning domain ID.
 * @return `(rc, resp_box option)`.
 */
value cah_ocaml_response_create(value v_dom);

/**
 * @brief Allocates and initializes a boxed `HttpMultiRequest`.
 * @param v_dom Owning domain ID.
 * @return `(rc, multi_box option)`.
 */
value cah_ocaml_multi_create(value v_dom);

/**
 * @brief Allocates and initializes a boxed `HttpFuture`.
 * @param v_dom Owning domain ID.
 * @return `(rc, future_box option)`.
 */
value cah_ocaml_future_create(value v_dom);

/**
 * @brief Allocates a pinned `volatile int` cooperative cancellation slot.
 * @param v_dom Owning domain ID.
 * @return `(rc, cancel_box option)`.
 */
value cah_ocaml_cancel_flag_create(value v_dom);

/**
 * @brief Sets the integer state (`0` or `1`) of a `CAH_HDL_CANCEL_FLAG` slot.
 * @param v_flag Boxed cancellation flag.
 * @param v_state Desired integer value.
 * @return Tagged C status code.
 */
value cah_ocaml_cancel_flag_set(value v_flag, value v_state);

/**
 * @brief Reads the integer state of a `CAH_HDL_CANCEL_FLAG` slot.
 * @param v_flag Boxed cancellation flag.
 * @return `(rc, state_int)`.
 */
value cah_ocaml_cancel_flag_get(value v_flag);

/**
 * @brief Allocates and initializes a raw socket `HttpTransportContext`.
 * @param v_dom Owning domain ID.
 * @return `(rc, raw_box option)`.
 */
value cah_ocaml_raw_transport_create(value v_dom);

/**
 * @brief Allocates and initializes an `HttpClient` + active OS transport.
 * @param v_dom Owning domain ID.
 * @param v_base_url Optional base URL (`string option`).
 * @param v_cfg_opt Optional `config_box option` to copy into `client->config`.
 * @return `(rc, client_box option)`.
 */
value cah_ocaml_client_create(value v_dom, value v_base_url, value v_cfg_opt);

/**
 * @brief Allocates a `ModalityEventLoop` (`v_backend < 0` -> `http_loop_init`,
 * else `http_loop_init_with_backend`).
 * @param v_dom Owning domain ID.
 * @param v_backend Backend enum integer (`-1` for default auto).
 * @return `(rc, loop_box option)`.
 */
value cah_ocaml_event_loop_create(value v_dom, value v_backend);

/**
 * @brief Allocates an `AbstractHttpMutex`.
 * @param v_dom Owning domain ID.
 * @return `(rc, mutex_box option)`.
 */
value cah_ocaml_mutex_create(value v_dom);

/**
 * @brief Allocates an `AbstractHttpCond`.
 * @param v_dom Owning domain ID.
 * @return `(rc, cond_box option)`.
 */
value cah_ocaml_cond_create(value v_dom);

/**
 * @brief Allocates an `AbstractHttpThreadPool` with `v_num_threads` workers.
 * @param v_dom Owning domain ID.
 * @param v_num_threads Worker thread count.
 * @return `(rc, pool_box option)`.
 */
value cah_ocaml_thread_pool_create(value v_dom, value v_num_threads);

/**
 * @brief Allocates an `AbstractHttpMessageBus`.
 * @param v_dom Owning domain ID.
 * @return `(rc, bus_box option)`.
 */
value cah_ocaml_message_bus_create(value v_dom);

/**
 * @brief Allocates and initializes an `AbstractHttpIpcPipe` pair.
 * @param v_dom Owning domain ID.
 * @return `(rc, pipe_box option)`.
 */
value cah_ocaml_ipc_pipe_create(value v_dom);

/* --- Headers, Cookies, Multipart & Config --- */

/**
 * @brief Appends a `(key, value)` header to a boxed `HttpHeaders`.
 * @param v_hdrs Boxed `HttpHeaders`.
 * @param v_key Header key string.
 * @param v_val Header value string.
 * @return Tagged C status code.
 */
value cah_ocaml_headers_add(value v_hdrs, value v_key, value v_val);

/**
 * @brief Looks up `v_key` case-insensitively in `HttpHeaders` (`None` when
 * absent).
 * @param v_hdrs Boxed `HttpHeaders`.
 * @param v_key Header key string.
 * @return `(rc, string option)`.
 */
value cah_ocaml_headers_get(value v_hdrs, value v_key);

/**
 * @brief Removes `v_key` case-insensitively from `HttpHeaders`.
 * @param v_hdrs Boxed `HttpHeaders`.
 * @param v_key Header key string.
 * @return Tagged C status code.
 */
value cah_ocaml_headers_remove(value v_hdrs, value v_key);

/**
 * @brief Returns `(rc, count)` of entries in `HttpHeaders`.
 * @param v_hdrs Boxed `HttpHeaders`.
 * @return `(rc, count)`.
 */
value cah_ocaml_headers_count(value v_hdrs);

/**
 * @brief Returns `(rc, (key, val) option)` at zero-based index `v_idx`.
 * @param v_hdrs Boxed `HttpHeaders`.
 * @param v_idx Zero-based index.
 * @return `(rc, (string * string) option)`.
 */
value cah_ocaml_headers_nth(value v_hdrs, value v_idx);

/**
 * @brief Sets a `(name, value)` cookie in `HttpCookieJar`.
 * @param v_jar Boxed `HttpCookieJar`.
 * @param v_name Cookie name.
 * @param v_val Cookie value.
 * @return Tagged C status code.
 */
value cah_ocaml_cookie_jar_set(value v_jar, value v_name, value v_val);

/**
 * @brief Looks up a cookie value by `v_name` (`None` when absent).
 * @param v_jar Boxed `HttpCookieJar`.
 * @param v_name Cookie name.
 * @return `(rc, string option)`.
 */
value cah_ocaml_cookie_jar_get(value v_jar, value v_name);

/**
 * @brief Parses an RFC 6265 `Set-Cookie` header into `HttpCookieJar`.
 * @param v_jar Boxed `HttpCookieJar`.
 * @param v_raw Raw `Set-Cookie` header value.
 * @return Tagged C status code.
 */
value cah_ocaml_cookie_jar_parse_set_cookie(value v_jar, value v_raw);

/**
 * @brief Builds a filtered `Cookie` header string for `v_url_opt`, copying and
 * immediately `free()`ing the C buffer.
 * @param v_jar Boxed `HttpCookieJar`.
 * @param v_url_opt Optional request URL (`string option`).
 * @return `(rc, string option)`.
 */
value cah_ocaml_cookie_jar_build_header(value v_jar, value v_url_opt);

/**
 * @brief Returns `(rc, count)` of stored cookies in `HttpCookieJar`.
 * @param v_jar Boxed `HttpCookieJar`.
 * @return `(rc, count)`.
 */
value cah_ocaml_cookie_jar_count(value v_jar);

/**
 * @brief Reads all 8 fields of cookie `v_idx` in `HttpCookieJar`.
 * @param v_jar Boxed `HttpCookieJar`.
 * @param v_idx Zero-based index.
 * @return `(rc, cookie_tuple option)`.
 */
value cah_ocaml_cookie_jar_nth(value v_jar, value v_idx);

/**
 * @brief Returns `(rc, count)` of parts in standalone `HttpParts`.
 * @param v_parts Boxed `HttpParts`.
 * @return `(rc, count)`.
 */
value cah_ocaml_parts_count(value v_parts);

/**
 * @brief Applies all 28 wire fields of a raw config record onto `HttpConfig`.
 * @param v_cfg Boxed `HttpConfig`.
 * @param v_raw Raw OCaml record of 28 config fields.
 * @return Tagged C status code.
 */
value cah_ocaml_config_apply_raw(value v_cfg, value v_raw);

/**
 * @brief Reads all scalar, string, and binary CA fields from `HttpConfig`
 * into a 27-field raw snapshot tuple.
 * @param v_cfg Boxed `HttpConfig`.
 * @return `(rc, raw_snapshot option)`.
 */
value cah_ocaml_config_read_raw(value v_cfg);

/* --- Request, Multipart, Auth, OAuth2 & Response --- */

/**
 * @brief Replaces `req->url` on a boxed `HttpRequest`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_url Destination URL string.
 * @return Tagged C status code.
 */
value cah_ocaml_request_set_url(value v_req, value v_url);

/**
 * @brief Reads `req->url` from a boxed `HttpRequest`.
 * @param v_req Boxed `HttpRequest`.
 * @return `(rc, string option)`.
 */
value cah_ocaml_request_get_url(value v_req);

/**
 * @brief Sets `req->method` on a boxed `HttpRequest`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_meth C `enum HttpMethod` integer.
 * @return Tagged C status code.
 */
value cah_ocaml_request_set_method(value v_req, value v_meth);

/**
 * @brief Reads `req->method` from a boxed `HttpRequest`.
 * @param v_req Boxed `HttpRequest`.
 * @return `(rc, int)`.
 */
value cah_ocaml_request_get_method(value v_req);

/**
 * @brief Appends `(v_key, v_val)` onto `req->headers`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_key Header key string.
 * @param v_val Header value string.
 * @return Tagged C status code.
 */
value cah_ocaml_request_add_header(value v_req, value v_key, value v_val);

/**
 * @brief Looks up `v_key` in `req->headers`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_key Header key string.
 * @return `(rc, string option)`.
 */
value cah_ocaml_request_get_header(value v_req, value v_key);

/**
 * @brief Returns `(rc, (key * value) list)` for `req->headers`.
 * @param v_req Boxed `HttpRequest`.
 * @return `(rc, (string * string) list)`.
 */
value cah_ocaml_request_headers_list(value v_req);

/**
 * @brief Copies a binary `string` (preserving `\x00`) into `req->body`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_str Binary OCaml string.
 * @return Tagged C status code.
 */
value cah_ocaml_request_set_body_string(value v_req, value v_str);

/**
 * @brief Copies a bounds-validated `bytes` slice into `req->body`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_bytes Source `bytes` buffer.
 * @param v_off Byte offset.
 * @param v_len Byte length.
 * @return Tagged C status code.
 */
value cah_ocaml_request_set_body_bytes(value v_req, value v_bytes, value v_off,
                                       value v_len);

/**
 * @brief Copies a bounds-validated `Bigstring` slice into `req->body`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_ba Source C-layout `Bigstring`.
 * @param v_off Byte offset.
 * @param v_len Byte length.
 * @return Tagged C status code.
 */
value cah_ocaml_request_set_body_bigstring(value v_req, value v_ba, value v_off,
                                           value v_len);

/**
 * @brief Queries `req->body_len`.
 * @param v_req Boxed `HttpRequest`.
 * @return `(rc, body_len)`.
 */
value cah_ocaml_request_body_length(value v_req);

/**
 * @brief Attaches or detaches a `CAH_HDL_CANCEL_FLAG` onto `req->cancel_token`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_flag_opt `cancel_box option`.
 * @return Tagged C status code.
 */
value cah_ocaml_request_set_cancel_flag(value v_req, value v_flag_opt);

/**
 * @brief Adds a binary-safe multipart segment to `HttpRequest`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_name Form field name.
 * @param v_filename_opt Optional filename (`string option`).
 * @param v_ctype_opt Optional MIME type (`string option`).
 * @param v_data Binary string payload (exact `caml_string_length`).
 * @return Tagged C status code.
 */
value cah_ocaml_request_add_part(value v_req, value v_name,
                                 value v_filename_opt, value v_ctype_opt,
                                 value v_data);

/**
 * @brief Adds a custom header to the most recently added multipart part.
 * @param v_req Boxed `HttpRequest`.
 * @param v_key Header key string.
 * @param v_val Header value string.
 * @return Tagged C status code.
 */
value cah_ocaml_request_add_part_header_last(value v_req, value v_key,
                                             value v_val);

/**
 * @brief Flattens `req->parts` into an RFC 7578 `multipart/form-data` body.
 * @param v_req Boxed `HttpRequest`.
 * @return Tagged C status code.
 */
value cah_ocaml_request_flatten_parts(value v_req);

/**
 * @brief Queries `req->parts.count`.
 * @param v_req Boxed `HttpRequest`.
 * @return `(rc, count)`.
 */
value cah_ocaml_request_parts_count(value v_req);

/**
 * @brief Sets an HTTP Bearer token on `req`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_tok Bearer token string.
 * @return Tagged C status code.
 */
value cah_ocaml_auth_bearer(value v_req, value v_tok);

/**
 * @brief Sets a pre-encoded HTTP Basic token on `req`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_tok Base64 token string.
 * @return Tagged C status code.
 */
value cah_ocaml_auth_basic(value v_req, value v_tok);

/**
 * @brief Encodes `username:password` as HTTP Basic auth on `req`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_user Username string.
 * @param v_pass Password string.
 * @return Tagged C status code.
 */
value cah_ocaml_auth_basic_userpwd(value v_req, value v_user, value v_pass);

/**
 * @brief Configures an OAuth 2.0 Password Grant request (native 7-arg entry).
 * @param v_req Boxed `HttpRequest`.
 * @param v_url Token endpoint URL.
 * @param v_user Resource owner username.
 * @param v_pass Resource owner password.
 * @param v_cid Optional client ID (`string option`).
 * @param v_csec Optional client secret (`string option`).
 * @param v_scope Optional scope (`string option`).
 * @return Tagged C status code.
 */
value cah_ocaml_oauth2_password(value v_req, value v_url, value v_user,
                                value v_pass, value v_cid, value v_csec,
                                value v_scope);

/**
 * @brief Bytecode trampoline for `cah_ocaml_oauth2_password`.
 * @param argv Argument vector (`7` elements).
 * @param argn Argument count.
 * @return Tagged C status code.
 */
value cah_ocaml_oauth2_password_bc(value *argv, int argn);

/**
 * @brief Configures an OAuth 2.0 Refresh Token Grant request (native 6-arg).
 * @param v_req Boxed `HttpRequest`.
 * @param v_url Token endpoint URL.
 * @param v_rtok Refresh token string.
 * @param v_cid Optional client ID (`string option`).
 * @param v_csec Optional client secret (`string option`).
 * @param v_scope Optional scope (`string option`).
 * @return Tagged C status code.
 */
value cah_ocaml_oauth2_refresh(value v_req, value v_url, value v_rtok,
                               value v_cid, value v_csec, value v_scope);

/**
 * @brief Bytecode trampoline for `cah_ocaml_oauth2_refresh`.
 * @param argv Argument vector (`6` elements).
 * @param argn Argument count.
 * @return Tagged C status code.
 */
value cah_ocaml_oauth2_refresh_bc(value *argv, int argn);

/**
 * @brief Configures an OAuth 2.0 Authorization Code + PKCE Grant (native
 * 7-arg).
 * @param v_req Boxed `HttpRequest`.
 * @param v_url Token endpoint URL.
 * @param v_code Authorization code.
 * @param v_redir Optional redirect URI (`string option`).
 * @param v_cid Optional client ID (`string option`).
 * @param v_csec Optional client secret (`string option`).
 * @param v_verif Optional PKCE code verifier (`string option`).
 * @return Tagged C status code.
 */
value cah_ocaml_oauth2_auth_code(value v_req, value v_url, value v_code,
                                 value v_redir, value v_cid, value v_csec,
                                 value v_verif);

/**
 * @brief Bytecode trampoline for `cah_ocaml_oauth2_auth_code`.
 * @param argv Argument vector (`7` elements).
 * @param argn Argument count.
 * @return Tagged C status code.
 */
value cah_ocaml_oauth2_auth_code_bc(value *argv, int argn);

/**
 * @brief Configures an OAuth 2.0 Client Credentials Grant (5-arg).
 * @param v_req Boxed `HttpRequest`.
 * @param v_url Token endpoint URL.
 * @param v_cid Optional client ID (`string option`).
 * @param v_csec Optional client secret (`string option`).
 * @param v_scope Optional scope (`string option`).
 * @return Tagged C status code.
 */
value cah_ocaml_oauth2_client_creds(value v_req, value v_url, value v_cid,
                                    value v_csec, value v_scope);

/**
 * @brief Configures an RFC 7523 OAuth 2.0 JWT Bearer Grant (4-arg).
 * @param v_req Boxed `HttpRequest`.
 * @param v_url Token endpoint URL.
 * @param v_jwt Signed JWT assertion string.
 * @param v_scope Optional scope (`string option`).
 * @return Tagged C status code.
 */
value cah_ocaml_oauth2_jwt_bearer(value v_req, value v_url, value v_jwt,
                                  value v_scope);

/**
 * @brief Configures an RFC 8628 Device Authorization Request (4-arg).
 * @param v_req Boxed `HttpRequest`.
 * @param v_url Device authorization endpoint URL.
 * @param v_cid Client ID string.
 * @param v_scope Optional scope (`string option`).
 * @return Tagged C status code.
 */
value cah_ocaml_oauth2_device_auth(value v_req, value v_url, value v_cid,
                                   value v_scope);

/**
 * @brief Configures an RFC 8628 Device Access Token Poll Request (4-arg).
 * @param v_req Boxed `HttpRequest`.
 * @param v_url Token endpoint URL.
 * @param v_cid Client ID string.
 * @param v_dev_code Device code string.
 * @return Tagged C status code.
 */
value cah_ocaml_oauth2_device_token(value v_req, value v_url, value v_cid,
                                    value v_dev_code);

/**
 * @brief Configures an RFC 7009 Token Revocation Request (native 6-arg).
 * @param v_req Boxed `HttpRequest`.
 * @param v_url Revocation endpoint URL.
 * @param v_tok Token to revoke.
 * @param v_hint Optional token type hint (`string option`).
 * @param v_cid Optional client ID (`string option`).
 * @param v_csec Optional client secret (`string option`).
 * @return Tagged C status code.
 */
value cah_ocaml_oauth2_revoke(value v_req, value v_url, value v_tok,
                              value v_hint, value v_cid, value v_csec);

/**
 * @brief Bytecode trampoline for `cah_ocaml_oauth2_revoke`.
 * @param argv Argument vector (`6` elements).
 * @param argn Argument count.
 * @return Tagged C status code.
 */
value cah_ocaml_oauth2_revoke_bc(value *argv, int argn);

/**
 * @brief Configures an RFC 7662 Token Introspection Request (native 6-arg).
 * @param v_req Boxed `HttpRequest`.
 * @param v_url Introspection endpoint URL.
 * @param v_tok Token to introspect.
 * @param v_hint Optional token type hint (`string option`).
 * @param v_cid Optional client ID (`string option`).
 * @param v_csec Optional client secret (`string option`).
 * @return Tagged C status code.
 */
value cah_ocaml_oauth2_introspect(value v_req, value v_url, value v_tok,
                                  value v_hint, value v_cid, value v_csec);

/**
 * @brief Bytecode trampoline for `cah_ocaml_oauth2_introspect`.
 * @param argv Argument vector (`6` elements).
 * @param argn Argument count.
 * @return Tagged C status code.
 */
value cah_ocaml_oauth2_introspect_bc(value *argv, int argn);

/**
 * @brief Builds an OAuth 2.0 Authorization URL (native 8-arg), copying and
 * immediately `free()`ing the returned C string.
 * @param v_auth_url Authorization endpoint URL.
 * @param v_cid Client ID.
 * @param v_rtype Response type (e.g. `"code"`).
 * @param v_redir Optional redirect URI (`string option`).
 * @param v_scope Optional scope (`string option`).
 * @param v_state Optional CSRF state (`string option`).
 * @param v_chal Optional PKCE challenge (`string option`).
 * @param v_meth Optional PKCE method (`string option`).
 * @return `(rc, string option)`.
 */
value cah_ocaml_oauth2_build_url(value v_auth_url, value v_cid, value v_rtype,
                                 value v_redir, value v_scope, value v_state,
                                 value v_chal, value v_meth);

/**
 * @brief Bytecode trampoline for `cah_ocaml_oauth2_build_url`.
 * @param argv Argument vector (`8` elements).
 * @param argn Argument count.
 * @return `(rc, string option)`.
 */
value cah_ocaml_oauth2_build_url_bc(value *argv, int argn);

/**
 * @brief Releases the OCaml 5.5 runtime lock and runs
 * `http_oauth2_localhost_intercept`, copying and freeing all 4 C strings.
 * @param v_port Validated TCP port (`1..65535`).
 * @param v_html Raw HTTP response payload to send back to the browser.
 * @return `(rc, (code_opt * state_opt * err_opt * desc_opt) option)`.
 */
value cah_ocaml_oauth2_intercept(value v_port, value v_html);

/* --- Response Inspection --- */

/**
 * @brief Queries `res->status_code`.
 * @param v_res Boxed `HttpResponse`.
 * @return `(rc, status_code)`.
 */
value cah_ocaml_response_status(value v_res);

/**
 * @brief Looks up `v_key` case-insensitively in `res->headers`.
 * @param v_res Boxed `HttpResponse`.
 * @param v_key Header key string.
 * @return `(rc, string option)`.
 */
value cah_ocaml_response_header(value v_res, value v_key);

/**
 * @brief Materializes `res->headers` into `(string * string) list`.
 * @param v_res Boxed `HttpResponse`.
 * @return `(rc, (string * string) list)`.
 */
value cah_ocaml_response_headers_list(value v_res);

/**
 * @brief Queries `res->body_len`.
 * @param v_res Boxed `HttpResponse`.
 * @return `(rc, body_len)`.
 */
value cah_ocaml_response_body_length(value v_res);

/**
 * @brief Copies `res->body` (`res->body_len` bytes, preserving `\x00`) into an
 * OCaml `string`.
 * @param v_res Boxed `HttpResponse`.
 * @return `(rc, string)`.
 */
value cah_ocaml_response_body_string(value v_res);

/**
 * @brief Copies `res->body` (`res->body_len` bytes) into a managed C-layout
 * `Bigstring`.
 * @param v_res Boxed `HttpResponse`.
 * @return `(rc, Bigstring.t option)`.
 */
value cah_ocaml_response_body_bigstring(value v_res);

/**
 * @brief Releases the OCaml runtime lock and saves `res->body` to `v_path`.
 * @param v_res Boxed `HttpResponse`.
 * @param v_path Destination filesystem path.
 * @return Tagged C status code.
 */
value cah_ocaml_response_save_to_file(value v_res, value v_path);

/* --- Client, Raw Transport, Future, Multi & Blocking I/O --- */

/**
 * @brief Calls `transport_global_init()`.
 * @param v_unit OCaml `()`.
 * @return Tagged C status code.
 */
value cah_ocaml_global_init(value v_unit);

/**
 * @brief Calls `transport_global_cleanup()`.
 * @param v_unit OCaml `()`.
 * @return Tagged C status code.
 */
value cah_ocaml_global_cleanup(value v_unit);

/**
 * @brief Calls `http_raw_global_init()`.
 * @param v_unit OCaml `()`.
 * @return Tagged C status code.
 */
value cah_ocaml_raw_global_init(value v_unit);

/**
 * @brief Calls `http_raw_global_cleanup()`.
 * @param v_unit OCaml `()`.
 * @return Tagged C status code.
 */
value cah_ocaml_raw_global_cleanup(value v_unit);

/**
 * @brief Reads `client->base_url`.
 * @param v_cli Boxed `HttpClient`.
 * @return `(rc, string option)`.
 */
value cah_ocaml_client_base_url(value v_cli);

/**
 * @brief Updates `client->base_url`.
 * @param v_cli Boxed `HttpClient`.
 * @param v_url_opt Optional base URL (`string option`).
 * @return Tagged C status code.
 */
value cah_ocaml_client_set_base_url(value v_cli, value v_url_opt);

/**
 * @brief Attaches or clears `client->loop`.
 * @param v_cli Boxed `HttpClient`.
 * @param v_loop_opt Optional `loop_box option`.
 * @return Tagged C status code.
 */
value cah_ocaml_client_set_loop(value v_cli, value v_loop_opt);

/**
 * @brief Attaches or clears `client->thread_pool`.
 * @param v_cli Boxed `HttpClient`.
 * @param v_pool_opt Optional `pool_box option`.
 * @return Tagged C status code.
 */
value cah_ocaml_client_set_thread_pool(value v_cli, value v_pool_opt);

/**
 * @brief Attaches or clears `client->message_bus`.
 * @param v_cli Boxed `HttpClient`.
 * @param v_bus_opt Optional `bus_box option`.
 * @return Tagged C status code.
 */
value cah_ocaml_client_set_message_bus(value v_cli, value v_bus_opt);

/**
 * @brief Toggles `http_apple_set_use_nsurlsession` on macOS (or returns
 * `C_ABSTRACT_HTTP_ERR_NOTSUP` on non-Apple backends).
 * @param v_cli Boxed `HttpClient`.
 * @param v_enabled Boolean toggle.
 * @return Tagged C status code.
 */
value cah_ocaml_client_set_apple_nsurlsession(value v_cli, value v_enabled);

/**
 * @brief Releases the OCaml 5.5 runtime lock and executes `http_client_send`.
 * @param v_dom Owning domain ID for the returned `Response.t`.
 * @param v_cli Boxed `HttpClient`.
 * @param v_req Boxed `HttpRequest`.
 * @return `(rc, resp_box option)`.
 */
value cah_ocaml_client_send(value v_dom, value v_cli, value v_req);

/**
 * @brief Applies a boxed `HttpConfig` to a raw socket `HttpTransportContext`.
 * @param v_raw Boxed `HttpTransportContext`.
 * @param v_cfg Boxed `HttpConfig`.
 * @return Tagged C status code.
 */
value cah_ocaml_raw_apply_config(value v_raw, value v_cfg);

/**
 * @brief Releases the OCaml 5.5 runtime lock and executes `http_raw_send`.
 * @param v_dom Owning domain ID for the returned `Response.t`.
 * @param v_raw Boxed `HttpTransportContext`.
 * @param v_req Boxed `HttpRequest`.
 * @return `(rc, resp_box option)`.
 */
value cah_ocaml_raw_send(value v_dom, value v_raw, value v_req);

/**
 * @brief Releases the OCaml 5.5 runtime lock and executes
 * `http_raw_send_multi`.
 * @param v_dom Owning domain ID for returned `Future.t` handles.
 * @param v_raw Boxed `HttpTransportContext`.
 * @param v_loop Boxed `ModalityEventLoop`.
 * @param v_reqs Array of boxed `HttpRequest` handles.
 * @return `(rc, future_box array option)`.
 */
value cah_ocaml_raw_send_multi(value v_dom, value v_raw, value v_loop,
                               value v_reqs);

/**
 * @brief Appends `v_req` to `HttpMultiRequest`.
 * @param v_multi Boxed `HttpMultiRequest`.
 * @param v_req Boxed `HttpRequest`.
 * @return Tagged C status code.
 */
value cah_ocaml_multi_add(value v_multi, value v_req);

/**
 * @brief Queries `multi->count`.
 * @param v_multi Boxed `HttpMultiRequest`.
 * @return `(rc, count)`.
 */
value cah_ocaml_multi_count(value v_multi);

/**
 * @brief Queries `future->is_ready`.
 * @param v_fut Boxed `HttpFuture`.
 * @return `(rc, bool)`.
 */
value cah_ocaml_future_is_ready(value v_fut);

/**
 * @brief Queries `future->error_code`.
 * @param v_fut Boxed `HttpFuture`.
 * @return `(rc, error_code)`.
 */
value cah_ocaml_future_error_code(value v_fut);

/**
 * @brief Transfers ownership of `future->response` into a boxed `HttpResponse`
 * (`None` when `future->response == NULL`).
 * @param v_dom Owning domain ID.
 * @param v_fut Boxed `HttpFuture`.
 * @return `(rc, resp_box option)`.
 */
value cah_ocaml_future_take_response(value v_dom, value v_fut);

/**
 * @brief Releases the OCaml 5.5 runtime lock and blocks in `http_future_await`.
 * @param v_fut Boxed `HttpFuture`.
 * @return Tagged C status code.
 */
value cah_ocaml_future_await(value v_fut);

/**
 * @brief Cancels a deferred `HttpFuture`.
 * @param v_fut Boxed `HttpFuture`.
 * @return Tagged C status code.
 */
value cah_ocaml_future_cancel(value v_fut);

/* --- WebSockets, SSE, Log & Modalities Non-Callback Primitives --- */

/**
 * @brief Initializes WebSocket state on `req` (`c_abstract_http_ws_init`).
 * @param v_req Boxed `HttpRequest`.
 * @param v_hdrs_arr String array of `"Key: Value"` headers (`[||]` if none).
 * @param v_subproto_opt Optional comma-joined subprotocol string.
 * @param v_mask Boolean client masking preference.
 * @return Tagged C status code.
 */
value cah_ocaml_ws_init(value v_req, value v_hdrs_arr, value v_subproto_opt,
                        value v_mask);

/**
 * @brief Sends a synchronous or queued asynchronous WebSocket frame.
 * @param v_req Boxed `HttpRequest`.
 * @param v_opcode C `enum c_abstract_http_ws_opcode` integer.
 * @param v_payload Binary frame payload string.
 * @param v_async `true` for `ws_send_async`, `false` for blocking `ws_send`.
 * @return Tagged C status code.
 */
value cah_ocaml_ws_send(value v_req, value v_opcode, value v_payload,
                        value v_async);

/**
 * @brief Sends a WebSocket Close control frame (`c_abstract_http_ws_close`).
 * @param v_req Boxed `HttpRequest`.
 * @param v_code RFC 6455 status code (e.g. `1000`).
 * @return Tagged C status code.
 */
value cah_ocaml_ws_close(value v_req, value v_code);

/**
 * @brief Releases WebSocket stream state attached to `req`.
 * @param v_req Boxed `HttpRequest`.
 * @return Tagged C status code.
 */
value cah_ocaml_ws_free(value v_req);

/**
 * @brief Initializes SSE stream state on `req` (`c_abstract_http_sse_init`).
 * @param v_req Boxed `HttpRequest`.
 * @param v_last_id_opt Optional `Last-Event-ID` (`string option`).
 * @param v_retry_ms Reconnect timeout in milliseconds.
 * @return Tagged C status code.
 */
value cah_ocaml_sse_init(value v_req, value v_last_id_opt, value v_retry_ms);

/**
 * @brief Releases SSE stream state attached to `req`.
 * @param v_req Boxed `HttpRequest`.
 * @return Tagged C status code.
 */
value cah_ocaml_sse_free(value v_req);

/**
 * @brief Emits `msg` safely through `c_abstract_http_log_debug("%s", msg)`.
 * @param v_msg Log message string (format-string-safe).
 * @return OCaml `()`.
 */
value cah_ocaml_log_debug_safe(value v_msg);

/**
 * @brief Queries active `enum HttpLoopBackend` of `ModalityEventLoop`.
 * @param v_loop Boxed `ModalityEventLoop`.
 * @return `(rc, backend_int)`.
 */
value cah_ocaml_loop_get_backend(value v_loop);

/**
 * @brief Releases the OCaml 5.5 runtime lock and runs `http_loop_run`.
 * @param v_loop Boxed `ModalityEventLoop`.
 * @return Tagged C status code.
 */
value cah_ocaml_loop_run(value v_loop);

/**
 * @brief Releases the OCaml 5.5 runtime lock and runs `http_loop_tick`.
 * @param v_loop Boxed `ModalityEventLoop`.
 * @return Tagged C status code.
 */
value cah_ocaml_loop_tick(value v_loop);

/**
 * @brief Requests `http_loop_stop` on `ModalityEventLoop`.
 * @param v_loop Boxed `ModalityEventLoop`.
 * @return Tagged C status code.
 */
value cah_ocaml_loop_stop(value v_loop);

/**
 * @brief Resets `stop_requested` via `abstract_http_event_loop_test_unstop`.
 * @param v_loop Boxed `ModalityEventLoop`.
 * @return Tagged C status code.
 */
value cah_ocaml_loop_test_unstop(value v_loop);

/**
 * @brief Updates watched events for `v_fd` via `http_loop_mod_fd`.
 * @param v_loop Boxed `ModalityEventLoop`.
 * @param v_fd File descriptor integer.
 * @param v_events Event bitmask.
 * @return Tagged C status code.
 */
value cah_ocaml_loop_mod_fd(value v_loop, value v_fd, value v_events);

/**
 * @brief Removes `v_fd` from `ModalityEventLoop` via `http_loop_remove_fd`.
 * @param v_loop Boxed `ModalityEventLoop`.
 * @param v_fd File descriptor integer.
 * @return Tagged C status code.
 */
value cah_ocaml_loop_remove_fd(value v_loop, value v_fd);

/**
 * @brief Cancels `v_timer_id` via `http_loop_cancel_timer`.
 * @param v_loop Boxed `ModalityEventLoop`.
 * @param v_timer_id Timer identifier.
 * @return Tagged C status code.
 */
value cah_ocaml_loop_cancel_timer(value v_loop, value v_timer_id);

/**
 * @brief Wakes up a blocked `ModalityEventLoop` via `http_loop_wakeup`.
 * @param v_loop Boxed `ModalityEventLoop`.
 * @return Tagged C status code.
 */
value cah_ocaml_loop_wakeup(value v_loop);

/**
 * @brief Queries `c_abstract_http_get_time_ms(&out_ms)`.
 * @param v_unit OCaml `()`.
 * @return `(rc, timestamp_ms)`.
 */
value cah_ocaml_loop_current_time_ms(value v_unit);

/**
 * @brief Releases the OCaml runtime lock and acquires `AbstractHttpMutex`.
 * @param v_mtx Boxed `AbstractHttpMutex`.
 * @return Tagged C status code.
 */
value cah_ocaml_mutex_lock(value v_mtx);

/**
 * @brief Unlocks `AbstractHttpMutex`.
 * @param v_mtx Boxed `AbstractHttpMutex`.
 * @return Tagged C status code.
 */
value cah_ocaml_mutex_unlock(value v_mtx);

/**
 * @brief Releases the OCaml runtime lock and waits on `AbstractHttpCond`.
 * @param v_cond Boxed `AbstractHttpCond`.
 * @param v_mtx Boxed `AbstractHttpMutex`.
 * @return Tagged C status code.
 */
value cah_ocaml_cond_wait(value v_cond, value v_mtx);

/**
 * @brief Signals one waiter on `AbstractHttpCond`.
 * @param v_cond Boxed `AbstractHttpCond`.
 * @return Tagged C status code.
 */
value cah_ocaml_cond_signal(value v_cond);

/**
 * @brief Broadcasts to all waiters on `AbstractHttpCond`.
 * @param v_cond Boxed `AbstractHttpCond`.
 * @return Tagged C status code.
 */
value cah_ocaml_cond_broadcast(value v_cond);

/**
 * @brief Releases the OCaml runtime lock and resumes `AbstractHttpCoroutine`.
 * @param v_co Boxed `AbstractHttpCoroutine`.
 * @return Tagged C status code.
 */
value cah_ocaml_coroutine_resume(value v_co);

/**
 * @brief Releases the OCaml runtime lock and yields from the active coroutine.
 * @param v_unit OCaml `()`.
 * @return Tagged C status code.
 */
value cah_ocaml_coroutine_yield(value v_unit);

/**
 * @brief Queries `abstract_http_coroutine_is_done`.
 * @param v_co Boxed `AbstractHttpCoroutine`.
 * @return `(rc, is_done_bool)`.
 */
value cah_ocaml_coroutine_is_done(value v_co);

/**
 * @brief Releases the OCaml runtime lock and processes queued actor messages.
 * @param v_bus Boxed `AbstractHttpMessageBus`.
 * @return `(rc, processed_count)`.
 */
value cah_ocaml_message_bus_process(value v_bus);

/**
 * @brief Enqueues an `AbstractHttpMessage` carrying an integer `slot_id`
 * payload onto `AbstractHttpMessageBus` (zero `Obj.magic`).
 * @param v_bus Boxed `AbstractHttpMessageBus`.
 * @param v_sender_opt Optional sender `actor_box option`.
 * @param v_recv Receiver `actor_box`.
 * @param v_msg_type Message type integer.
 * @param v_slot_id Integer registry slot ID stored in `msg.payload`.
 * @return Tagged C status code.
 */
value cah_ocaml_actor_send(value v_bus, value v_sender_opt, value v_recv,
                           value v_msg_type, value v_slot_id);

/**
 * @brief Retrieves the integer state slot ID stored in `actor->state`.
 * @param v_actor Boxed `AbstractHttpActor`.
 * @return `(rc, state_slot_id)`.
 */
value cah_ocaml_actor_get_state_slot(value v_actor);

/**
 * @brief Retrieves the actor's NUL-terminated name string.
 * @param v_actor Boxed `AbstractHttpActor`.
 * @return `(rc, name_string)`.
 */
value cah_ocaml_actor_get_name(value v_actor);

/**
 * @brief Releases the OCaml runtime lock and writes `v_str` to `pipe->write`.
 * @param v_pipe Boxed `AbstractHttpIpcPipe`.
 * @param v_str Binary data string to write.
 * @return Tagged C status code.
 */
value cah_ocaml_ipc_pipe_write(value v_pipe, value v_str);

/**
 * @brief Releases the OCaml runtime lock and reads `v_len` bytes from
 * `pipe->read`.
 * @param v_pipe Boxed `AbstractHttpIpcPipe`.
 * @param v_len Exact byte count to read.
 * @return `(rc, binary_string)`.
 */
value cah_ocaml_ipc_pipe_read(value v_pipe, value v_len);

/**
 * @brief Releases the OCaml runtime lock and spawns a child worker process
 * (`abstract_http_process_spawn`), returning `(proc_box, p2c_box, c2p_box)`.
 * @param v_dom Owning domain ID.
 * @return `(rc, (proc_box * pipe_box * pipe_box) option)`.
 */
value cah_ocaml_process_spawn(value v_dom);

/**
 * @brief Releases the OCaml runtime lock, waits for `v_proc` via
 * `abstract_http_process_wait_and_free`, and marks `v_proc` closed.
 * @param v_proc Boxed `AbstractHttpProcess`.
 * @return `(rc, exit_code)`.
 */
value cah_ocaml_process_wait_and_free(value v_proc);

/**
 * @brief Serializes `HttpRequest` into a binary OCaml string and immediately
 * `free()`s the C buffer.
 * @param v_req Boxed `HttpRequest`.
 * @return `(rc, serialized_string)`.
 */
value cah_ocaml_ipc_serialize_request(value v_req);

/**
 * @brief Deserializes a binary OCaml string into `HttpRequest`.
 * @param v_buf Binary serialized buffer.
 * @param v_req Target boxed `HttpRequest`.
 * @return Tagged C status code.
 */
value cah_ocaml_ipc_deserialize_request(value v_buf, value v_req);

/**
 * @brief Serializes `HttpResponse` into a binary OCaml string and immediately
 * `free()`s the C buffer.
 * @param v_res Boxed `HttpResponse`.
 * @return `(rc, serialized_string)`.
 */
value cah_ocaml_ipc_serialize_response(value v_res);

/**
 * @brief Deserializes a binary OCaml string into `HttpResponse`.
 * @param v_buf Binary serialized buffer.
 * @param v_res Target boxed `HttpResponse`.
 * @return Tagged C status code.
 */
value cah_ocaml_ipc_deserialize_response(value v_buf, value v_res);

/**
 * @brief Maps a `CmpModality` enum integer via `cmp_http_modality_adapter`.
 * @param v_cmp_mod `enum CmpModality` integer.
 * @return `(rc, exec_modality_int)`.
 */
value cah_ocaml_cmp_modality_adapter(value v_cmp_mod);

/**
 * @brief Injects a `CmpAppConfig` into `HttpConfig` via
 * `cmp_http_inject_config`.
 * @param v_cmp_mod `enum CmpModality` integer.
 * @param v_min_thr Minimum thread count.
 * @param v_max_thr Maximum thread count.
 * @param v_cfg Target boxed `HttpConfig`.
 * @return Tagged C status code.
 */
value cah_ocaml_cmp_inject_config(value v_cmp_mod, value v_min_thr,
                                  value v_max_thr, value v_cfg);

/**
 * @brief Converts a POSIX OCaml `Unix.file_descr` immediate value into an
 * OCaml `int` file descriptor without `%identity` or `Obj.magic`.
 * @param v_fd OCaml `Unix.file_descr` value.
 * @return Tagged OCaml `int` file descriptor.
 */
value cah_ocaml_unix_fd_to_int(value v_fd);

#ifdef __cplusplus
}
#endif

#endif /* CAH_OCAML_BRIDGE_H */
