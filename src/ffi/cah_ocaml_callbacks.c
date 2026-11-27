/**
 * @file cah_ocaml_callbacks.c
 * @brief Strict ISO C89 implementation of per-OS-thread OCaml 5.5 runtime lock
 * management, generational global roots, and all 18 C callback/hook
 * trampolines.
 */
#include "cah_ocaml_callbacks.h"
#include "cah_ocaml_alloc.h"

#include <stdlib.h>
#include <string.h>

#if defined(_WIN32) || defined(__WIN32__) || defined(__WINDOWS__)
#ifndef WIN32_LEAN_AND_MEAN
/** @brief Trim Win32 header surface. */
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#else
#include <pthread.h>
#endif

/** @brief Per-thread lock state: foreign unregistered C thread. */
#define CAH_LOCK_UNREGISTERED 0
/** @brief Per-thread lock state: OCaml runtime lock currently held. */
#define CAH_LOCK_HELD 1
/** @brief Per-thread lock state: OCaml runtime lock currently released. */
#define CAH_LOCK_RELEASED 2

#if defined(_WIN32) || defined(__WIN32__) || defined(__WINDOWS__)
/** @brief Win32 TLS index tracking `CAH_LOCK_*` state. */
static DWORD g_cah_lock_tls = TLS_OUT_OF_INDEXES;
/** @brief Non-zero once `g_cah_lock_tls` is allocated. */
static int g_cah_tls_ready = 0;

/**
 * @brief Ensures Win32 TLS slot is initialized.
 */
static void cah_ensure_lock_tls(void) {
  if (!g_cah_tls_ready) {
    g_cah_lock_tls = TlsAlloc();
    g_cah_tls_ready = 1;
  }
}

/**
 * @brief Reads current OS thread's `CAH_LOCK_*` state.
 * @return Integer lock state (`0`, `1`, or `2`).
 */
static int cah_get_lock_state(void) {
  cah_ensure_lock_tls();
  return (int)(size_t)TlsGetValue(g_cah_lock_tls);
}

/**
 * @brief Writes current OS thread's `CAH_LOCK_*` state.
 * @param st New integer lock state.
 */
static void cah_set_lock_state(int st) {
  cah_ensure_lock_tls();
  (void)TlsSetValue(g_cah_lock_tls, (LPVOID)(size_t)st);
}

/**
 * @brief Marks the current OS thread as foreign-registered for cleanup.
 */
static void cah_mark_foreign_registered(void) {}
#else
/** @brief POSIX once-control initializing thread-local keys. */
static pthread_once_t g_cah_tls_once = PTHREAD_ONCE_INIT;
/** @brief POSIX TLS key storing `CAH_LOCK_*` state. */
static pthread_key_t g_cah_lock_key;
/** @brief POSIX TLS key unregistering foreign C threads on `pthread_exit`. */
static pthread_key_t g_cah_foreign_key;

/**
 * @brief Unregisters a C-created POSIX worker thread from the OCaml 5.5 runtime
 * when that thread exits (invoked without holding the domain lock).
 * @param marker Non-null marker pointer set on registration.
 */
static void cah_foreign_thread_dtor(void *marker) {
  if (marker != NULL) {
    (void)caml_c_thread_unregister();
  }
}

/**
 * @brief One-time initializer for `g_cah_lock_key` and `g_cah_foreign_key`.
 */
static void cah_init_tls_keys(void) {
  (void)pthread_key_create(&g_cah_lock_key, NULL);
  (void)pthread_key_create(&g_cah_foreign_key, cah_foreign_thread_dtor);
}

/**
 * @brief Reads current POSIX thread's `CAH_LOCK_*` state.
 * @return Integer lock state (`0`, `1`, or `2`).
 */
static int cah_get_lock_state(void) {
  (void)pthread_once(&g_cah_tls_once, cah_init_tls_keys);
  return (int)(size_t)pthread_getspecific(g_cah_lock_key);
}

/**
 * @brief Writes current POSIX thread's `CAH_LOCK_*` state.
 * @param st New integer lock state.
 */
static void cah_set_lock_state(int st) {
  (void)pthread_once(&g_cah_tls_once, cah_init_tls_keys);
  (void)pthread_setspecific(g_cah_lock_key, (const void *)(size_t)st);
}

/**
 * @brief Marks the current POSIX thread so `cah_foreign_thread_dtor` runs on
 * thread termination.
 */
static void cah_mark_foreign_registered(void) {
  (void)pthread_once(&g_cah_tls_once, cah_init_tls_keys);
  (void)pthread_setspecific(g_cah_foreign_key, (const void *)(size_t)1u);
}
#endif

void cah_runtime_mark_held(void) { cah_set_lock_state(CAH_LOCK_HELD); }

void cah_runtime_release(void) {
  cah_set_lock_state(CAH_LOCK_RELEASED);
  caml_release_runtime_system();
}

void cah_runtime_acquire(void) {
  caml_acquire_runtime_system();
  cah_set_lock_state(CAH_LOCK_HELD);
}

/**
 * @brief Enters the OCaml 5.5 runtime safely from any C callback thread.
 * @param out_prev Output receiving previous `CAH_LOCK_*` state for `leave`.
 * @return `1` when runtime lock is held and ready, `0` if registration failed.
 */
static int cah_cb_enter_ocaml(int *out_prev) {
  int st = cah_get_lock_state();
  if (st == CAH_LOCK_HELD) {
    *out_prev = CAH_LOCK_HELD;
    return 1;
  }
  if (st == CAH_LOCK_UNREGISTERED) {
#ifdef CAH_OCAML_TEST_FAULT_INJECT
    if (cah_ocaml_test_get_thread_reg_fail()) {
      return 0;
    }
#endif
    if (caml_c_thread_register() == 0) {
      return 0;
    }
    cah_mark_foreign_registered();
  }
  caml_acquire_runtime_system();
  cah_set_lock_state(CAH_LOCK_HELD);
  *out_prev = CAH_LOCK_RELEASED;
  return 1;
}

/**
 * @brief Restores the OCaml 5.5 runtime lock state captured by
 * `cah_cb_enter_ocaml`.
 * @param prev_state Previous lock state (`CAH_LOCK_HELD` or
 * `CAH_LOCK_RELEASED`).
 */
static void cah_cb_leave_ocaml(int prev_state) {
  if (prev_state == CAH_LOCK_RELEASED) {
    cah_set_lock_state(CAH_LOCK_RELEASED);
    caml_release_runtime_system();
  }
}

/**
 * @brief Copies a bounded diagnostic string into `dst`.
 * @param dst Destination fixed char array.
 * @param cap Capacity of `dst` including NUL.
 * @param src Source NUL-terminated string.
 */
static void cah_copy_bounded(char *dst, size_t cap, const char *src) {
  size_t len = strlen(src);
  if (len >= cap) {
    len = cap - 1u;
  }
  memcpy(dst, src, len);
  dst[len] = '\0';
}

void cah_cb_slot_init(struct CahOcamlCallbackSlot *slot, value v_closure,
                      const char *name) {
  cah_cb_slot_clear(slot);
  slot->closure = v_closure;
  caml_register_generational_global_root(&slot->closure);
  slot->has_root = 1;
  slot->aborted = 0;
  slot->abort_rc = 0;
  cah_copy_bounded(slot->callback_name, sizeof(slot->callback_name), name);
  slot->error_detail[0] = '\0';
}

void cah_cb_slot_clear(struct CahOcamlCallbackSlot *slot) {
  if (slot->has_root) {
    caml_remove_generational_global_root(&slot->closure);
    slot->closure = Val_unit;
    slot->has_root = 0;
  }
  slot->aborted = 0;
  slot->abort_rc = 0;
  slot->callback_name[0] = '\0';
  slot->error_detail[0] = '\0';
}

/**
 * @brief Inspects a `caml_callback*_exn` return value of shape
 * `('ok, int * string) result`, trapping both `Is_exception_result` and
 * `Result.Error (c_rc, msg)`.
 * @param slot Callback slot recording structured failure diagnostics.
 * @param v_res Encoded OCaml result or exception value.
 * @param out_ok Output pointer receiving `Field(v_res, 0)` on `Ok`.
 * @return `C_ABSTRACT_HTTP_SUCCESS` on `Ok`, else non-zero C error code.
 */
static c_abstract_http_error_t
cah_cb_eval_result(struct CahOcamlCallbackSlot *slot, value v_res,
                   value *out_ok) {
  if (Is_exception_result(v_res)) {
    slot->aborted = 1;
    slot->abort_rc = (int)C_ABSTRACT_HTTP_ERR_CANCELED;
    cah_copy_bounded(slot->error_detail, sizeof(slot->error_detail),
                     "uncaught OCaml exception in C callback");
    return C_ABSTRACT_HTTP_ERR_CANCELED;
  }
  if (Tag_val(v_res) == 1) {
    value v_err_pair = Field(v_res, 0);
    int rc = Int_val(Field(v_err_pair, 0));
    const char *msg = String_val(Field(v_err_pair, 1));
    if (rc == 0) {
      rc = (int)C_ABSTRACT_HTTP_ERR_CANCELED;
    }
    slot->aborted = 1;
    slot->abort_rc = rc;
    cah_copy_bounded(slot->error_detail, sizeof(slot->error_detail), msg);
    return (c_abstract_http_error_t)rc;
  }
  *out_ok = Field(v_res, 0);
  return C_ABSTRACT_HTTP_SUCCESS;
}

/**
 * @brief Extracts `Some (callback_name, error_detail)` from the first aborted
 * slot in `slots[0..count-1]`, resetting `aborted`.
 * @param slots Array of `CahOcamlCallbackSlot`.
 * @param count Number of slots.
 * @return `None` or `Some (name, detail)`.
 */
static value cah_take_first_slot_error(struct CahOcamlCallbackSlot *slots,
                                       size_t count) {
  CAMLparam0();
  CAMLlocal2(v_pair, v_tmp);
  size_t i;
  for (i = 0u; i < count; i++) {
    if (slots[i].aborted) {
      slots[i].aborted = 0;
      v_pair = caml_alloc_small(2, 0);
      Field(v_pair, 0) = Val_unit;
      Field(v_pair, 1) = Val_unit;
      v_tmp = caml_copy_string(slots[i].callback_name);
      Store_field(v_pair, 0, v_tmp);
      v_tmp = caml_copy_string(slots[i].error_detail);
      Store_field(v_pair, 1, v_tmp);
      CAMLreturn(cah_alloc_some(v_pair));
    }
  }
  CAMLreturn(Val_int(0));
}

/* =========================================================================
 * 1-3 & 18b: Request Streaming Callbacks + WebSocket TLS Hooks Bundle
 * ========================================================================= */

/**
 * @brief Auxiliary callback bundle attached to `CAH_HDL_REQUEST` handles.
 */
struct CahRequestAux {
  struct CahOcamlCallbackSlot on_chunk;     /**< `http_on_chunk_fn` slot. */
  struct CahOcamlCallbackSlot read_chunk;   /**< `http_read_chunk_fn` slot. */
  struct CahOcamlCallbackSlot on_progress;  /**< `http_on_progress_fn` slot. */
  struct CahOcamlCallbackSlot ws_slots[3];  /**< Async WS message/err/close. */
  struct CahOcamlCallbackSlot sse_slots[3]; /**< Async SSE evt/err/close. */
  struct CahOcamlCallbackSlot tls_slots[5]; /**< Custom `wss://` TLS hooks. */
};

/**
 * @brief Frees a `CahRequestAux` bundle and unregisters all active roots.
 * @param ptr Pointer to `struct CahRequestAux`.
 */
static void cah_request_aux_free(void *ptr) {
  struct CahRequestAux *aux = (struct CahRequestAux *)ptr;
  size_t i;
  cah_cb_slot_clear(&aux->on_chunk);
  cah_cb_slot_clear(&aux->read_chunk);
  cah_cb_slot_clear(&aux->on_progress);
  for (i = 0u; i < 3u; i++) {
    cah_cb_slot_clear(&aux->ws_slots[i]);
    cah_cb_slot_clear(&aux->sse_slots[i]);
  }
  for (i = 0u; i < 5u; i++) {
    cah_cb_slot_clear(&aux->tls_slots[i]);
  }
  CAH_OCAML_FREE(aux);
}

/**
 * @brief Returns or lazily allocates `CahRequestAux` on `v_req`.
 * @param v_req Boxed `HttpRequest`.
 * @return Pointer to `CahRequestAux`, or `NULL` on OOM.
 */
static struct CahRequestAux *cah_ensure_request_aux(value v_req) {
  struct CahRequestAux *aux = (struct CahRequestAux *)cah_box_get_aux(v_req);
  if (aux == NULL) {
    aux = (struct CahRequestAux *)CAH_OCAML_CALLOC(
        1u, sizeof(struct CahRequestAux));
    if (aux != NULL) {
      cah_box_set_aux(v_req, aux, cah_request_aux_free);
    }
  }
  return aux;
}

/**
 * @brief Trampoline for `http_on_chunk_fn`.
 * @param user_data Pointer to `struct CahOcamlCallbackSlot`.
 * @param chunk Received byte chunk.
 * @param len Byte length of `chunk`.
 * @return `0` to continue or error code to abort.
 */
static c_abstract_http_error_t
cah_tramp_on_chunk(void *user_data, const void *chunk, size_t len) {
  struct CahOcamlCallbackSlot *slot = (struct CahOcamlCallbackSlot *)user_data;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal2(v_bytes, v_res);
    value v_ok = Val_unit;
    v_bytes = caml_alloc_string(len);
    if (len > 0u) {
      memcpy(Bytes_val(v_bytes), chunk, len);
    }
    v_res = caml_callback_exn(slot->closure, v_bytes);
    rc = cah_cb_eval_result(slot, v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Trampoline for `http_read_chunk_fn`.
 * @param user_data Pointer to `struct CahOcamlCallbackSlot`.
 * @param buf Destination upload buffer.
 * @param buf_len Maximum byte capacity of `buf`.
 * @param out_len Output pointer receiving bytes written (`0` = EOF).
 * @return `0` on success or error code to abort.
 */
static c_abstract_http_error_t cah_tramp_read_chunk(void *user_data, void *buf,
                                                    size_t buf_len,
                                                    size_t *out_len) {
  struct CahOcamlCallbackSlot *slot = (struct CahOcamlCallbackSlot *)user_data;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal2(v_bytes, v_res);
    value v_ok = Val_int(0);
    v_bytes = caml_alloc_string(buf_len);
    v_res = caml_callback2_exn(slot->closure, v_bytes, Val_int((int)buf_len));
    rc = cah_cb_eval_result(slot, v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      int n = Int_val(v_ok);
      if (n < 0 || (size_t)n > buf_len) {
        slot->aborted = 1;
        slot->abort_rc = (int)C_ABSTRACT_HTTP_ERR_INVAL;
        cah_copy_bounded(slot->error_detail, sizeof(slot->error_detail),
                         "read_chunk returned out-of-range byte count");
        rc = C_ABSTRACT_HTTP_ERR_INVAL;
      } else {
        if (n > 0) {
          memcpy(buf, Bytes_val(v_bytes), (size_t)n);
        }
        *out_len = (size_t)n;
      }
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Trampoline for `http_on_progress_fn` and `http_multi_progress_cb`.
 * @param current_bytes Bytes transferred so far.
 * @param total_bytes Expected total bytes (`0` if unknown).
 * @param user_data Pointer to `struct CahOcamlCallbackSlot`.
 * @return `0` to continue or error code to abort.
 */
static c_abstract_http_error_t
cah_tramp_progress(size_t current_bytes, size_t total_bytes, void *user_data) {
  struct CahOcamlCallbackSlot *slot = (struct CahOcamlCallbackSlot *)user_data;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal3(v_cur, v_tot, v_res);
    value v_ok = Val_unit;
    v_cur = caml_copy_int64((int64_t)current_bytes);
    v_tot = caml_copy_int64((int64_t)total_bytes);
    v_res = caml_callback2_exn(slot->closure, v_cur, v_tot);
    rc = cah_cb_eval_result(slot, v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

value cah_ocaml_request_set_on_chunk(value v_req, value v_cb_opt) {
  void *rp = NULL;
  struct HttpRequest *req;
  struct CahRequestAux *aux;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  cah_runtime_mark_held();
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  req = (struct HttpRequest *)rp;
  if (Is_long(v_cb_opt)) {
    aux = (struct CahRequestAux *)cah_box_get_aux(v_req);
    if (aux != NULL) {
      cah_cb_slot_clear(&aux->on_chunk);
    }
    req->on_chunk = NULL;
    req->on_chunk_user_data = NULL;
    return Val_int(0);
  }
  aux = cah_ensure_request_aux(v_req);
  if (aux == NULL) {
    return Val_int((int)C_ABSTRACT_HTTP_ERR_NOMEM);
  }
  cah_cb_slot_init(&aux->on_chunk, Field(v_cb_opt, 0), "on_chunk");
  req->on_chunk = cah_tramp_on_chunk;
  req->on_chunk_user_data = &aux->on_chunk;
  return Val_int(0);
}

value cah_ocaml_request_set_read_chunk(value v_req, value v_expected_len,
                                       value v_cb_opt) {
  void *rp = NULL;
  struct HttpRequest *req;
  struct CahRequestAux *aux;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  cah_runtime_mark_held();
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  req = (struct HttpRequest *)rp;
  if (Is_long(v_cb_opt)) {
    aux = (struct CahRequestAux *)cah_box_get_aux(v_req);
    if (aux != NULL) {
      cah_cb_slot_clear(&aux->read_chunk);
    }
    req->read_chunk = NULL;
    req->read_chunk_user_data = NULL;
    req->expected_body_len = 0u;
    return Val_int(0);
  }
  aux = cah_ensure_request_aux(v_req);
  if (aux == NULL) {
    return Val_int((int)C_ABSTRACT_HTTP_ERR_NOMEM);
  }
  cah_cb_slot_init(&aux->read_chunk, Field(v_cb_opt, 0), "read_chunk");
  req->read_chunk = cah_tramp_read_chunk;
  req->read_chunk_user_data = &aux->read_chunk;
  req->expected_body_len = (size_t)Int_val(v_expected_len);
  return Val_int(0);
}

value cah_ocaml_request_set_on_progress(value v_req, value v_cb_opt) {
  void *rp = NULL;
  struct HttpRequest *req;
  struct CahRequestAux *aux;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  cah_runtime_mark_held();
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  req = (struct HttpRequest *)rp;
  if (Is_long(v_cb_opt)) {
    aux = (struct CahRequestAux *)cah_box_get_aux(v_req);
    if (aux != NULL) {
      cah_cb_slot_clear(&aux->on_progress);
    }
    req->on_progress = NULL;
    req->on_progress_user_data = NULL;
    return Val_int(0);
  }
  aux = cah_ensure_request_aux(v_req);
  if (aux == NULL) {
    return Val_int((int)C_ABSTRACT_HTTP_ERR_NOMEM);
  }
  cah_cb_slot_init(&aux->on_progress, Field(v_cb_opt, 0), "on_progress");
  req->on_progress = cah_tramp_progress;
  req->on_progress_user_data = &aux->on_progress;
  return Val_int(0);
}

value cah_ocaml_request_take_cb_error(value v_req) {
  CAMLparam1(v_req);
  struct CahRequestAux *aux = (struct CahRequestAux *)cah_box_get_aux(v_req);
  struct CahOcamlCallbackSlot *all_slots[14];
  size_t i;
  if (aux == NULL) {
    CAMLreturn(Val_int(0));
  }
  all_slots[0] = &aux->on_chunk;
  all_slots[1] = &aux->read_chunk;
  all_slots[2] = &aux->on_progress;
  for (i = 0u; i < 3u; i++) {
    all_slots[3u + i] = &aux->ws_slots[i];
    all_slots[6u + i] = &aux->sse_slots[i];
  }
  for (i = 0u; i < 5u; i++) {
    all_slots[9u + i] = &aux->tls_slots[i];
  }
  for (i = 0u; i < 14u; i++) {
    if (all_slots[i]->aborted) {
      CAMLreturn(cah_take_first_slot_error(all_slots[i], 1u));
    }
  }
  CAMLreturn(Val_int(0));
}

/* =========================================================================
 * 4: Multi-Request Progress Trampoline (`http_client_send_multi`)
 * ========================================================================= */

value cah_ocaml_client_send_multi(value v_dom, value v_cli, value v_reqs,
                                  value v_prog_opt, value v_fail_fast) {
  CAMLparam5(v_dom, v_cli, v_reqs, v_prog_opt, v_fail_fast);
  CAMLlocal4(v_arr, v_fbox, v_err_opt, v_out);
  void *cli_ptr = NULL;
  size_t n = (size_t)CAH_WOSIZE_VAL(v_reqs);
  struct HttpRequest **req_ptrs = NULL;
  struct HttpFuture **futs = NULL;
  struct CahOcamlCallbackSlot prog_slot;
  http_multi_progress_cb cb_fn = NULL;
  void *cb_ud = NULL;
  size_t i;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cli, CAH_HDL_CLIENT, &cli_ptr);
  cah_runtime_mark_held();
  memset(&prog_slot, 0, sizeof(prog_slot));
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  if (n == 0u) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_INVAL, Val_unit));
  }
  req_ptrs =
      (struct HttpRequest **)CAH_OCAML_CALLOC(n, sizeof(struct HttpRequest *));
  if (req_ptrs == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  futs = (struct HttpFuture **)CAH_OCAML_CALLOC(n, sizeof(struct HttpFuture *));
  if (futs == NULL) {
    CAH_OCAML_FREE(req_ptrs);
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  for (i = 0u; i < n; i++) {
    void *rp = NULL;
    rc = cah_box_unwrap(Field(v_reqs, i), CAH_HDL_REQUEST, &rp);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      req_ptrs[i] = (struct HttpRequest *)rp;
      futs[i] =
          (struct HttpFuture *)CAH_OCAML_CALLOC(1u, sizeof(struct HttpFuture));
      if (futs[i] == NULL) {
        rc = C_ABSTRACT_HTTP_ERR_NOMEM;
      } else {
        (void)http_future_init(futs[i]);
      }
    }
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      size_t j;
      for (j = 0u; j <= i; j++) {
        if (futs[j] != NULL) {
          (void)http_future_free(futs[j]);
          CAH_OCAML_FREE(futs[j]);
        }
      }
      CAH_OCAML_FREE(futs);
      CAH_OCAML_FREE(req_ptrs);
      CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
    }
  }
  if (!Is_long(v_prog_opt)) {
    cah_cb_slot_init(&prog_slot, Field(v_prog_opt, 0), "multi_on_progress");
    cb_fn = cah_tramp_progress;
    cb_ud = &prog_slot;
  }
  cah_runtime_release();
  rc = http_client_send_multi((struct HttpClient *)cli_ptr,
                              (struct HttpRequest *const *)req_ptrs, n, futs,
                              cb_fn, cb_ud, Bool_val(v_fail_fast));
  cah_runtime_acquire();
  CAH_OCAML_FREE(req_ptrs);
  v_err_opt = cah_take_first_slot_error(&prog_slot, 1u);
  cah_cb_slot_clear(&prog_slot);
  if (rc != C_ABSTRACT_HTTP_SUCCESS && Is_long(v_err_opt)) {
    for (i = 0u; i < n; i++) {
      if (futs[i]->response != NULL) {
        (void)http_response_free(futs[i]->response);
        free(futs[i]->response);
        futs[i]->response = NULL;
      }
      (void)http_future_free(futs[i]);
      CAH_OCAML_FREE(futs[i]);
    }
    CAH_OCAML_FREE(futs);
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  v_arr = caml_alloc((mlsize_t)n, 0);
  for (i = 0u; i < n; i++) {
    v_fbox = cah_box_alloc_handle(CAH_HDL_FUTURE, Int_val(v_dom), futs[i], 1,
                                  NULL, NULL);
    Store_field(v_arr, i, v_fbox);
  }
  CAH_OCAML_FREE(futs);
  v_out = caml_alloc_small(2, 0);
  Field(v_out, 0) = v_arr;
  Field(v_out, 1) = v_err_opt;
  CAMLreturn(cah_pair_rc_val((int)rc, cah_alloc_some(v_out)));
}

/* =========================================================================
 * 5-10: WebSocket (`on_message`, `on_error`, `on_close`) &
 *       SSE (`on_event`, `on_error`, `on_close`) Trampolines
 * ========================================================================= */

/**
 * @brief Trampoline for `c_abstract_http_ws_on_message`.
 * @param ev Parsed WebSocket frame event.
 * @param user_data Pointer to `struct CahOcamlCallbackSlot[3]`.
 * @return `0` on success or error code.
 */
static c_abstract_http_error_t
cah_tramp_ws_msg(const struct c_abstract_http_ws_event *ev, void *user_data) {
  struct CahOcamlCallbackSlot *slots = (struct CahOcamlCallbackSlot *)user_data;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal2(v_bytes, v_res);
    value v_ok = Val_unit;
    v_bytes = caml_alloc_string(ev->payload_len);
    if (ev->payload != NULL && ev->payload_len > 0u) {
      memcpy(Bytes_val(v_bytes), ev->payload, ev->payload_len);
    }
    v_res = caml_callback3_exn(slots[0].closure, Val_int((int)ev->opcode),
                               v_bytes, Val_bool(ev->is_fin != 0));
    rc = cah_cb_eval_result(&slots[0], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Trampoline for `c_abstract_http_ws_on_error` and
 * `c_abstract_http_sse_on_error`.
 * @param error_code C error code reported by stream.
 * @param user_data Pointer to `struct CahOcamlCallbackSlot[3]`.
 * @return `0` on success or error code.
 */
static c_abstract_http_error_t cah_tramp_stream_err(int error_code,
                                                    void *user_data) {
  struct CahOcamlCallbackSlot *slots = (struct CahOcamlCallbackSlot *)user_data;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_unit;
    v_res = caml_callback_exn(slots[1].closure, Val_int(error_code));
    rc = cah_cb_eval_result(&slots[1], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Trampoline for `c_abstract_http_ws_on_close`.
 * @param status_code RFC 6455 close status code.
 * @param user_data Pointer to `struct CahOcamlCallbackSlot[3]`.
 * @return `0` on success or error code.
 */
static c_abstract_http_error_t cah_tramp_ws_close(int status_code,
                                                  void *user_data) {
  struct CahOcamlCallbackSlot *slots = (struct CahOcamlCallbackSlot *)user_data;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_unit;
    v_res = caml_callback_exn(slots[2].closure, Val_int(status_code));
    rc = cah_cb_eval_result(&slots[2], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

value cah_ocaml_ws_sync_read_loop(value v_cli, value v_req, value v_on_msg,
                                  value v_on_err, value v_on_close,
                                  value v_flag_opt) {
  CAMLparam5(v_cli, v_req, v_on_msg, v_on_err, v_on_close);
  CAMLxparam1(v_flag_opt);
  CAMLlocal1(v_cb_err);
  void *cp = NULL;
  void *rp = NULL;
  volatile int *exit_flag = NULL;
  struct CahOcamlCallbackSlot slots[3];
  c_abstract_http_error_t rc = cah_box_unwrap(v_cli, CAH_HDL_CLIENT, &cp);
  cah_runtime_mark_held();
  memset(slots, 0, sizeof(slots));
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS && !Is_long(v_flag_opt)) {
    void *fp = NULL;
    rc = cah_box_unwrap(Field(v_flag_opt, 0), CAH_HDL_CANCEL_FLAG, &fp);
    exit_flag = (volatile int *)fp;
  }
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  cah_cb_slot_init(&slots[0], v_on_msg, "ws_on_message");
  cah_cb_slot_init(&slots[1], v_on_err, "ws_on_error");
  cah_cb_slot_init(&slots[2], v_on_close, "ws_on_close");
  cah_runtime_release();
  rc = c_abstract_http_ws_sync_read_loop(
      (struct HttpClient *)cp, (struct HttpRequest *)rp, cah_tramp_ws_msg,
      cah_tramp_stream_err, cah_tramp_ws_close, slots, exit_flag);
  cah_runtime_acquire();
  v_cb_err = cah_take_first_slot_error(slots, 3u);
  cah_cb_slot_clear(&slots[0]);
  cah_cb_slot_clear(&slots[1]);
  cah_cb_slot_clear(&slots[2]);
  CAMLreturn(cah_pair_rc_val((int)rc, v_cb_err));
}

value cah_ocaml_ws_sync_read_loop_bc(value *argv, int argn) {
  (void)argn;
  return cah_ocaml_ws_sync_read_loop(argv[0], argv[1], argv[2], argv[3],
                                     argv[4], argv[5]);
}

value cah_ocaml_ws_async_setup(value v_cli, value v_req, value v_on_msg,
                               value v_on_err, value v_on_close,
                               value v_is_connect) {
  void *cp = NULL;
  void *rp = NULL;
  struct CahRequestAux *aux;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cli, CAH_HDL_CLIENT, &cp);
  cah_runtime_mark_held();
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  }
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  aux = cah_ensure_request_aux(v_req);
  if (aux == NULL) {
    return Val_int((int)C_ABSTRACT_HTTP_ERR_NOMEM);
  }
  cah_cb_slot_init(&aux->ws_slots[0], v_on_msg, "ws_on_message");
  cah_cb_slot_init(&aux->ws_slots[1], v_on_err, "ws_on_error");
  cah_cb_slot_init(&aux->ws_slots[2], v_on_close, "ws_on_close");
  cah_runtime_release();
  if (Bool_val(v_is_connect)) {
    rc = c_abstract_http_ws_async_connect(
        (struct HttpClient *)cp, (struct HttpRequest *)rp, cah_tramp_ws_msg,
        cah_tramp_stream_err, cah_tramp_ws_close, aux->ws_slots);
  } else {
    rc = c_abstract_http_ws_async_register(
        (struct HttpClient *)cp, (struct HttpRequest *)rp, cah_tramp_ws_msg,
        cah_tramp_stream_err, cah_tramp_ws_close, aux->ws_slots);
  }
  cah_runtime_acquire();
  return Val_int((int)rc);
}

value cah_ocaml_ws_async_setup_bc(value *argv, int argn) {
  (void)argn;
  return cah_ocaml_ws_async_setup(argv[0], argv[1], argv[2], argv[3], argv[4],
                                  argv[5]);
}

/**
 * @brief Trampoline for `c_abstract_http_sse_on_event`.
 * @param ev Parsed SSE event record.
 * @param user_data Pointer to `struct CahOcamlCallbackSlot[3]`.
 * @return `0` on success or error code.
 */
static c_abstract_http_error_t
cah_tramp_sse_evt(const struct c_abstract_http_sse_event *ev, void *user_data) {
  struct CahOcamlCallbackSlot *slots = (struct CahOcamlCallbackSlot *)user_data;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal4(v_id_opt, v_ev_type, v_data, v_res);
    value v_ok = Val_unit;
    if (ev->id != NULL) {
      v_data = caml_copy_string(ev->id);
      v_id_opt = cah_alloc_some(v_data);
    } else {
      v_id_opt = Val_int(0);
    }
    v_ev_type = caml_copy_string(ev->event != NULL ? ev->event : "message");
    if (ev->data != NULL && ev->data_len > 0u) {
      v_data = caml_alloc_initialized_string(ev->data_len, ev->data);
    } else {
      v_data = caml_alloc_string(0);
    }
    v_res = caml_callback3_exn(slots[0].closure, v_id_opt, v_ev_type, v_data);
    rc = cah_cb_eval_result(&slots[0], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Trampoline for `c_abstract_http_sse_on_close`.
 * @param user_data Pointer to `struct CahOcamlCallbackSlot[3]`.
 * @return `0` on success or error code.
 */
static c_abstract_http_error_t cah_tramp_sse_close(void *user_data) {
  struct CahOcamlCallbackSlot *slots = (struct CahOcamlCallbackSlot *)user_data;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_unit;
    v_res = caml_callback_exn(slots[2].closure, Val_unit);
    rc = cah_cb_eval_result(&slots[2], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

value cah_ocaml_sse_sync_read_loop(value v_cli, value v_req, value v_on_evt,
                                   value v_on_err, value v_on_close,
                                   value v_flag_opt) {
  CAMLparam5(v_cli, v_req, v_on_evt, v_on_err, v_on_close);
  CAMLxparam1(v_flag_opt);
  CAMLlocal1(v_cb_err);
  void *cp = NULL;
  void *rp = NULL;
  volatile int *exit_flag = NULL;
  struct CahOcamlCallbackSlot slots[3];
  c_abstract_http_error_t rc = cah_box_unwrap(v_cli, CAH_HDL_CLIENT, &cp);
  cah_runtime_mark_held();
  memset(slots, 0, sizeof(slots));
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS && !Is_long(v_flag_opt)) {
    void *fp = NULL;
    rc = cah_box_unwrap(Field(v_flag_opt, 0), CAH_HDL_CANCEL_FLAG, &fp);
    exit_flag = (volatile int *)fp;
  }
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  cah_cb_slot_init(&slots[0], v_on_evt, "sse_on_event");
  cah_cb_slot_init(&slots[1], v_on_err, "sse_on_error");
  cah_cb_slot_init(&slots[2], v_on_close, "sse_on_close");
  cah_runtime_release();
  rc = c_abstract_http_sse_sync_read_loop(
      (struct HttpClient *)cp, (struct HttpRequest *)rp, cah_tramp_sse_evt,
      cah_tramp_stream_err, cah_tramp_sse_close, slots, exit_flag);
  cah_runtime_acquire();
  v_cb_err = cah_take_first_slot_error(slots, 3u);
  cah_cb_slot_clear(&slots[0]);
  cah_cb_slot_clear(&slots[1]);
  cah_cb_slot_clear(&slots[2]);
  CAMLreturn(cah_pair_rc_val((int)rc, v_cb_err));
}

value cah_ocaml_sse_sync_read_loop_bc(value *argv, int argn) {
  (void)argn;
  return cah_ocaml_sse_sync_read_loop(argv[0], argv[1], argv[2], argv[3],
                                      argv[4], argv[5]);
}

value cah_ocaml_sse_async_register(value v_cli, value v_req, value v_on_evt,
                                   value v_on_err, value v_on_close) {
  void *cp = NULL;
  void *rp = NULL;
  struct CahRequestAux *aux;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cli, CAH_HDL_CLIENT, &cp);
  cah_runtime_mark_held();
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  }
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  aux = cah_ensure_request_aux(v_req);
  if (aux == NULL) {
    return Val_int((int)C_ABSTRACT_HTTP_ERR_NOMEM);
  }
  cah_cb_slot_init(&aux->sse_slots[0], v_on_evt, "sse_on_event");
  cah_cb_slot_init(&aux->sse_slots[1], v_on_err, "sse_on_error");
  cah_cb_slot_init(&aux->sse_slots[2], v_on_close, "sse_on_close");
  cah_runtime_release();
  rc = c_abstract_http_sse_async_register(
      (struct HttpClient *)cp, (struct HttpRequest *)rp, cah_tramp_sse_evt,
      cah_tramp_stream_err, cah_tramp_sse_close, aux->sse_slots);
  cah_runtime_acquire();
  return Val_int((int)rc);
}

/* =========================================================================
 * 11-13: EventLoop (`http_loop_cb`, `http_timer_cb`, `HttpLoopHooks`)
 * ========================================================================= */

/**
 * @brief Linked callback node owned by a `ModalityEventLoop`'s `aux_root`.
 */
struct CahLoopCbNode {
  struct CahOcamlCallbackSlot slot; /**< Rooted OCaml closure. */
  struct CahLoopCbNode *next;       /**< Next node in loop-owned list. */
};

/**
 * @brief Auxiliary state attached to `CAH_HDL_EVENT_LOOP` handles.
 */
struct CahLoopAux {
  struct CahLoopCbNode *nodes;          /**< Owned fd/timer callback nodes. */
  struct CahOcamlCallbackSlot hooks[6]; /**< Optional external reactor hooks. */
};

/**
 * @brief Releases all callback nodes and external hook roots on loop close.
 * @param ptr Pointer to `struct CahLoopAux`.
 */
static void cah_loop_aux_free(void *ptr) {
  struct CahLoopAux *aux = (struct CahLoopAux *)ptr;
  struct CahLoopCbNode *cur = aux->nodes;
  size_t i;
  while (cur != NULL) {
    struct CahLoopCbNode *nxt = cur->next;
    cah_cb_slot_clear(&cur->slot);
    CAH_OCAML_FREE(cur);
    cur = nxt;
  }
  for (i = 0u; i < 6u; i++) {
    cah_cb_slot_clear(&aux->hooks[i]);
  }
  CAH_OCAML_FREE(aux);
}

/**
 * @brief Returns or allocates `CahLoopAux` on `v_loop`.
 * @param v_loop Boxed `ModalityEventLoop`.
 * @return Pointer to `CahLoopAux`, or `NULL` on OOM.
 */
static struct CahLoopAux *cah_ensure_loop_aux(value v_loop) {
  struct CahLoopAux *aux = (struct CahLoopAux *)cah_box_get_aux(v_loop);
  if (aux == NULL) {
    aux = (struct CahLoopAux *)CAH_OCAML_CALLOC(1u, sizeof(struct CahLoopAux));
    if (aux != NULL) {
      cah_box_set_aux(v_loop, aux, cah_loop_aux_free);
    }
  }
  return aux;
}

/**
 * @brief Trampoline for `http_loop_cb`.
 * @param loop Active event loop pointer.
 * @param fd Ready file descriptor.
 * @param events Triggered event bitmask.
 * @param user_data Pointer to `struct CahOcamlCallbackSlot`.
 * @return `0` on success or error code.
 */
static c_abstract_http_error_t cah_tramp_loop_fd(struct ModalityEventLoop *loop,
                                                 int fd, int events,
                                                 void *user_data) {
  struct CahOcamlCallbackSlot *slot = (struct CahOcamlCallbackSlot *)user_data;
  int prev = 0;
  c_abstract_http_error_t rc;
  (void)loop;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_unit;
    v_res = caml_callback2_exn(slot->closure, Val_int(fd), Val_int(events));
    rc = cah_cb_eval_result(slot, v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Trampoline for `http_timer_cb`.
 * @param loop Active event loop pointer.
 * @param timer_id Fired timer ID.
 * @param user_data Pointer to `struct CahOcamlCallbackSlot`.
 * @return `0` on success or error code.
 */
static c_abstract_http_error_t
cah_tramp_loop_timer(struct ModalityEventLoop *loop, int timer_id,
                     void *user_data) {
  struct CahOcamlCallbackSlot *slot = (struct CahOcamlCallbackSlot *)user_data;
  int prev = 0;
  c_abstract_http_error_t rc;
  (void)loop;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_unit;
    v_res = caml_callback_exn(slot->closure, Val_int(timer_id));
    rc = cah_cb_eval_result(slot, v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

value cah_ocaml_loop_add_fd(value v_loop, value v_fd, value v_events,
                            value v_cb) {
  void *lp = NULL;
  struct CahLoopAux *aux;
  struct CahLoopCbNode *node;
  c_abstract_http_error_t rc = cah_box_unwrap(v_loop, CAH_HDL_EVENT_LOOP, &lp);
  cah_runtime_mark_held();
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  aux = cah_ensure_loop_aux(v_loop);
  if (aux == NULL) {
    return Val_int((int)C_ABSTRACT_HTTP_ERR_NOMEM);
  }
  node = (struct CahLoopCbNode *)CAH_OCAML_CALLOC(1u,
                                                  sizeof(struct CahLoopCbNode));
  if (node == NULL) {
    return Val_int((int)C_ABSTRACT_HTTP_ERR_NOMEM);
  }
  cah_cb_slot_init(&node->slot, v_cb, "loop_fd_cb");
  node->next = aux->nodes;
  aux->nodes = node;
  rc = http_loop_add_fd((struct ModalityEventLoop *)lp, Int_val(v_fd),
                        Int_val(v_events), cah_tramp_loop_fd, &node->slot);
  return Val_int((int)rc);
}

value cah_ocaml_loop_add_timer(value v_loop, value v_timeout_ms, value v_cb) {
  CAMLparam3(v_loop, v_timeout_ms, v_cb);
  void *lp = NULL;
  struct CahLoopAux *aux;
  struct CahLoopCbNode *node;
  int out_id = 0;
  c_abstract_http_error_t rc = cah_box_unwrap(v_loop, CAH_HDL_EVENT_LOOP, &lp);
  cah_runtime_mark_held();
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  aux = cah_ensure_loop_aux(v_loop);
  if (aux == NULL) {
    CAMLreturn(cah_pair_rc_val((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_int(0)));
  }
  node = (struct CahLoopCbNode *)CAH_OCAML_CALLOC(1u,
                                                  sizeof(struct CahLoopCbNode));
  if (node == NULL) {
    CAMLreturn(cah_pair_rc_val((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_int(0)));
  }
  cah_cb_slot_init(&node->slot, v_cb, "loop_timer_cb");
  node->next = aux->nodes;
  aux->nodes = node;
  rc = http_loop_add_timer((struct ModalityEventLoop *)lp,
                           (long)Int64_val(v_timeout_ms), cah_tramp_loop_timer,
                           &node->slot, &out_id);
  CAMLreturn(cah_pair_rc_val((int)rc, Val_int(out_id)));
}

/**
 * @brief External `HttpLoopHooks::add_fd` proxy trampoline.
 * @param ctx Pointer to `struct CahLoopAux`.
 * @param fd File descriptor.
 * @param events Event bitmask.
 * @param cb C loop callback.
 * @param user_data C callback user data.
 * @return C status code.
 */
static c_abstract_http_error_t cah_ext_loop_add_fd(void *ctx, int fd,
                                                   int events, http_loop_cb cb,
                                                   void *user_data) {
  struct CahLoopAux *aux = (struct CahLoopAux *)ctx;
  int prev = 0;
  c_abstract_http_error_t rc;
  (void)cb;
  (void)user_data;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res =
        caml_callback2_exn(aux->hooks[0].closure, Val_int(fd), Val_int(events));
    rc = cah_cb_eval_result(&aux->hooks[0], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief External `HttpLoopHooks::mod_fd` proxy trampoline.
 * @param ctx Pointer to `struct CahLoopAux`.
 * @param fd File descriptor.
 * @param events Event bitmask.
 * @return C status code.
 */
static c_abstract_http_error_t cah_ext_loop_mod_fd(void *ctx, int fd,
                                                   int events) {
  struct CahLoopAux *aux = (struct CahLoopAux *)ctx;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res =
        caml_callback2_exn(aux->hooks[1].closure, Val_int(fd), Val_int(events));
    rc = cah_cb_eval_result(&aux->hooks[1], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief External `HttpLoopHooks::remove_fd` proxy trampoline.
 * @param ctx Pointer to `struct CahLoopAux`.
 * @param fd File descriptor.
 * @return C status code.
 */
static c_abstract_http_error_t cah_ext_loop_remove_fd(void *ctx, int fd) {
  struct CahLoopAux *aux = (struct CahLoopAux *)ctx;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(aux->hooks[2].closure, Val_int(fd));
    rc = cah_cb_eval_result(&aux->hooks[2], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief External `HttpLoopHooks::add_timer` proxy trampoline.
 * @param ctx Pointer to `struct CahLoopAux`.
 * @param timeout_ms Timeout in milliseconds.
 * @param cb C timer callback.
 * @param user_data C callback user data.
 * @param out_timer_id Output pointer receiving assigned timer ID.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_loop_add_timer(void *ctx, long timeout_ms, http_timer_cb cb,
                       void *user_data, int *out_timer_id) {
  struct CahLoopAux *aux = (struct CahLoopAux *)ctx;
  int prev = 0;
  c_abstract_http_error_t rc;
  (void)cb;
  (void)user_data;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal2(v_ms, v_res);
    value v_ok = Val_int(0);
    v_ms = caml_copy_int64((int64_t)timeout_ms);
    v_res = caml_callback_exn(aux->hooks[3].closure, v_ms);
    rc = cah_cb_eval_result(&aux->hooks[3], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS && out_timer_id != NULL) {
      *out_timer_id = Int_val(v_ok);
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief External `HttpLoopHooks::cancel_timer` proxy trampoline.
 * @param ctx Pointer to `struct CahLoopAux`.
 * @param timer_id Timer ID to cancel.
 * @return C status code.
 */
static c_abstract_http_error_t cah_ext_loop_cancel_timer(void *ctx,
                                                         int timer_id) {
  struct CahLoopAux *aux = (struct CahLoopAux *)ctx;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(aux->hooks[4].closure, Val_int(timer_id));
    rc = cah_cb_eval_result(&aux->hooks[4], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief External `HttpLoopHooks::wakeup` proxy trampoline.
 * @param ctx Pointer to `struct CahLoopAux`.
 * @return C status code.
 */
static c_abstract_http_error_t cah_ext_loop_wakeup(void *ctx) {
  struct CahLoopAux *aux = (struct CahLoopAux *)ctx;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(aux->hooks[5].closure, Val_unit);
    rc = cah_cb_eval_result(&aux->hooks[5], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

value cah_ocaml_loop_create_external(value v_dom, value v_hooks) {
  CAMLparam2(v_dom, v_hooks);
  CAMLlocal1(v_box);
  struct CahLoopAux *aux =
      (struct CahLoopAux *)CAH_OCAML_CALLOC(1u, sizeof(struct CahLoopAux));
  struct HttpLoopHooks c_hooks;
  struct ModalityEventLoop *loop = NULL;
  c_abstract_http_error_t rc;
  cah_runtime_mark_held();
  if (aux == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  cah_cb_slot_init(&aux->hooks[0], Field(v_hooks, 0), "loop_ext_add_fd");
  cah_cb_slot_init(&aux->hooks[1], Field(v_hooks, 1), "loop_ext_mod_fd");
  cah_cb_slot_init(&aux->hooks[2], Field(v_hooks, 2), "loop_ext_remove_fd");
  cah_cb_slot_init(&aux->hooks[3], Field(v_hooks, 3), "loop_ext_add_timer");
  cah_cb_slot_init(&aux->hooks[4], Field(v_hooks, 4), "loop_ext_cancel_timer");
  cah_cb_slot_init(&aux->hooks[5], Field(v_hooks, 5), "loop_ext_wakeup");
  c_hooks.external_context = aux;
  c_hooks.add_fd = cah_ext_loop_add_fd;
  c_hooks.mod_fd = cah_ext_loop_mod_fd;
  c_hooks.remove_fd = cah_ext_loop_remove_fd;
  c_hooks.add_timer = cah_ext_loop_add_timer;
  c_hooks.cancel_timer = cah_ext_loop_cancel_timer;
  c_hooks.wakeup = cah_ext_loop_wakeup;
  rc = http_loop_init_external(&loop, &c_hooks);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    cah_loop_aux_free(aux);
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  v_box = cah_box_alloc_handle(CAH_HDL_EVENT_LOOP, Int_val(v_dom), loop, 0, aux,
                               cah_loop_aux_free);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

/* =========================================================================
 * 14: ThreadPool (`abstract_http_thread_task_cb` &
 * `AbstractHttpThreadPoolHooks`)
 * ========================================================================= */

/**
 * @brief Self-releasing heap node for one queued `ThreadPool` task.
 */
struct CahThreadTaskNode {
  struct CahOcamlCallbackSlot slot; /**< Rooted task closure. */
};

/**
 * @brief Trampoline for `abstract_http_thread_task_cb` (frees `node` after
 * run).
 * @param arg Pointer to `struct CahThreadTaskNode`.
 * @return Task C status code.
 */
static c_abstract_http_error_t cah_tramp_thread_task(void *arg) {
  struct CahThreadTaskNode *node = (struct CahThreadTaskNode *)arg;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(node->slot.closure, Val_unit);
    rc = cah_cb_eval_result(&node->slot, v_res, &v_ok);
    cah_cb_slot_clear(&node->slot);
    CAH_OCAML_FREE(node);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

value cah_ocaml_thread_pool_push(value v_pool, value v_cb) {
  void *pp = NULL;
  struct CahThreadTaskNode *node;
  c_abstract_http_error_t rc = cah_box_unwrap(v_pool, CAH_HDL_THREAD_POOL, &pp);
  cah_runtime_mark_held();
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  node = (struct CahThreadTaskNode *)CAH_OCAML_CALLOC(
      1u, sizeof(struct CahThreadTaskNode));
  if (node == NULL) {
    return Val_int((int)C_ABSTRACT_HTTP_ERR_NOMEM);
  }
  cah_cb_slot_init(&node->slot, v_cb, "thread_pool_task");
  rc = abstract_http_thread_pool_push((struct AbstractHttpThreadPool *)pp,
                                      cah_tramp_thread_task, node);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    cah_cb_slot_clear(&node->slot);
    CAH_OCAML_FREE(node);
  }
  return Val_int((int)rc);
}

/**
 * @brief Auxiliary destructor freeing a single heap `CahOcamlCallbackSlot`.
 * @param ptr Pointer to `struct CahOcamlCallbackSlot`.
 */
static void cah_single_slot_free(void *ptr) {
  struct CahOcamlCallbackSlot *slot = (struct CahOcamlCallbackSlot *)ptr;
  cah_cb_slot_clear(slot);
  CAH_OCAML_FREE(slot);
}

/**
 * @brief External `AbstractHttpThreadPoolHooks::push` trampoline: invokes the
 * OCaml push gate `(unit -> (int, int * string) result)`, then runs `cb(arg)`.
 * @param ctx Pointer to `struct CahOcamlCallbackSlot`.
 * @param cb C task callback.
 * @param arg C task argument.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_pool_push(void *ctx, abstract_http_thread_task_cb cb, void *arg) {
  struct CahOcamlCallbackSlot *slot = (struct CahOcamlCallbackSlot *)ctx;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(slot->closure, Val_unit);
    rc = cah_cb_eval_result(slot, v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  if (rc == C_ABSTRACT_HTTP_SUCCESS && cb != NULL) {
    rc = cb(arg);
  }
  return rc;
}

value cah_ocaml_thread_pool_create_external(value v_dom, value v_push_cb) {
  CAMLparam2(v_dom, v_push_cb);
  CAMLlocal1(v_box);
  struct CahOcamlCallbackSlot *slot =
      (struct CahOcamlCallbackSlot *)CAH_OCAML_CALLOC(
          1u, sizeof(struct CahOcamlCallbackSlot));
  struct AbstractHttpThreadPoolHooks hooks;
  struct AbstractHttpThreadPool *pool = NULL;
  c_abstract_http_error_t rc;
  cah_runtime_mark_held();
  if (slot == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  cah_cb_slot_init(slot, v_push_cb, "thread_pool_ext_push");
  hooks.external_context = slot;
  hooks.push = cah_ext_pool_push;
  rc = abstract_http_thread_pool_init_external(&pool, &hooks);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    cah_single_slot_free(slot);
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  v_box = cah_box_alloc_handle(CAH_HDL_THREAD_POOL, Int_val(v_dom), pool, 0,
                               slot, cah_single_slot_free);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

/* =========================================================================
 * 15: Thread-Local Storage (`abstract_http_tls_key_create` destructor)
 * ========================================================================= */

/** @brief Mutex-free monotonic registry of TLS destructor slots (`<= 64`). */
static struct CahOcamlCallbackSlot g_tls_dtor_slots[64];
/** @brief Count of allocated TLS destructor slots (`0..64`). */
static size_t g_tls_dtor_count = 0u;

/**
 * @brief Trampoline for `abstract_http_tls_key_create` destructor receiving
 * encoded `(slot_idx << 20) | value_slot_id`.
 * @param encoded Packed `(dtor_idx, value_slot_id)` word.
 */
static void cah_tramp_tls_dtor(void *encoded) {
  size_t raw = (size_t)encoded;
  size_t dtor_idx = (raw >> 20u) & 0x3Fu;
  int val_slot = (int)(raw & 0xFFFFFu);
  int prev = 0;
  if (val_slot == 0 || !g_tls_dtor_slots[dtor_idx].has_root) {
    return;
  }
  if (!cah_cb_enter_ocaml(&prev)) {
    return;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    v_res = caml_callback_exn(g_tls_dtor_slots[dtor_idx].closure,
                              Val_int(val_slot));
    (void)v_res;
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
}

value cah_ocaml_tls_key_create(value v_dom, value v_dtor_opt) {
  CAMLparam2(v_dom, v_dtor_opt);
  CAMLlocal1(v_box);
  struct AbstractHttpTlsKey *key = NULL;
  size_t dtor_tag = 0u;
  void (*dtor_fn)(void *) = NULL;
  c_abstract_http_error_t rc;
  cah_runtime_mark_held();
  if (!Is_long(v_dtor_opt)) {
    size_t idx = g_tls_dtor_count % 64u;
    g_tls_dtor_count++;
    cah_cb_slot_init(&g_tls_dtor_slots[idx], Field(v_dtor_opt, 0), "tls_dtor");
    dtor_tag = idx + 1u;
    dtor_fn = cah_tramp_tls_dtor;
  }
  rc = abstract_http_tls_key_create(&key, dtor_fn);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    if (dtor_tag > 0u) {
      cah_cb_slot_clear(&g_tls_dtor_slots[dtor_tag - 1u]);
    }
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  v_box = cah_box_alloc_handle(CAH_HDL_TLS_KEY, Int_val(v_dom), key, 0,
                               (void *)dtor_tag, NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

value cah_ocaml_tls_set(value v_key, value v_slot_id) {
  void *kp = NULL;
  int slot_id = Int_val(v_slot_id);
  size_t dtor_tag;
  size_t encoded = 0u;
  c_abstract_http_error_t rc = cah_box_unwrap(v_key, CAH_HDL_TLS_KEY, &kp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  dtor_tag = (size_t)cah_box_get_aux(v_key);
  if (slot_id > 0) {
    size_t dtor_idx = dtor_tag > 0u ? (dtor_tag - 1u) : 0u;
    encoded = (dtor_idx << 20u) | ((size_t)slot_id & 0xFFFFFu);
  }
  return Val_int((int)abstract_http_tls_set((struct AbstractHttpTlsKey *)kp,
                                            (void *)encoded));
}

value cah_ocaml_tls_get(value v_key) {
  CAMLparam1(v_key);
  void *kp = NULL;
  void *raw_val = NULL;
  int slot_id = 0;
  c_abstract_http_error_t rc = cah_box_unwrap(v_key, CAH_HDL_TLS_KEY, &kp);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = abstract_http_tls_get((struct AbstractHttpTlsKey *)kp, &raw_val);
    slot_id = (int)(((size_t)raw_val) & 0xFFFFFu);
  }
  CAMLreturn(cah_pair_rc_val((int)rc, Val_int(slot_id)));
}

/* =========================================================================
 * 16: Coroutine (`abstract_http_coroutine_cb` & `AbstractHttpCoroutineHooks`)
 * ========================================================================= */

/**
 * @brief Trampoline for `abstract_http_coroutine_cb`.
 * @param arg Pointer to `struct CahOcamlCallbackSlot`.
 * @return Coroutine C status code.
 */
static c_abstract_http_error_t cah_tramp_coroutine_entry(void *arg) {
  struct CahOcamlCallbackSlot *slot = (struct CahOcamlCallbackSlot *)arg;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(slot->closure, Val_unit);
    rc = cah_cb_eval_result(slot, v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

value cah_ocaml_coroutine_create(value v_dom, value v_stack_size, value v_cb) {
  CAMLparam3(v_dom, v_stack_size, v_cb);
  CAMLlocal1(v_box);
  struct CahOcamlCallbackSlot *slot =
      (struct CahOcamlCallbackSlot *)CAH_OCAML_CALLOC(
          1u, sizeof(struct CahOcamlCallbackSlot));
  struct AbstractHttpCoroutine *co = NULL;
  c_abstract_http_error_t rc;
  cah_runtime_mark_held();
  if (slot == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  cah_cb_slot_init(slot, v_cb, "coroutine_entry");
  rc = abstract_http_coroutine_init(&co, (size_t)Int_val(v_stack_size),
                                    cah_tramp_coroutine_entry, slot);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    cah_single_slot_free(slot);
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  v_box = cah_box_alloc_handle(CAH_HDL_COROUTINE, Int_val(v_dom), co, 0, slot,
                               cah_single_slot_free);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

/** @brief Synthetic handle allocated by custom `AbstractHttpCoroutineHooks`. */
struct CahExtCoro {
  int id;                        /**< OCaml-assigned coroutine ID. */
  abstract_http_coroutine_cb cb; /**< Underlying C entry point. */
  void *arg;                     /**< Underlying C entry argument. */
  int executed;                  /**< `1` once `cb` ran. */
};

/** @brief Global rooted slots for custom `AbstractHttpCoroutineHooks`. */
static struct CahOcamlCallbackSlot g_coro_hook_slots[5];

/**
 * @brief Custom `AbstractHttpCoroutineHooks::init` trampoline.
 * @param co Output coroutine pointer.
 * @param stack_size Requested stack bytes.
 * @param cb Entry callback.
 * @param arg Entry argument.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_coro_init(struct AbstractHttpCoroutine **co, size_t stack_size,
                  abstract_http_coroutine_cb cb, void *arg) {
  struct CahExtCoro *ec =
      (struct CahExtCoro *)CAH_OCAML_CALLOC(1u, sizeof(struct CahExtCoro));
  int prev = 0;
  c_abstract_http_error_t rc;
  if (ec == NULL) {
    return C_ABSTRACT_HTTP_ERR_NOMEM;
  }
  if (!cah_cb_enter_ocaml(&prev)) {
    CAH_OCAML_FREE(ec);
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(g_coro_hook_slots[0].closure,
                              Val_int((int)stack_size));
    rc = cah_cb_eval_result(&g_coro_hook_slots[0], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      ec->id = Int_val(v_ok);
      ec->cb = cb;
      ec->arg = arg;
      *co = (struct AbstractHttpCoroutine *)ec;
    } else {
      CAH_OCAML_FREE(ec);
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Custom `AbstractHttpCoroutineHooks::free` trampoline.
 * @param co Coroutine handle.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_coro_free(struct AbstractHttpCoroutine *co) {
  struct CahExtCoro *ec = (struct CahExtCoro *)co;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    CAH_OCAML_FREE(ec);
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(g_coro_hook_slots[1].closure, Val_int(ec->id));
    rc = cah_cb_eval_result(&g_coro_hook_slots[1], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  CAH_OCAML_FREE(ec);
  return rc;
}

/**
 * @brief Custom `AbstractHttpCoroutineHooks::resume` trampoline.
 * @param co Coroutine handle.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_coro_resume(struct AbstractHttpCoroutine *co) {
  struct CahExtCoro *ec = (struct CahExtCoro *)co;
  int prev = 0;
  int run_body = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(g_coro_hook_slots[2].closure, Val_int(ec->id));
    rc = cah_cb_eval_result(&g_coro_hook_slots[2], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      run_body = Int_val(v_ok);
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  if (rc == C_ABSTRACT_HTTP_SUCCESS && run_body != 0 && !ec->executed) {
    ec->executed = 1;
    rc = ec->cb(ec->arg);
  }
  return rc;
}

/**
 * @brief Custom `AbstractHttpCoroutineHooks::yield` trampoline.
 * @return C status code.
 */
static c_abstract_http_error_t cah_ext_coro_yield(void) {
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(g_coro_hook_slots[3].closure, Val_unit);
    rc = cah_cb_eval_result(&g_coro_hook_slots[3], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Custom `AbstractHttpCoroutineHooks::is_done` trampoline.
 * @param co Coroutine handle.
 * @param out_is_done Output integer (`1` or `0`).
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_coro_is_done(const struct AbstractHttpCoroutine *co, int *out_is_done) {
  const struct CahExtCoro *ec = (const struct CahExtCoro *)co;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(g_coro_hook_slots[4].closure, Val_int(ec->id));
    rc = cah_cb_eval_result(&g_coro_hook_slots[4], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      *out_is_done = Int_val(v_ok);
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

value cah_ocaml_coroutine_set_hooks(value v_hooks_opt) {
  struct AbstractHttpCoroutineHooks hooks;
  size_t i;
  cah_runtime_mark_held();
  memset(&hooks, 0, sizeof(hooks));
  for (i = 0u; i < 5u; i++) {
    cah_cb_slot_clear(&g_coro_hook_slots[i]);
  }
  if (!Is_long(v_hooks_opt)) {
    value v_tup = Field(v_hooks_opt, 0);
    for (i = 0u; i < 5u; i++) {
      cah_cb_slot_init(&g_coro_hook_slots[i], Field(v_tup, i), "coro_hook");
    }
    hooks.init = cah_ext_coro_init;
    hooks.free = cah_ext_coro_free;
    hooks.resume = cah_ext_coro_resume;
    hooks.yield = cah_ext_coro_yield;
    hooks.is_done = cah_ext_coro_is_done;
  }
  return Val_int((int)abstract_http_coroutine_set_hooks(&hooks));
}

/* =========================================================================
 * 17: Actor (`abstract_http_actor_handler_cb` & `AbstractHttpActorHooks`)
 * ========================================================================= */

/** @brief Registry mapping `AbstractHttpActor *` to rooted handler slots. */
struct CahActorEntry {
  struct AbstractHttpActor *actor;  /**< Spawned actor pointer. */
  struct CahOcamlCallbackSlot slot; /**< Rooted handler closure. */
};

/** @brief Circular table of active actor handler closures (`64` slots). */
static struct CahActorEntry g_actor_entries[64];
/** @brief Next write cursor into `g_actor_entries`. */
static size_t g_actor_cursor = 0u;

/**
 * @brief Destructor clearing an actor's handler root when `actor_box` closes.
 * @param ptr Pointer to `struct CahActorEntry`.
 */
static void cah_actor_entry_free(void *ptr) {
  struct CahActorEntry *ent = (struct CahActorEntry *)ptr;
  ent->actor = NULL;
  cah_cb_slot_clear(&ent->slot);
}

/**
 * @brief Trampoline for `abstract_http_actor_handler_cb`.
 * @param actor Receiving actor pointer.
 * @param msg Delivered bus message (`payload` holds integer `slot_id`).
 * @return C status code.
 */
static c_abstract_http_error_t
cah_tramp_actor_handler(struct AbstractHttpActor *actor,
                        struct AbstractHttpMessage *msg) {
  size_t i;
  struct CahOcamlCallbackSlot *slot = NULL;
  int prev = 0;
  c_abstract_http_error_t rc;
  for (i = 0u; i < 64u; i++) {
    if (g_actor_entries[i].actor == actor && g_actor_entries[i].slot.has_root) {
      slot = &g_actor_entries[i].slot;
      break;
    }
  }
  if (slot == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    int payload_slot = (int)(size_t)msg->payload;
    v_res = caml_callback2_exn(slot->closure, Val_int(msg->type),
                               Val_int(payload_slot));
    rc = cah_cb_eval_result(slot, v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

value cah_ocaml_actor_spawn(value v_dom, value v_bus, value v_name,
                            value v_state_slot, value v_handler) {
  CAMLparam5(v_dom, v_bus, v_name, v_state_slot, v_handler);
  CAMLlocal1(v_box);
  void *bp = NULL;
  struct AbstractHttpActor *actor = NULL;
  size_t idx;
  c_abstract_http_error_t rc = cah_box_unwrap(v_bus, CAH_HDL_MESSAGE_BUS, &bp);
  cah_runtime_mark_held();
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  idx = g_actor_cursor % 64u;
  g_actor_cursor++;
  cah_cb_slot_init(&g_actor_entries[idx].slot, v_handler, "actor_handler");
  rc = abstract_http_actor_spawn((struct AbstractHttpMessageBus *)bp,
                                 String_val(v_name), cah_tramp_actor_handler,
                                 (void *)(size_t)Int_val(v_state_slot), &actor);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    cah_cb_slot_clear(&g_actor_entries[idx].slot);
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  g_actor_entries[idx].actor = actor;
  v_box = cah_box_alloc_handle(CAH_HDL_ACTOR, Int_val(v_dom), actor, 0,
                               &g_actor_entries[idx], cah_actor_entry_free);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

/** @brief Global rooted slots for custom `AbstractHttpActorHooks`. */
static struct CahOcamlCallbackSlot g_actor_hook_slots[7];
/** @brief Cached actor name buffer for
 * `AbstractHttpActorHooks::actor_get_name`. */
static char g_actor_hook_name_buf[128];

/**
 * @brief Custom `AbstractHttpActorHooks::bus_init` trampoline.
 * @param bus Output bus handle.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_actor_bus_init(struct AbstractHttpMessageBus **bus) {
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(g_actor_hook_slots[0].closure, Val_unit);
    rc = cah_cb_eval_result(&g_actor_hook_slots[0], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      *bus = (struct AbstractHttpMessageBus *)(size_t)(Int_val(v_ok) + 1);
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Custom `AbstractHttpActorHooks::bus_free` trampoline.
 * @param bus Bus handle.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_actor_bus_free(struct AbstractHttpMessageBus *bus) {
  int prev = 0;
  c_abstract_http_error_t rc;
  int id = (int)((size_t)bus) - 1;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(g_actor_hook_slots[1].closure, Val_int(id));
    rc = cah_cb_eval_result(&g_actor_hook_slots[1], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Custom `AbstractHttpActorHooks::bus_process` trampoline.
 * @param bus Bus handle.
 * @param out_processed Output count.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_actor_bus_process(struct AbstractHttpMessageBus *bus,
                          int *out_processed) {
  int prev = 0;
  c_abstract_http_error_t rc;
  int id = (int)((size_t)bus) - 1;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(g_actor_hook_slots[2].closure, Val_int(id));
    rc = cah_cb_eval_result(&g_actor_hook_slots[2], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS && out_processed != NULL) {
      *out_processed = Int_val(v_ok);
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Custom `AbstractHttpActorHooks::actor_spawn` trampoline.
 * @param bus Bus handle.
 * @param name Actor name.
 * @param handler C actor handler.
 * @param state Actor state pointer.
 * @param actor Output actor handle.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_actor_spawn(struct AbstractHttpMessageBus *bus, const char *name,
                    abstract_http_actor_handler_cb handler, void *state,
                    struct AbstractHttpActor **actor) {
  int prev = 0;
  c_abstract_http_error_t rc;
  int bus_id = (int)((size_t)bus) - 1;
  (void)handler;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal2(v_name, v_res);
    value v_ok = Val_int(0);
    v_name = caml_copy_string(name != NULL ? name : "");
    v_res = caml_callback3_exn(g_actor_hook_slots[3].closure, Val_int(bus_id),
                               v_name, Val_int((int)(size_t)state));
    rc = cah_cb_eval_result(&g_actor_hook_slots[3], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      *actor = (struct AbstractHttpActor *)(size_t)(Int_val(v_ok) + 1);
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Custom `AbstractHttpActorHooks::actor_send` trampoline.
 * @param bus Bus handle.
 * @param msg Message struct.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_actor_send(struct AbstractHttpMessageBus *bus,
                   const struct AbstractHttpMessage *msg) {
  int prev = 0;
  c_abstract_http_error_t rc;
  int recv_id = (int)((size_t)msg->receiver) - 1;
  (void)bus;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback3_exn(g_actor_hook_slots[4].closure, Val_int(recv_id),
                               Val_int(msg->type),
                               Val_int((int)(size_t)msg->payload));
    rc = cah_cb_eval_result(&g_actor_hook_slots[4], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Custom `AbstractHttpActorHooks::actor_get_state` trampoline.
 * @param actor Actor handle.
 * @param state Output state pointer.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_actor_get_state(struct AbstractHttpActor *actor, void **state) {
  int prev = 0;
  c_abstract_http_error_t rc;
  int id = (int)((size_t)actor) - 1;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(g_actor_hook_slots[5].closure, Val_int(id));
    rc = cah_cb_eval_result(&g_actor_hook_slots[5], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      *state = (void *)(size_t)Int_val(v_ok);
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Custom `AbstractHttpActorHooks::actor_get_name` trampoline.
 * @param actor Actor handle.
 * @param name Output name pointer.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_actor_get_name(const struct AbstractHttpActor *actor,
                       const char **name) {
  int prev = 0;
  c_abstract_http_error_t rc;
  int id = (int)((size_t)actor) - 1;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_unit;
    v_res = caml_callback_exn(g_actor_hook_slots[6].closure, Val_int(id));
    rc = cah_cb_eval_result(&g_actor_hook_slots[6], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      cah_copy_bounded(g_actor_hook_name_buf, sizeof(g_actor_hook_name_buf),
                       String_val(v_ok));
      *name = g_actor_hook_name_buf;
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

value cah_ocaml_actor_set_hooks(value v_hooks_opt) {
  struct AbstractHttpActorHooks hooks;
  size_t i;
  cah_runtime_mark_held();
  memset(&hooks, 0, sizeof(hooks));
  for (i = 0u; i < 7u; i++) {
    cah_cb_slot_clear(&g_actor_hook_slots[i]);
  }
  if (!Is_long(v_hooks_opt)) {
    value v_tup = Field(v_hooks_opt, 0);
    for (i = 0u; i < 7u; i++) {
      cah_cb_slot_init(&g_actor_hook_slots[i], Field(v_tup, i), "actor_hook");
    }
    hooks.bus_init = cah_ext_actor_bus_init;
    hooks.bus_free = cah_ext_actor_bus_free;
    hooks.bus_process = cah_ext_actor_bus_process;
    hooks.actor_spawn = cah_ext_actor_spawn;
    hooks.actor_send = cah_ext_actor_send;
    hooks.actor_get_state = cah_ext_actor_get_state;
    hooks.actor_get_name = cah_ext_actor_get_name;
  }
  return Val_int((int)abstract_http_actor_set_hooks(&hooks));
}

/* =========================================================================
 * 18a: Process (`AbstractHttpProcessHooks`)
 * ========================================================================= */

/** @brief Global rooted slots for custom `AbstractHttpProcessHooks`. */
static struct CahOcamlCallbackSlot g_proc_hook_slots[4];

/**
 * @brief Custom `AbstractHttpProcessHooks::spawn` trampoline.
 * @param proc Output process handle.
 * @param p2c Output parent-to-child pipe.
 * @param c2p Output child-to-parent pipe.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_proc_spawn(struct AbstractHttpProcess **proc,
                   struct AbstractHttpIpcPipe *p2c,
                   struct AbstractHttpIpcPipe *c2p) {
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_unit;
    v_res = caml_callback_exn(g_proc_hook_slots[0].closure, Val_unit);
    rc = cah_cb_eval_result(&g_proc_hook_slots[0], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      int pid = Int_val(Field(v_ok, 0));
      int p2c_id = Int_val(Field(v_ok, 1));
      int c2p_id = Int_val(Field(v_ok, 2));
      *proc = (struct AbstractHttpProcess *)(size_t)(pid + 1);
      p2c->read_handle = (void *)(size_t)(p2c_id + 1);
      p2c->write_handle = (void *)(size_t)(p2c_id + 1);
      c2p->read_handle = (void *)(size_t)(c2p_id + 1);
      c2p->write_handle = (void *)(size_t)(c2p_id + 1);
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Custom `AbstractHttpProcessHooks::wait_and_free` trampoline.
 * @param proc Process handle.
 * @param exit_code Output exit code.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_proc_wait(struct AbstractHttpProcess *proc, int *exit_code) {
  int prev = 0;
  c_abstract_http_error_t rc;
  int pid = (int)((size_t)proc) - 1;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res = caml_callback_exn(g_proc_hook_slots[1].closure, Val_int(pid));
    rc = cah_cb_eval_result(&g_proc_hook_slots[1], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS && exit_code != NULL) {
      *exit_code = Int_val(v_ok);
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Custom `AbstractHttpProcessHooks::ipc_write` trampoline.
 * @param handle Encoded pipe handle.
 * @param data Source bytes.
 * @param len Byte length.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_ext_proc_write(void *handle, const void *data, size_t len) {
  int prev = 0;
  c_abstract_http_error_t rc;
  int hid = (int)((size_t)handle) - 1;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal2(v_str, v_res);
    value v_ok = Val_int(0);
    if (len > 0u) {
      v_str = caml_alloc_initialized_string(len, (const char *)data);
    } else {
      v_str = caml_alloc_string(0);
    }
    v_res =
        caml_callback2_exn(g_proc_hook_slots[2].closure, Val_int(hid), v_str);
    rc = cah_cb_eval_result(&g_proc_hook_slots[2], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Custom `AbstractHttpProcessHooks::ipc_read` trampoline.
 * @param handle Encoded pipe handle.
 * @param data Destination buffer.
 * @param len Requested byte length.
 * @return C status code.
 */
static c_abstract_http_error_t cah_ext_proc_read(void *handle, void *data,
                                                 size_t len) {
  int prev = 0;
  c_abstract_http_error_t rc;
  int hid = (int)((size_t)handle) - 1;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_unit;
    v_res = caml_callback2_exn(g_proc_hook_slots[3].closure, Val_int(hid),
                               Val_int((int)len));
    rc = cah_cb_eval_result(&g_proc_hook_slots[3], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      size_t got = (size_t)caml_string_length(v_ok);
      size_t copy_n = got < len ? got : len;
      if (copy_n > 0u) {
        memcpy(data, String_val(v_ok), copy_n);
      }
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

value cah_ocaml_process_set_hooks(value v_hooks_opt) {
  struct AbstractHttpProcessHooks hooks;
  size_t i;
  cah_runtime_mark_held();
  memset(&hooks, 0, sizeof(hooks));
  for (i = 0u; i < 4u; i++) {
    cah_cb_slot_clear(&g_proc_hook_slots[i]);
  }
  if (!Is_long(v_hooks_opt)) {
    value v_tup = Field(v_hooks_opt, 0);
    for (i = 0u; i < 4u; i++) {
      cah_cb_slot_init(&g_proc_hook_slots[i], Field(v_tup, i), "process_hook");
    }
    hooks.spawn = cah_ext_proc_spawn;
    hooks.wait_and_free = cah_ext_proc_wait;
    hooks.ipc_write = cah_ext_proc_write;
    hooks.ipc_read = cah_ext_proc_read;
  }
  return Val_int((int)abstract_http_process_set_hooks(&hooks));
}

/* =========================================================================
 * 18b: Pluggable TLS Session Hooks (`HttpRawTlsHooks` for Raw & WebSockets)
 * ========================================================================= */

/**
 * @brief Heap bundle of 5 rooted `HttpRawTlsHooks` closures for
 * `CAH_HDL_RAW_TRANSPORT`.
 */
struct CahTlsHooksAux {
  struct CahOcamlCallbackSlot slots[5]; /**< open/handshake/read/write/close. */
};

/**
 * @brief Destructor for `CahTlsHooksAux`.
 * @param ptr Pointer to `struct CahTlsHooksAux`.
 */
static void cah_tls_hooks_aux_free(void *ptr) {
  struct CahTlsHooksAux *aux = (struct CahTlsHooksAux *)ptr;
  size_t i;
  for (i = 0u; i < 5u; i++) {
    cah_cb_slot_clear(&aux->slots[i]);
  }
  CAH_OCAML_FREE(aux);
}

/**
 * @brief Per-session C wrapper pairing `slots[5]` with integer `session_slot`.
 */
struct CahTlsSessionWrap {
  struct CahOcamlCallbackSlot *slots; /**< Owning 5-slot array. */
  int session_slot;                   /**< OCaml `Type.Id` session slot ID. */
};

/**
 * @brief Trampoline for `HttpRawTlsHooks::open`.
 * @param provider_data Pointer to `struct CahOcamlCallbackSlot[5]`.
 * @param sock_fd Connected socket descriptor.
 * @param host Target SNI hostname.
 * @param config Active `HttpConfig` pointer.
 * @param out_session Output receiving `struct CahTlsSessionWrap *`.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_tramp_tls_open(void *provider_data, int sock_fd, const char *host,
                   const struct HttpConfig *config, void **out_session) {
  struct CahOcamlCallbackSlot *slots =
      (struct CahOcamlCallbackSlot *)provider_data;
  struct CahTlsSessionWrap *wrap = (struct CahTlsSessionWrap *)CAH_OCAML_CALLOC(
      1u, sizeof(struct CahTlsSessionWrap));
  int prev = 0;
  c_abstract_http_error_t rc;
  (void)config;
  if (wrap == NULL) {
    return C_ABSTRACT_HTTP_ERR_NOMEM;
  }
  if (!cah_cb_enter_ocaml(&prev)) {
    CAH_OCAML_FREE(wrap);
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal2(v_host, v_res);
    value v_ok = Val_int(0);
    v_host = caml_copy_string(host != NULL ? host : "");
    v_res = caml_callback2_exn(slots[0].closure, Val_int(sock_fd), v_host);
    rc = cah_cb_eval_result(&slots[0], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      wrap->slots = slots;
      wrap->session_slot = Int_val(v_ok);
      *out_session = wrap;
    } else {
      CAH_OCAML_FREE(wrap);
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Trampoline for `HttpRawTlsHooks::handshake`.
 * @param session `struct CahTlsSessionWrap *`.
 * @param out_want Output receiving `0` (done), `1` (read), or `2` (write).
 * @return C status code.
 */
static c_abstract_http_error_t cah_tramp_tls_handshake(void *session,
                                                       int *out_want) {
  struct CahTlsSessionWrap *wrap = (struct CahTlsSessionWrap *)session;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res =
        caml_callback_exn(wrap->slots[1].closure, Val_int(wrap->session_slot));
    rc = cah_cb_eval_result(&wrap->slots[1], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      *out_want = Int_val(v_ok);
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Trampoline for `HttpRawTlsHooks::read`.
 * @param session `struct CahTlsSessionWrap *`.
 * @param buf Destination buffer.
 * @param cap Buffer byte capacity.
 * @param out_n Output byte count read.
 * @param out_want Output want status (`0`, `1`, or `2`).
 * @return C status code.
 */
static c_abstract_http_error_t cah_tramp_tls_read(void *session, void *buf,
                                                  size_t cap, size_t *out_n,
                                                  int *out_want) {
  struct CahTlsSessionWrap *wrap = (struct CahTlsSessionWrap *)session;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_unit;
    v_res = caml_callback2_exn(wrap->slots[2].closure,
                               Val_int(wrap->session_slot), Val_int((int)cap));
    rc = cah_cb_eval_result(&wrap->slots[2], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      value v_str = Field(v_ok, 0);
      size_t n = (size_t)caml_string_length(v_str);
      if (n > cap) {
        n = cap;
      }
      if (n > 0u) {
        memcpy(buf, String_val(v_str), n);
      }
      *out_n = n;
      *out_want = Int_val(Field(v_ok, 1));
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Trampoline for `HttpRawTlsHooks::write`.
 * @param session `struct CahTlsSessionWrap *`.
 * @param buf Source plaintext bytes.
 * @param len Byte length.
 * @param out_n Output bytes written.
 * @param out_want Output want status (`0`, `1`, or `2`).
 * @return C status code.
 */
static c_abstract_http_error_t cah_tramp_tls_write(void *session,
                                                   const void *buf, size_t len,
                                                   size_t *out_n,
                                                   int *out_want) {
  struct CahTlsSessionWrap *wrap = (struct CahTlsSessionWrap *)session;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal2(v_str, v_res);
    value v_ok = Val_unit;
    if (len > 0u) {
      v_str = caml_alloc_initialized_string(len, (const char *)buf);
    } else {
      v_str = caml_alloc_string(0);
    }
    v_res = caml_callback2_exn(wrap->slots[3].closure,
                               Val_int(wrap->session_slot), v_str);
    rc = cah_cb_eval_result(&wrap->slots[3], v_res, &v_ok);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      *out_n = (size_t)Int_val(Field(v_ok, 0));
      *out_want = Int_val(Field(v_ok, 1));
    }
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Trampoline for `HttpRawTlsHooks::close`.
 * @param session `struct CahTlsSessionWrap *`.
 * @return C status code.
 */
static c_abstract_http_error_t cah_tramp_tls_close(void *session) {
  struct CahTlsSessionWrap *wrap = (struct CahTlsSessionWrap *)session;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    CAH_OCAML_FREE(wrap);
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal1(v_res);
    value v_ok = Val_int(0);
    v_res =
        caml_callback_exn(wrap->slots[4].closure, Val_int(wrap->session_slot));
    rc = cah_cb_eval_result(&wrap->slots[4], v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  CAH_OCAML_FREE(wrap);
  return rc;
}

/**
 * @brief Populates `c_hooks` from `slots[0..4]`.
 * @param slots Initialized 5-element slot array.
 * @param v_tup OCaml 5-tuple of TLS closures.
 * @param c_hooks Output `struct HttpRawTlsHooks`.
 */
static void cah_fill_tls_hooks(struct CahOcamlCallbackSlot *slots, value v_tup,
                               struct HttpRawTlsHooks *c_hooks) {
  cah_cb_slot_init(&slots[0], Field(v_tup, 0), "tls_open");
  cah_cb_slot_init(&slots[1], Field(v_tup, 1), "tls_handshake");
  cah_cb_slot_init(&slots[2], Field(v_tup, 2), "tls_read");
  cah_cb_slot_init(&slots[3], Field(v_tup, 3), "tls_write");
  cah_cb_slot_init(&slots[4], Field(v_tup, 4), "tls_close");
  c_hooks->provider_data = slots;
  c_hooks->open = cah_tramp_tls_open;
  c_hooks->handshake = cah_tramp_tls_handshake;
  c_hooks->read = cah_tramp_tls_read;
  c_hooks->write = cah_tramp_tls_write;
  c_hooks->close = cah_tramp_tls_close;
}

value cah_ocaml_raw_set_tls_hooks(value v_raw, value v_hooks_opt) {
  void *rp = NULL;
  struct HttpRawTlsHooks c_hooks;
  c_abstract_http_error_t rc =
      cah_box_unwrap(v_raw, CAH_HDL_RAW_TRANSPORT, &rp);
  cah_runtime_mark_held();
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  if (Is_long(v_hooks_opt)) {
    cah_box_set_aux(v_raw, NULL, NULL);
    return Val_int(
        (int)http_raw_set_tls_hooks((struct HttpTransportContext *)rp, NULL));
  } else {
    struct CahTlsHooksAux *aux = (struct CahTlsHooksAux *)CAH_OCAML_CALLOC(
        1u, sizeof(struct CahTlsHooksAux));
    if (aux == NULL) {
      return Val_int((int)C_ABSTRACT_HTTP_ERR_NOMEM);
    }
    cah_fill_tls_hooks(aux->slots, Field(v_hooks_opt, 0), &c_hooks);
    cah_box_set_aux(v_raw, aux, cah_tls_hooks_aux_free);
    return Val_int((int)http_raw_set_tls_hooks(
        (struct HttpTransportContext *)rp, &c_hooks));
  }
}

value cah_ocaml_ws_set_tls_hooks(value v_req, value v_hooks_opt) {
  void *rp = NULL;
  struct CahRequestAux *aux;
  struct HttpRawTlsHooks c_hooks;
  size_t i;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  cah_runtime_mark_held();
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  if (Is_long(v_hooks_opt)) {
    aux = (struct CahRequestAux *)cah_box_get_aux(v_req);
    if (aux != NULL) {
      for (i = 0u; i < 5u; i++) {
        cah_cb_slot_clear(&aux->tls_slots[i]);
      }
    }
    return Val_int(
        (int)c_abstract_http_ws_set_tls_hooks((struct HttpRequest *)rp, NULL));
  }
  aux = cah_ensure_request_aux(v_req);
  if (aux == NULL) {
    return Val_int((int)C_ABSTRACT_HTTP_ERR_NOMEM);
  }
  cah_fill_tls_hooks(aux->tls_slots, Field(v_hooks_opt, 0), &c_hooks);
  return Val_int((int)c_abstract_http_ws_set_tls_hooks((struct HttpRequest *)rp,
                                                       &c_hooks));
}

/* =========================================================================
 * 18c: C-Multiplatform (`CmpProgressBinding` & `CmpFrameworkUiHookFn`)
 * ========================================================================= */

/**
 * @brief Auxiliary callback bundle attached to `CAH_HDL_CMP_BINDING`.
 */
struct CahCmpAux {
  int ui_slot;                             /**< UI component integer slot ID. */
  int ctx_slot;                            /**< Framework context slot ID. */
  struct CahOcamlCallbackSlot update_slot; /**< `update_progress` closure. */
  struct CahOcamlCallbackSlot fw_slot;     /**< `CmpFrameworkUiHookFn`. */
};

/**
 * @brief Destructor for `CahCmpAux`.
 * @param ptr Pointer to `struct CahCmpAux`.
 */
static void cah_cmp_aux_free(void *ptr) {
  struct CahCmpAux *aux = (struct CahCmpAux *)ptr;
  cah_cb_slot_clear(&aux->update_slot);
  cah_cb_slot_clear(&aux->fw_slot);
  CAH_OCAML_FREE(aux);
}

/**
 * @brief Trampoline for `CmpProgressBinding::update_progress`.
 * @param ui_component Pointer to `struct CahCmpAux`.
 * @param percentage Normalized progress `[0.0f, 1.0f]`.
 * @return C status code.
 */
static c_abstract_http_error_t cah_tramp_cmp_update(void *ui_component,
                                                    float percentage) {
  struct CahCmpAux *aux = (struct CahCmpAux *)ui_component;
  int prev = 0;
  c_abstract_http_error_t rc;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal2(v_pct, v_res);
    value v_ok = Val_int(0);
    v_pct = caml_copy_double((double)percentage);
    v_res = caml_callback2_exn(aux->update_slot.closure, Val_int(aux->ui_slot),
                               v_pct);
    rc = cah_cb_eval_result(&aux->update_slot, v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

/**
 * @brief Trampoline for `CmpFrameworkUiHookFn`.
 * @param context Pointer to `struct CahCmpAux`.
 * @param ui_component Pointer to `struct CahCmpAux`.
 * @param percentage Normalized progress `[0.0f, 1.0f]`.
 * @return C status code.
 */
static c_abstract_http_error_t
cah_tramp_cmp_fw_hook(void *context, void *ui_component, float percentage) {
  struct CahCmpAux *aux = (struct CahCmpAux *)context;
  int prev = 0;
  c_abstract_http_error_t rc;
  (void)ui_component;
  if (!cah_cb_enter_ocaml(&prev)) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  {
    CAMLparam0();
    CAMLlocal2(v_pct, v_res);
    value v_ok = Val_int(0);
    v_pct = caml_copy_double((double)percentage);
    v_res = caml_callback3_exn(aux->fw_slot.closure, Val_int(aux->ctx_slot),
                               Val_int(aux->ui_slot), v_pct);
    rc = cah_cb_eval_result(&aux->fw_slot, v_res, &v_ok);
    CAMLdrop;
  }
  cah_cb_leave_ocaml(prev);
  return rc;
}

value cah_ocaml_cmp_binding_create(value v_dom, value v_ui_slot,
                                   value v_ctx_slot, value v_update_opt,
                                   value v_fw_opt) {
  CAMLparam5(v_dom, v_ui_slot, v_ctx_slot, v_update_opt, v_fw_opt);
  CAMLlocal1(v_box);
  struct CmpProgressBinding *b = (struct CmpProgressBinding *)CAH_OCAML_CALLOC(
      1u, sizeof(struct CmpProgressBinding));
  struct CahCmpAux *aux = NULL;
  cah_runtime_mark_held();
  if (b == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  aux = (struct CahCmpAux *)CAH_OCAML_CALLOC(1u, sizeof(struct CahCmpAux));
  if (aux == NULL) {
    CAH_OCAML_FREE(b);
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  aux->ui_slot = Int_val(v_ui_slot);
  aux->ctx_slot = Int_val(v_ctx_slot);
  b->ui_component = aux;
  b->context = aux;
  b->cancel_requested = 0;
  if (!Is_long(v_update_opt)) {
    cah_cb_slot_init(&aux->update_slot, Field(v_update_opt, 0),
                     "cmp_update_progress");
    b->update_progress = cah_tramp_cmp_update;
  }
  if (!Is_long(v_fw_opt)) {
    CmpFrameworkUiHookFn fw_fn = cah_tramp_cmp_fw_hook;
    cah_cb_slot_init(&aux->fw_slot, Field(v_fw_opt, 0), "cmp_framework_hook");
    memcpy(&b->framework_cb, &fw_fn, sizeof(fw_fn));
  }
  v_box = cah_box_alloc_handle(CAH_HDL_CMP_BINDING, Int_val(v_dom), b, 1, aux,
                               cah_cmp_aux_free);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

value cah_ocaml_cmp_binding_set_cancel(value v_cmp, value v_cancel) {
  void *bp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cmp, CAH_HDL_CMP_BINDING, &bp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  ((struct CmpProgressBinding *)bp)->cancel_requested = Bool_val(v_cancel);
  return Val_int(0);
}

value cah_ocaml_cmp_progress_adapter(value v_cmp_opt, value v_cur,
                                     value v_tot) {
  void *bp = NULL;
  c_abstract_http_error_t rc;
  cah_runtime_mark_held();
  if (!Is_long(v_cmp_opt)) {
    rc = cah_box_unwrap(Field(v_cmp_opt, 0), CAH_HDL_CMP_BINDING, &bp);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return Val_int((int)rc);
    }
  }
  rc = cmp_http_progress_adapter((size_t)Int64_val(v_cur),
                                 (size_t)Int64_val(v_tot), bp);
  return Val_int((int)rc);
}

value cah_ocaml_cmp_bind_request(value v_req, value v_cmp_opt) {
  void *rp = NULL;
  void *bp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  if (rc == C_ABSTRACT_HTTP_SUCCESS && !Is_long(v_cmp_opt)) {
    rc = cah_box_unwrap(Field(v_cmp_opt, 0), CAH_HDL_CMP_BINDING, &bp);
  }
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  return Val_int((int)cmp_http_bind_request((struct HttpRequest *)rp,
                                            (struct CmpProgressBinding *)bp));
}
