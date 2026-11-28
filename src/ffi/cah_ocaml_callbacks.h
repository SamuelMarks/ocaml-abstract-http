/**
 * @file cah_ocaml_callbacks.h
 * @brief Per-OS-thread OCaml 5.5 runtime-lock tracking, generational global
 * roots, and C-to-OCaml callback trampolines across all 18 `c-abstract-http`
 * callback and hook interfaces.
 */
#ifndef CAH_OCAML_CALLBACKS_H
/** @brief Header guard for `cah_ocaml_callbacks.h`. */
#define CAH_OCAML_CALLBACKS_H

#include "cah_ocaml_bridge.h"

#ifdef __cplusplus
extern "C" {
#endif

/**
 * @brief Per-callback generational-root slot with structured error capture.
 */
struct CahOcamlCallbackSlot {
  value closure;          /**< Registered OCaml closure value. */
  int has_root;           /**< `1` while registered as a generational root. */
  int aborted;            /**< `1` if callback returned `Error` or raised. */
  int abort_rc;           /**< Non-zero C error code returned to caller. */
  char callback_name[48]; /**< Diagnostic hook name for `Callback_failed`. */
  char error_detail[256]; /**< Captured error/exception detail text. */
};

/**
 * @brief Marks the calling OS thread as holding the OCaml 5.5 runtime lock.
 */
void cah_runtime_mark_held(void);

/**
 * @brief Marks the calling OS thread as releasing the OCaml 5.5 runtime lock
 * and calls `caml_release_runtime_system()`.
 */
void cah_runtime_release(void);

/**
 * @brief Calls `caml_acquire_runtime_system()` and marks the calling OS thread
 * as holding the OCaml 5.5 runtime lock.
 */
void cah_runtime_acquire(void);

/**
 * @brief Initializes a `CahOcamlCallbackSlot` and registers its generational
 * global root.
 * @param slot Target callback slot.
 * @param v_closure OCaml closure to root.
 * @param name Diagnostic hook identifier.
 */
void cah_cb_slot_init(struct CahOcamlCallbackSlot *slot, value v_closure,
                      const char *name);

/**
 * @brief Removes any active generational global root from `slot`.
 * @param slot Target callback slot.
 */
void cah_cb_slot_clear(struct CahOcamlCallbackSlot *slot);

/**
 * @brief Attaches or clears `http_on_chunk_fn` on `HttpRequest`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_cb_opt `(bytes -> (int, int * string) result) option`.
 * @return Tagged C status code.
 */
value cah_ocaml_request_set_on_chunk(value v_req, value v_cb_opt);

/**
 * @brief Attaches or clears `http_read_chunk_fn` on `HttpRequest`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_expected_len Expected upload byte length (`0` for chunked/unknown).
 * @param v_cb_opt `(bytes -> int -> (int, int * string) result) option`.
 * @return Tagged C status code.
 */
value cah_ocaml_request_set_read_chunk(value v_req, value v_expected_len,
                                       value v_cb_opt);

/**
 * @brief Attaches or clears `http_on_progress_fn` on `HttpRequest`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_cb_opt `(int64 -> int64 -> (int, int * string) result) option`.
 * @return Tagged C status code.
 */
value cah_ocaml_request_set_on_progress(value v_req, value v_cb_opt);

/**
 * @brief Consumes any pending callback failure recorded on `v_req`.
 * @param v_req Boxed `HttpRequest`.
 * @return `(callback_name * error_detail) option`.
 */
value cah_ocaml_request_take_cb_error(value v_req);

/**
 * @brief Releases the OCaml runtime lock and dispatches
 * `http_client_send_multi` with an optional `http_multi_progress_cb`.
 * @param v_dom Owning domain ID for allocated `Future.t` handles.
 * @param v_cli Boxed `HttpClient`.
 * @param v_reqs Array of boxed `HttpRequest` handles.
 * @param v_prog_opt Optional multi-progress closure.
 * @param v_fail_fast Boolean fail-fast toggle.
 * @return `(rc, (future_box array * (string * string) option) option)`.
 */
value cah_ocaml_client_send_multi(value v_dom, value v_cli, value v_reqs,
                                  value v_prog_opt, value v_fail_fast);

/**
 * @brief Releases the OCaml runtime lock and runs
 * `c_abstract_http_ws_sync_read_loop`.
 * @param v_cli Boxed `HttpClient`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_on_msg Message callback `(int -> bytes -> bool -> ...)`.
 * @param v_on_err Error callback `(int -> ...)`.
 * @param v_on_close Close callback `(int -> ...)`.
 * @param v_flag_opt Optional `cancel_box option` exit flag.
 * @return `(rc, (string * string) option)`.
 */
value cah_ocaml_ws_sync_read_loop(value v_cli, value v_req, value v_on_msg,
                                  value v_on_err, value v_on_close,
                                  value v_flag_opt);

/**
 * @brief Bytecode trampoline for `cah_ocaml_ws_sync_read_loop`.
 * @param argv Argument vector (`6` elements).
 * @param argn Argument count.
 * @return `(rc, (string * string) option)`.
 */
value cah_ocaml_ws_sync_read_loop_bc(value *argv, int argn);

/**
 * @brief Releases the OCaml runtime lock and executes
 * `c_abstract_http_ws_async_connect` or `c_abstract_http_ws_async_register`.
 * @param v_cli Boxed `HttpClient`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_on_msg Message callback.
 * @param v_on_err Error callback.
 * @param v_on_close Close callback.
 * @param v_is_connect `true` for `ws_async_connect`, `false` for `register`.
 * @return Tagged C status code.
 */
value cah_ocaml_ws_async_setup(value v_cli, value v_req, value v_on_msg,
                               value v_on_err, value v_on_close,
                               value v_is_connect);

/**
 * @brief Bytecode trampoline for `cah_ocaml_ws_async_setup`.
 * @param argv Argument vector (`6` elements).
 * @param argn Argument count.
 * @return Tagged C status code.
 */
value cah_ocaml_ws_async_setup_bc(value *argv, int argn);

/**
 * @brief Releases the OCaml runtime lock and runs
 * `c_abstract_http_sse_sync_read_loop`.
 * @param v_cli Boxed `HttpClient`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_on_evt Event callback `(string option -> string -> string -> ...)`.
 * @param v_on_err Error callback `(int -> ...)`.
 * @param v_on_close Close callback `(unit -> ...)`.
 * @param v_flag_opt Optional `cancel_box option` exit flag.
 * @return `(rc, (string * string) option)`.
 */
value cah_ocaml_sse_sync_read_loop(value v_cli, value v_req, value v_on_evt,
                                   value v_on_err, value v_on_close,
                                   value v_flag_opt);

/**
 * @brief Bytecode trampoline for `cah_ocaml_sse_sync_read_loop`.
 * @param argv Argument vector (`6` elements).
 * @param argn Argument count.
 * @return `(rc, (string * string) option)`.
 */
value cah_ocaml_sse_sync_read_loop_bc(value *argv, int argn);

/**
 * @brief Registers SSE callbacks on `client->loop` via
 * `c_abstract_http_sse_async_register`.
 * @param v_cli Boxed `HttpClient`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_on_evt Event callback.
 * @param v_on_err Error callback.
 * @param v_on_close Close callback.
 * @return Tagged C status code.
 */
value cah_ocaml_sse_async_register(value v_cli, value v_req, value v_on_evt,
                                   value v_on_err, value v_on_close);

/**
 * @brief Registers an OCaml socket readiness callback via `http_loop_add_fd`.
 * @param v_loop Boxed `ModalityEventLoop`.
 * @param v_fd File descriptor integer.
 * @param v_events Bitmask of `enum HttpLoopEvent`.
 * @param v_cb OCaml callback `(int -> int -> (int, int * string) result)`.
 * @return Tagged C status code.
 */
value cah_ocaml_loop_add_fd(value v_loop, value v_fd, value v_events,
                            value v_cb);

/**
 * @brief Registers an OCaml timer callback via `http_loop_add_timer`.
 * @param v_loop Boxed `ModalityEventLoop`.
 * @param v_timeout_ms Milliseconds until expiration (`int64`).
 * @param v_cb OCaml callback `(int -> (int, int * string) result)`.
 * @return `(rc, timer_id)`.
 */
value cah_ocaml_loop_add_timer(value v_loop, value v_timeout_ms, value v_cb);

/**
 * @brief Creates a `ModalityEventLoop` backed by OCaml `HttpLoopHooks`
 * (`http_loop_init_external`).
 * @param v_dom Owning domain ID.
 * @param v_hooks 6-element tuple of external reactor hook closures.
 * @return `(rc, loop_box option)`.
 */
value cah_ocaml_loop_create_external(value v_dom, value v_hooks);

/**
 * @brief Enqueues an OCaml task closure onto `AbstractHttpThreadPool`
 * (`abstract_http_thread_pool_push`).
 * @param v_pool Boxed `AbstractHttpThreadPool`.
 * @param v_cb OCaml closure `(unit -> (int, int * string) result)`.
 * @return Tagged C status code.
 */
value cah_ocaml_thread_pool_push(value v_pool, value v_cb);

/**
 * @brief Creates an `AbstractHttpThreadPool` delegating `push` to an OCaml
 * closure (`abstract_http_thread_pool_init_external`).
 * @param v_dom Owning domain ID.
 * @param v_push_cb OCaml closure `((unit -> int) -> (int, int * string)
 * result)`.
 * @return `(rc, pool_box option)`.
 */
value cah_ocaml_thread_pool_create_external(value v_dom, value v_push_cb);

/**
 * @brief Creates an `AbstractHttpTlsKey` with an optional OCaml slot-ID
 * destructor (`abstract_http_tls_key_create`).
 * @param v_dom Owning domain ID.
 * @param v_dtor_opt `(int -> unit) option` destructor receiving integer slot
 * ID.
 * @return `(rc, tls_box option)`.
 */
value cah_ocaml_tls_key_create(value v_dom, value v_dtor_opt);

/**
 * @brief Stores an integer registry `slot_id` (`0` clears) in thread-local
 * storage (`abstract_http_tls_set`).
 * @param v_key Boxed `AbstractHttpTlsKey`.
 * @param v_slot_id Non-negative integer slot ID (`0` -> `NULL`).
 * @return Tagged C status code.
 */
value cah_ocaml_tls_set(value v_key, value v_slot_id);

/**
 * @brief Reads the integer registry `slot_id` (`0` when `NULL`) from
 * thread-local storage (`abstract_http_tls_get`).
 * @param v_key Boxed `AbstractHttpTlsKey`.
 * @return `(rc, slot_id)`.
 */
value cah_ocaml_tls_get(value v_key);

/**
 * @brief Initializes an `AbstractHttpCoroutine` running an OCaml closure
 * (`abstract_http_coroutine_init`).
 * @param v_dom Owning domain ID.
 * @param v_stack_size Stack size in bytes (`0` for default).
 * @param v_cb OCaml closure `(unit -> (int, int * string) result)`.
 * @return `(rc, coro_box option)`.
 */
value cah_ocaml_coroutine_create(value v_dom, value v_stack_size, value v_cb);

/**
 * @brief Installs or clears global OCaml `AbstractHttpCoroutineHooks`.
 * @param v_hooks_opt Optional 5-tuple of coroutine hook closures.
 * @return Tagged C status code.
 */
value cah_ocaml_coroutine_set_hooks(value v_hooks_opt);

/**
 * @brief Spawns an `AbstractHttpActor` with an integer `state_slot_id` and
 * OCaml message handler (`abstract_http_actor_spawn`).
 * @param v_dom Owning domain ID.
 * @param v_bus Boxed `AbstractHttpMessageBus`.
 * @param v_name Actor name string.
 * @param v_state_slot Integer registry slot ID stored in `actor->state`.
 * @param v_handler OCaml handler `(int -> int -> (int, int * string) result)`.
 * @return `(rc, actor_box option)`.
 */
value cah_ocaml_actor_spawn(value v_dom, value v_bus, value v_name,
                            value v_state_slot, value v_handler);

/**
 * @brief Installs or clears global OCaml `AbstractHttpActorHooks`.
 * @param v_hooks_opt Optional 7-tuple of actor hook closures.
 * @return Tagged C status code.
 */
value cah_ocaml_actor_set_hooks(value v_hooks_opt);

/**
 * @brief Installs or clears global OCaml `AbstractHttpProcessHooks`.
 * @param v_hooks_opt Optional 4-tuple of process/IPC hook closures.
 * @return Tagged C status code.
 */
value cah_ocaml_process_set_hooks(value v_hooks_opt);

/**
 * @brief Installs or clears custom OCaml `HttpRawTlsHooks` on a raw socket
 * `HttpTransportContext` (`http_raw_set_tls_hooks`).
 * @param v_raw Boxed `HttpTransportContext`.
 * @param v_hooks_opt Optional 5-tuple of TLS session hook closures.
 * @return Tagged C status code.
 */
value cah_ocaml_raw_set_tls_hooks(value v_raw, value v_hooks_opt);

/**
 * @brief Installs or clears custom OCaml `HttpRawTlsHooks` on a WebSocket
 * `HttpRequest` (`c_abstract_http_ws_set_tls_hooks`).
 * @param v_req Boxed `HttpRequest`.
 * @param v_hooks_opt Optional 5-tuple of TLS session hook closures.
 * @return Tagged C status code.
 */
value cah_ocaml_ws_set_tls_hooks(value v_req, value v_hooks_opt);

/**
 * @brief Allocates a `CmpProgressBinding` wired to optional `update_progress`
 * and `CmpFrameworkUiHookFn` OCaml closures.
 * @param v_dom Owning domain ID.
 * @param v_ui_slot Integer UI component slot ID.
 * @param v_ctx_slot Integer context slot ID.
 * @param v_update_opt Optional `(int -> float -> (int, int * string) result)`.
 * @param v_fw_opt Optional `(int -> int -> float -> (int, int * string)
 * result)`.
 * @return `(rc, cmp_box option)`.
 */
value cah_ocaml_cmp_binding_create(value v_dom, value v_ui_slot,
                                   value v_ctx_slot, value v_update_opt,
                                   value v_fw_opt);

/**
 * @brief Sets `binding->cancel_requested` on a `CmpProgressBinding`.
 * @param v_cmp Boxed `CmpProgressBinding`.
 * @param v_cancel Boolean cancel flag.
 * @return Tagged C status code.
 */
value cah_ocaml_cmp_binding_set_cancel(value v_cmp, value v_cancel);

/**
 * @brief Invokes `cmp_http_progress_adapter` directly on a
 * `CmpProgressBinding`.
 * @param v_cmp_opt Optional `cmp_box option`.
 * @param v_cur Current bytes (`int64`).
 * @param v_tot Total bytes (`int64`).
 * @return Tagged C status code.
 */
value cah_ocaml_cmp_progress_adapter(value v_cmp_opt, value v_cur, value v_tot);

/**
 * @brief Populates a `struct HttpRawTlsHooks` vtable from 5 rooted callback
 * slots.
 * @param slots Caller-owned 5-element `CahOcamlCallbackSlot` array.
 * @param v_tup 5-tuple `(open, handshake, read, write, close)` of closures.
 * @param c_hooks Output `HttpRawTlsHooks` descriptor.
 */
void cah_fill_tls_hooks(struct CahOcamlCallbackSlot *slots, value v_tup,
                        struct HttpRawTlsHooks *c_hooks);

/**
 * @brief Binds or detaches a `CmpProgressBinding` on `HttpRequest` via
 * `cmp_http_bind_request`.
 * @param v_req Boxed `HttpRequest`.
 * @param v_cmp_opt Optional `cmp_box option`.
 * @return Tagged C status code.
 */
value cah_ocaml_cmp_bind_request(value v_req, value v_cmp_opt);

#ifdef __cplusplus
}
#endif

#endif /* CAH_OCAML_CALLBACKS_H */
