/**
 * @file cah_ocaml_bridge.c
 * @brief Strict ISO C89 implementation of OCaml 5.5 custom-block lifecycle,
 * domain-safe blocking section I/O, and zero-truncation binary marshaling.
 */
#include "cah_ocaml_bridge.h"
#include "cah_ocaml_alloc.h"
#include "cah_ocaml_callbacks.h"

#include <stdlib.h>
#include <string.h>

/**
 * @brief Releases the underlying C resource inside `box` idempotently.
 * @param box Pointer to `struct CahOcamlBox` payload.
 * @return `C_ABSTRACT_HTTP_SUCCESS` or first cleanup error code.
 */
static c_abstract_http_error_t cah_box_close_internal(struct CahOcamlBox *box) {
  c_abstract_http_error_t rc = C_ABSTRACT_HTTP_SUCCESS;
  void *ptr;

  if (box->is_closed) {
    return C_ABSTRACT_HTTP_SUCCESS;
  }
  box->is_closed = 1;
  ptr = box->c_ptr;
  box->c_ptr = NULL;

  switch ((enum CahOcamlHandleKind)box->magic) {
  case CAH_HDL_CONFIG:
    rc = http_config_free((struct HttpConfig *)ptr);
    CAH_OCAML_FREE(ptr);
    break;
  case CAH_HDL_CLIENT: {
    c_abstract_http_error_t ign_cl =
        transport_factory_cleanup_client((struct HttpClient *)ptr);
    (void)ign_cl;
    rc = http_client_free((struct HttpClient *)ptr);
    CAH_OCAML_FREE(ptr);
    break;
  }
  case CAH_HDL_HEADERS:
    rc = http_headers_free((struct HttpHeaders *)ptr);
    CAH_OCAML_FREE(ptr);
    break;
  case CAH_HDL_COOKIE_JAR:
    rc = http_cookie_jar_free((struct HttpCookieJar *)ptr);
    CAH_OCAML_FREE(ptr);
    break;
  case CAH_HDL_PARTS:
    rc = http_parts_free((struct HttpParts *)ptr);
    CAH_OCAML_FREE(ptr);
    break;
  case CAH_HDL_REQUEST: {
    struct HttpRequest *req = (struct HttpRequest *)ptr;
    c_abstract_http_error_t ign_ws = c_abstract_http_ws_free(req);
    c_abstract_http_error_t ign_sse = c_abstract_http_sse_free(req);
    (void)ign_ws;
    (void)ign_sse;
    rc = http_request_free(req);
    CAH_OCAML_FREE(ptr);
    break;
  }
  case CAH_HDL_RESPONSE:
    rc = http_response_free((struct HttpResponse *)ptr);
    if (box->c_ptr_owned_by_cah) {
      CAH_OCAML_FREE(ptr);
    } else {
      free(ptr);
    }
    break;
  case CAH_HDL_RAW_TRANSPORT:
    rc = http_raw_context_free((struct HttpTransportContext *)ptr);
    break;
  case CAH_HDL_MULTI:
    rc = http_multi_request_free((struct HttpMultiRequest *)ptr);
    CAH_OCAML_FREE(ptr);
    break;
  case CAH_HDL_FUTURE:
    rc = http_future_free((struct HttpFuture *)ptr);
    CAH_OCAML_FREE(ptr);
    break;
  case CAH_HDL_CANCEL_FLAG:
    CAH_OCAML_FREE(ptr);
    break;
  case CAH_HDL_EVENT_LOOP:
    rc = http_loop_free((struct ModalityEventLoop *)ptr);
    break;
  case CAH_HDL_MUTEX:
    rc = abstract_http_mutex_free((struct AbstractHttpMutex *)ptr);
    break;
  case CAH_HDL_COND:
    rc = abstract_http_cond_free((struct AbstractHttpCond *)ptr);
    break;
  case CAH_HDL_THREAD_POOL:
    cah_runtime_release();
    rc = abstract_http_thread_pool_free((struct AbstractHttpThreadPool *)ptr);
    cah_runtime_acquire();
    break;
  case CAH_HDL_TLS_KEY:
    rc = abstract_http_tls_key_delete((struct AbstractHttpTlsKey *)ptr);
    break;
  case CAH_HDL_COROUTINE:
    cah_runtime_release();
    rc = abstract_http_coroutine_free((struct AbstractHttpCoroutine *)ptr);
    cah_runtime_acquire();
    break;
  case CAH_HDL_MESSAGE_BUS:
    rc = abstract_http_message_bus_free((struct AbstractHttpMessageBus *)ptr);
    break;
  case CAH_HDL_ACTOR:
    /* Actor memory is owned and freed by AbstractHttpMessageBus. */
    break;
  case CAH_HDL_PROCESS: {
    int dummy_code = 0;
    cah_runtime_release();
    rc = abstract_http_process_wait_and_free((struct AbstractHttpProcess *)ptr,
                                             &dummy_code);
    cah_runtime_acquire();
    break;
  }
  case CAH_HDL_IPC_PIPE:
    rc = abstract_http_ipc_pipe_free((struct AbstractHttpIpcPipe *)ptr);
    CAH_OCAML_FREE(ptr);
    break;
  case CAH_HDL_CMP_BINDING:
    CAH_OCAML_FREE(ptr);
    break;
  }

  if (box->aux_root != NULL) {
    void *aux = box->aux_root;
    void (*fn)(void *) = box->aux_free_fn;
    box->aux_root = NULL;
    box->aux_free_fn = NULL;
    if (fn != NULL) {
      fn(aux);
    }
  }
  return rc;
}

/**
 * @brief GC finalizer registered in `cah_handle_custom_ops`.
 * @param v_box OCaml custom block value being collected.
 */
static void cah_handle_finalize(value v_box) {
  struct CahOcamlBox *box = (struct CahOcamlBox *)Data_custom_val(v_box);
  c_abstract_http_error_t ign;
  cah_runtime_mark_held();
  ign = cah_box_close_internal(box);
  (void)ign;
}

/**
 * @brief Total deterministic comparison over two `CahOcamlBox` custom blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return `-1`, `0`, or `1`.
 */
static int cah_handle_compare(value v1, value v2) {
  const struct CahOcamlBox *b1 =
      (const struct CahOcamlBox *)Data_custom_val(v1);
  const struct CahOcamlBox *b2 =
      (const struct CahOcamlBox *)Data_custom_val(v2);
  size_t p1 = (size_t)b1->c_ptr;
  size_t p2 = (size_t)b2->c_ptr;

  if (b1->magic < b2->magic) {
    return -1;
  }
  if (b1->magic > b2->magic) {
    return 1;
  }
  if (p1 < p2) {
    return -1;
  }
  if (p1 > p2) {
    return 1;
  }
  return 0;
}

/**
 * @brief Hash callback for `CahOcamlBox` custom blocks.
 * @param v_box Custom block value.
 * @return Deterministic hash integer.
 */
static intnat cah_handle_hash(value v_box) {
  const struct CahOcamlBox *b =
      (const struct CahOcamlBox *)Data_custom_val(v_box);
  return (intnat)((size_t)b->magic ^ (size_t)b->c_ptr);
}

/** @brief Shared `custom_operations` descriptor for all 22 handle kinds. */
static struct custom_operations cah_handle_custom_ops = {
    "org.offscale.ocaml_abstract_http.handle",
    cah_handle_finalize,
    cah_handle_compare,
    cah_handle_hash,
    custom_serialize_default,
    custom_deserialize_default,
    custom_compare_ext_default,
    custom_fixed_length_default};

value cah_box_alloc_handle(unsigned int kind, int domain_id, void *c_ptr,
                           int owned_by_cah, void *aux_root,
                           void (*aux_free_fn)(void *)) {
  CAMLparam0();
  CAMLlocal1(v_box);
  struct CahOcamlBox *box;

  v_box = caml_alloc_custom(&cah_handle_custom_ops, sizeof(struct CahOcamlBox),
                            0, 1);
  box = (struct CahOcamlBox *)Data_custom_val(v_box);
  box->magic = kind;
  box->is_closed = 0;
  box->owner_domain_id = domain_id;
  box->c_ptr_owned_by_cah = owned_by_cah;
  box->c_ptr = c_ptr;
  box->aux_root = aux_root;
  box->aux_free_fn = aux_free_fn;
  CAMLreturn(v_box);
}

c_abstract_http_error_t cah_box_unwrap(value v_box, unsigned int expected_kind,
                                       void **out_ptr) {
  struct CahOcamlBox *box = (struct CahOcamlBox *)Data_custom_val(v_box);
  if (box->is_closed || box->magic != expected_kind) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  *out_ptr = box->c_ptr;
  return C_ABSTRACT_HTTP_SUCCESS;
}

void cah_box_set_aux(value v_box, void *aux_root, void (*aux_free_fn)(void *)) {
  struct CahOcamlBox *box = (struct CahOcamlBox *)Data_custom_val(v_box);
  if (box->aux_root != NULL && box->aux_root != aux_root) {
    void *old_aux = box->aux_root;
    void (*old_fn)(void *) = box->aux_free_fn;
    box->aux_root = NULL;
    box->aux_free_fn = NULL;
    if (old_fn != NULL) {
      old_fn(old_aux);
    }
  }
  box->aux_root = aux_root;
  box->aux_free_fn = aux_free_fn;
}

void *cah_box_get_aux(value v_box) {
  struct CahOcamlBox *box = (struct CahOcamlBox *)Data_custom_val(v_box);
  if (box->is_closed) {
    return NULL;
  }
  return box->aux_root;
}

value cah_alloc_some(value v) {
  CAMLparam1(v);
  CAMLlocal1(v_some);
  v_some = caml_alloc_small(1, 0);
  Field(v_some, 0) = v;
  CAMLreturn(v_some);
}

value cah_pair_rc_val(int rc, value v_second) {
  CAMLparam1(v_second);
  CAMLlocal1(v_pair);
  v_pair = caml_alloc_small(2, 0);
  Field(v_pair, 0) = Val_int(rc);
  Field(v_pair, 1) = v_second;
  CAMLreturn(v_pair);
}

value cah_pair_rc_opt(int rc, value v_payload) {
  CAMLparam1(v_payload);
  CAMLlocal1(v_opt);
  if (rc == 0) {
    v_opt = cah_alloc_some(v_payload);
  } else {
    v_opt = Val_int(0);
  }
  CAMLreturn(cah_pair_rc_val(rc, v_opt));
}

int cah_dup_string_opt(value v_opt, char **out_str) {
  size_t len;
  char *buf;
  if (Is_long(v_opt)) {
    *out_str = NULL;
    return 0;
  }
  len = (size_t)caml_string_length(Field(v_opt, 0));
  buf = (char *)CAH_OCAML_MALLOC(len + 1u);
  if (buf == NULL) {
    *out_str = NULL;
    return (int)C_ABSTRACT_HTTP_ERR_NOMEM;
  }
  memcpy(buf, String_val(Field(v_opt, 0)), len);
  buf[len] = '\0';
  *out_str = buf;
  return 0;
}

int cah_dup_binary_string(value v_str, char **out_buf, size_t *out_len) {
  size_t len = (size_t)caml_string_length(v_str);
  char *buf = (char *)CAH_OCAML_MALLOC(len + 1u);
  if (buf == NULL) {
    *out_buf = NULL;
    *out_len = 0u;
    return (int)C_ABSTRACT_HTTP_ERR_NOMEM;
  }
  if (len > 0u) {
    memcpy(buf, String_val(v_str), len);
  }
  buf[len] = '\0';
  *out_buf = buf;
  *out_len = len;
  return 0;
}

/**
 * @brief Converts a nullable C NUL-terminated string into `string option`.
 * @param s Nullable C string.
 * @return `None` (`Val_int(0)`) if `s == NULL`, else `Some (copy_string s)`.
 */
static value cah_cstr_to_opt(const char *s) {
  CAMLparam0();
  CAMLlocal1(v_str);
  if (s == NULL) {
    CAMLreturn(Val_int(0));
  }
  v_str = caml_copy_string(s);
  CAMLreturn(cah_alloc_some(v_str));
}

/**
 * @brief Duplicates a NUL-terminated string into `malloc`-owned storage (so
 * `c-abstract-http` `free()` can release it) after an OOM-injectable probe.
 * @param src Non-NULL NUL-terminated source string.
 * @param out Output pointer receiving `malloc`-owned duplicate.
 * @return `C_ABSTRACT_HTTP_SUCCESS` or `C_ABSTRACT_HTTP_ERR_NOMEM`.
 */
static c_abstract_http_error_t cah_strdup_libc(const char *src, char **out) {
  size_t len = strlen(src);
  void *probe = CAH_OCAML_MALLOC(len + 1u);
  char *dup;
  if (probe == NULL) {
    *out = NULL;
    return C_ABSTRACT_HTTP_ERR_NOMEM;
  }
  CAH_OCAML_FREE(probe);
  dup = (char *)malloc(len + 1u);
  memcpy(dup, src, len + 1u);
  *out = dup;
  return C_ABSTRACT_HTTP_SUCCESS;
}

/**
 * @brief Converts `(rc, malloc_owned_cstr)` into `(rc, string option)` and
 * frees `owned_str`.
 * @param rc C status code.
 * @param owned_str Nullable `malloc`-owned string to convert and free.
 * @return `(rc, None)` on error or `NULL`, else `(0, Some str)`.
 */
static value cah_take_malloc_cstr_opt(c_abstract_http_error_t rc,
                                      char *owned_str) {
  CAMLparam0();
  CAMLlocal1(v_opt);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    free(owned_str);
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  v_opt = cah_cstr_to_opt(owned_str);
  free(owned_str);
  CAMLreturn(cah_pair_rc_val(0, v_opt));
}

/**
 * @brief Replaces a `malloc`-owned `char *` field using `cah_strdup_libc`
 * for `Some s` or `NULL` for `None`.
 * @param v_opt OCaml `string option`.
 * @param target Pointer to `char *` field to replace.
 * @return `C_ABSTRACT_HTTP_SUCCESS` or `C_ABSTRACT_HTTP_ERR_NOMEM`.
 */
static c_abstract_http_error_t cah_set_cstr_opt_field(value v_opt,
                                                      char **target) {
  char *dup = NULL;
  c_abstract_http_error_t rc;
  if (*target != NULL) {
    free(*target);
    *target = NULL;
  }
  if (Is_long(v_opt)) {
    return C_ABSTRACT_HTTP_SUCCESS;
  }
  rc = cah_strdup_libc(String_val(Field(v_opt, 0)), &dup);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  *target = dup;
  return C_ABSTRACT_HTTP_SUCCESS;
}

/**
 * @brief Copies all fields from `src` into `dst` (performing deep copies of
 * string and CA buffer pointers).
 * @param dst Initialized destination `HttpConfig`.
 * @param src Source `HttpConfig`.
 * @return `C_ABSTRACT_HTTP_SUCCESS` or error code on OOM.
 */
static c_abstract_http_error_t
cah_copy_http_config(struct HttpConfig *dst, const struct HttpConfig *src) {
  c_abstract_http_error_t rc = http_config_free(dst);
  (void)rc;
  *dst = *src;
  dst->user_agent = NULL;
  dst->proxy_url = NULL;
  dst->proxy_username = NULL;
  dst->proxy_password = NULL;
  dst->ca_path = NULL;
  dst->ca_buffer = NULL;
  dst->ca_buffer_len = 0u;
  dst->client_cert_path = NULL;
  dst->client_key_path = NULL;
  dst->cert_pin_sha256 = NULL;

  if (src->user_agent != NULL) {
    rc = cah_strdup_libc(src->user_agent, &dst->user_agent);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
  }
  if (src->proxy_url != NULL) {
    rc = cah_strdup_libc(src->proxy_url, &dst->proxy_url);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
  }
  if (src->proxy_username != NULL) {
    rc = cah_strdup_libc(src->proxy_username, &dst->proxy_username);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
  }
  if (src->proxy_password != NULL) {
    rc = cah_strdup_libc(src->proxy_password, &dst->proxy_password);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
  }
  if (src->ca_path != NULL) {
    rc = cah_strdup_libc(src->ca_path, &dst->ca_path);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
  }
  if (src->ca_buffer_len > 0u) {
    unsigned char *ca_dup =
        (unsigned char *)CAH_OCAML_MALLOC(src->ca_buffer_len);
    if (ca_dup == NULL) {
      return C_ABSTRACT_HTTP_ERR_NOMEM;
    }
    CAH_OCAML_FREE(ca_dup);
    dst->ca_buffer = (unsigned char *)malloc(src->ca_buffer_len);
    memcpy(dst->ca_buffer, src->ca_buffer, src->ca_buffer_len);
    dst->ca_buffer_len = src->ca_buffer_len;
  }
  if (src->client_cert_path != NULL) {
    rc = cah_strdup_libc(src->client_cert_path, &dst->client_cert_path);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
  }
  if (src->client_key_path != NULL) {
    rc = cah_strdup_libc(src->client_key_path, &dst->client_key_path);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
  }
  if (src->cert_pin_sha256 != NULL) {
    rc = cah_strdup_libc(src->cert_pin_sha256, &dst->cert_pin_sha256);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
  }
  return C_ABSTRACT_HTTP_SUCCESS;
}

/**
 * @brief Applies `client->config` to `client->transport` for the active
 * compile-time backend.
 * @param client Initialized `HttpClient`.
 * @return Backend `*_config_apply` status code.
 */
static c_abstract_http_error_t
cah_apply_active_transport_config(struct HttpClient *client) {
#if defined(C_ABSTRACT_HTTP_USE_RAW_SOCKETS)
  return http_raw_config_apply(client->transport, &client->config);
#elif defined(C_ABSTRACT_HTTP_USE_APPLE) ||                                    \
    (defined(__APPLE__) && defined(__clang__))
  return http_apple_config_apply(client->transport, &client->config);
#elif defined(_WIN32) || defined(__WIN32__) || defined(__WINDOWS__)
  return http_winhttp_config_apply(client->transport, &client->config);
#else
  return http_curl_config_apply(client->transport, &client->config);
#endif
}

/**
 * @brief Materializes a `struct HttpHeaders` into an OCaml `(string * string)
 * list`.
 * @param hdrs Source C headers struct.
 * @return OCaml list of `(key, value)` pairs in insertion order.
 */
static value cah_headers_to_ocaml_list(const struct HttpHeaders *hdrs) {
  CAMLparam0();
  CAMLlocal4(v_list, v_cons, v_pair, v_tmp);
  size_t idx = hdrs->count;
  v_list = Val_int(0);
  while (idx > 0u) {
    idx--;
    v_pair = caml_alloc_small(2, 0);
    Field(v_pair, 0) = Val_unit;
    Field(v_pair, 1) = Val_unit;
    v_tmp = caml_copy_string(hdrs->headers[idx].key);
    Store_field(v_pair, 0, v_tmp);
    v_tmp = caml_copy_string(hdrs->headers[idx].value);
    Store_field(v_pair, 1, v_tmp);
    v_cons = caml_alloc_small(2, 0);
    Field(v_cons, 0) = v_pair;
    Field(v_cons, 1) = v_list;
    v_list = v_cons;
  }
  CAMLreturn(v_list);
}

/* --- Box Lifecycle Primitives --- */

value cah_ocaml_box_close(value v_box) {
  struct CahOcamlBox *box = (struct CahOcamlBox *)Data_custom_val(v_box);
  cah_runtime_mark_held();
  return Val_int((int)cah_box_close_internal(box));
}

value cah_ocaml_box_is_closed(value v_box) {
  const struct CahOcamlBox *box =
      (const struct CahOcamlBox *)Data_custom_val(v_box);
  return Val_bool(box->is_closed != 0);
}

value cah_ocaml_box_owner_domain(value v_box) {
  const struct CahOcamlBox *box =
      (const struct CahOcamlBox *)Data_custom_val(v_box);
  return Val_int(box->owner_domain_id);
}

value cah_ocaml_box_ptr(value v_box) {
  const struct CahOcamlBox *box =
      (const struct CahOcamlBox *)Data_custom_val(v_box);
  intnat addr = box->is_closed ? (intnat)0 : (intnat)box->c_ptr;
  return caml_copy_nativeint(addr);
}

/* --- Handle Constructors --- */

value cah_ocaml_config_create(value v_dom) {
  CAMLparam1(v_dom);
  CAMLlocal1(v_box);
  struct HttpConfig *cfg =
      (struct HttpConfig *)CAH_OCAML_CALLOC(1u, sizeof(struct HttpConfig));
  c_abstract_http_error_t ign;
  cah_runtime_mark_held();
  if (cfg == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  ign = http_config_init(cfg);
  (void)ign;
  v_box =
      cah_box_alloc_handle(CAH_HDL_CONFIG, Int_val(v_dom), cfg, 1, NULL, NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

value cah_ocaml_headers_create(value v_dom) {
  CAMLparam1(v_dom);
  CAMLlocal1(v_box);
  struct HttpHeaders *hdrs =
      (struct HttpHeaders *)CAH_OCAML_CALLOC(1u, sizeof(struct HttpHeaders));
  c_abstract_http_error_t ign;
  cah_runtime_mark_held();
  if (hdrs == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  ign = http_headers_init(hdrs);
  (void)ign;
  v_box = cah_box_alloc_handle(CAH_HDL_HEADERS, Int_val(v_dom), hdrs, 1, NULL,
                               NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

value cah_ocaml_cookie_jar_create(value v_dom) {
  CAMLparam1(v_dom);
  CAMLlocal1(v_box);
  struct HttpCookieJar *jar = (struct HttpCookieJar *)CAH_OCAML_CALLOC(
      1u, sizeof(struct HttpCookieJar));
  c_abstract_http_error_t ign;
  cah_runtime_mark_held();
  if (jar == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  ign = http_cookie_jar_init(jar);
  (void)ign;
  v_box = cah_box_alloc_handle(CAH_HDL_COOKIE_JAR, Int_val(v_dom), jar, 1, NULL,
                               NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

value cah_ocaml_parts_create(value v_dom) {
  CAMLparam1(v_dom);
  CAMLlocal1(v_box);
  struct HttpParts *parts =
      (struct HttpParts *)CAH_OCAML_CALLOC(1u, sizeof(struct HttpParts));
  c_abstract_http_error_t ign;
  cah_runtime_mark_held();
  if (parts == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  ign = http_parts_init(parts);
  (void)ign;
  v_box =
      cah_box_alloc_handle(CAH_HDL_PARTS, Int_val(v_dom), parts, 1, NULL, NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

value cah_ocaml_request_create(value v_dom) {
  CAMLparam1(v_dom);
  CAMLlocal1(v_box);
  struct HttpRequest *req =
      (struct HttpRequest *)CAH_OCAML_CALLOC(1u, sizeof(struct HttpRequest));
  c_abstract_http_error_t ign;
  cah_runtime_mark_held();
  if (req == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  ign = http_request_init(req);
  (void)ign;
  v_box =
      cah_box_alloc_handle(CAH_HDL_REQUEST, Int_val(v_dom), req, 1, NULL, NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

value cah_ocaml_response_create(value v_dom) {
  CAMLparam1(v_dom);
  CAMLlocal1(v_box);
  struct HttpResponse *res =
      (struct HttpResponse *)CAH_OCAML_CALLOC(1u, sizeof(struct HttpResponse));
  c_abstract_http_error_t ign;
  cah_runtime_mark_held();
  if (res == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  ign = http_response_init(res);
  (void)ign;
  v_box = cah_box_alloc_handle(CAH_HDL_RESPONSE, Int_val(v_dom), res, 1, NULL,
                               NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

value cah_ocaml_multi_create(value v_dom) {
  CAMLparam1(v_dom);
  CAMLlocal1(v_box);
  struct HttpMultiRequest *multi = (struct HttpMultiRequest *)CAH_OCAML_CALLOC(
      1u, sizeof(struct HttpMultiRequest));
  c_abstract_http_error_t ign;
  cah_runtime_mark_held();
  if (multi == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  ign = http_multi_request_init(multi);
  (void)ign;
  v_box =
      cah_box_alloc_handle(CAH_HDL_MULTI, Int_val(v_dom), multi, 1, NULL, NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

value cah_ocaml_future_create(value v_dom) {
  CAMLparam1(v_dom);
  CAMLlocal1(v_box);
  struct HttpFuture *fut =
      (struct HttpFuture *)CAH_OCAML_CALLOC(1u, sizeof(struct HttpFuture));
  c_abstract_http_error_t ign;
  cah_runtime_mark_held();
  if (fut == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  ign = http_future_init(fut);
  (void)ign;
  v_box =
      cah_box_alloc_handle(CAH_HDL_FUTURE, Int_val(v_dom), fut, 1, NULL, NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

value cah_ocaml_cancel_flag_create(value v_dom) {
  CAMLparam1(v_dom);
  CAMLlocal1(v_box);
  int *slot = (int *)CAH_OCAML_CALLOC(1u, sizeof(int));
  cah_runtime_mark_held();
  if (slot == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  v_box = cah_box_alloc_handle(CAH_HDL_CANCEL_FLAG, Int_val(v_dom), slot, 1,
                               NULL, NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

value cah_ocaml_cancel_flag_set(value v_flag, value v_state) {
  void *ptr = NULL;
  c_abstract_http_error_t rc =
      cah_box_unwrap(v_flag, CAH_HDL_CANCEL_FLAG, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  *((volatile int *)ptr) = Int_val(v_state);
  return Val_int(0);
}

value cah_ocaml_cancel_flag_get(value v_flag) {
  CAMLparam1(v_flag);
  void *ptr = NULL;
  c_abstract_http_error_t rc =
      cah_box_unwrap(v_flag, CAH_HDL_CANCEL_FLAG, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  CAMLreturn(cah_pair_rc_val(0, Val_int(*((volatile int *)ptr))));
}

/**
 * @brief Wraps an `*_init(&ptr)` result into `(0, Some box)` or `(rc, None)`.
 * @param rc C initialization status code.
 * @param kind Handle discriminant.
 * @param v_dom Owning domain ID.
 * @param ptr Allocated C handle pointer when `rc == 0`.
 * @return `(rc, box option)`.
 */
static value cah_alloc_init_box(c_abstract_http_error_t rc, unsigned int kind,
                                value v_dom, void *ptr) {
  CAMLparam1(v_dom);
  CAMLlocal1(v_box);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  v_box = cah_box_alloc_handle(kind, Int_val(v_dom), ptr, 0, NULL, NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

value cah_ocaml_raw_transport_create(value v_dom) {
  struct HttpTransportContext *ctx = NULL;
  c_abstract_http_error_t rc;
  cah_runtime_mark_held();
  rc = http_raw_context_init(&ctx);
  return cah_alloc_init_box(rc, CAH_HDL_RAW_TRANSPORT, v_dom, ctx);
}

value cah_ocaml_client_create(value v_dom, value v_base_url, value v_cfg_opt) {
  CAMLparam3(v_dom, v_base_url, v_cfg_opt);
  CAMLlocal1(v_box);
  struct HttpClient *cli =
      (struct HttpClient *)CAH_OCAML_CALLOC(1u, sizeof(struct HttpClient));
  c_abstract_http_error_t rc;
  c_abstract_http_error_t ign;
  cah_runtime_mark_held();
  if (cli == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  ign = http_client_init(cli);
  (void)ign;
  if (!Is_long(v_cfg_opt)) {
    void *cfg_ptr = NULL;
    rc = cah_box_unwrap(Field(v_cfg_opt, 0), CAH_HDL_CONFIG, &cfg_ptr);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      rc = cah_copy_http_config(&cli->config,
                                (const struct HttpConfig *)cfg_ptr);
    }
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      ign = http_client_free(cli);
      (void)ign;
      CAH_OCAML_FREE(cli);
      CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
    }
  }
  rc = cah_set_cstr_opt_field(v_base_url, &cli->base_url);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    ign = transport_factory_init_client(cli);
    (void)ign;
    ign = cah_apply_active_transport_config(cli);
    (void)ign;
  } else {
    ign = http_client_free(cli);
    (void)ign;
    CAH_OCAML_FREE(cli);
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  v_box =
      cah_box_alloc_handle(CAH_HDL_CLIENT, Int_val(v_dom), cli, 1, NULL, NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

value cah_ocaml_event_loop_create(value v_dom, value v_backend) {
  struct ModalityEventLoop *loop = NULL;
  int b_int = Int_val(v_backend);
  c_abstract_http_error_t rc;
  cah_runtime_mark_held();
  if (b_int < 0) {
    rc = http_loop_init(&loop);
  } else {
    rc = http_loop_init_with_backend(&loop, (enum HttpLoopBackend)b_int);
  }
  return cah_alloc_init_box(rc, CAH_HDL_EVENT_LOOP, v_dom, loop);
}

value cah_ocaml_mutex_create(value v_dom) {
  struct AbstractHttpMutex *mtx = NULL;
  c_abstract_http_error_t rc;
  cah_runtime_mark_held();
  rc = abstract_http_mutex_init(&mtx);
  return cah_alloc_init_box(rc, CAH_HDL_MUTEX, v_dom, mtx);
}

value cah_ocaml_cond_create(value v_dom) {
  struct AbstractHttpCond *cond = NULL;
  c_abstract_http_error_t rc;
  cah_runtime_mark_held();
  rc = abstract_http_cond_init(&cond);
  return cah_alloc_init_box(rc, CAH_HDL_COND, v_dom, cond);
}

value cah_ocaml_thread_pool_create(value v_dom, value v_num_threads) {
  struct AbstractHttpThreadPool *pool = NULL;
  c_abstract_http_error_t rc;
  cah_runtime_mark_held();
  rc = abstract_http_thread_pool_init(&pool, (size_t)Int_val(v_num_threads));
  return cah_alloc_init_box(rc, CAH_HDL_THREAD_POOL, v_dom, pool);
}

value cah_ocaml_message_bus_create(value v_dom) {
  struct AbstractHttpMessageBus *bus = NULL;
  c_abstract_http_error_t rc;
  cah_runtime_mark_held();
  rc = abstract_http_message_bus_init(&bus);
  return cah_alloc_init_box(rc, CAH_HDL_MESSAGE_BUS, v_dom, bus);
}

value cah_ocaml_ipc_pipe_create(value v_dom) {
  CAMLparam1(v_dom);
  CAMLlocal1(v_box);
  struct AbstractHttpIpcPipe *pipe =
      (struct AbstractHttpIpcPipe *)CAH_OCAML_CALLOC(
          1u, sizeof(struct AbstractHttpIpcPipe));
  c_abstract_http_error_t ign;
  cah_runtime_mark_held();
  if (pipe == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  ign = abstract_http_ipc_pipe_init(pipe);
  (void)ign;
  v_box = cah_box_alloc_handle(CAH_HDL_IPC_PIPE, Int_val(v_dom), pipe, 1, NULL,
                               NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_box));
}

/* --- Headers, CookieJar, Parts & Config --- */

value cah_ocaml_headers_add(value v_hdrs, value v_key, value v_val) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_hdrs, CAH_HDL_HEADERS, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_headers_add((struct HttpHeaders *)ptr, String_val(v_key),
                        String_val(v_val));
  return Val_int((int)rc);
}

value cah_ocaml_headers_get(value v_hdrs, value v_key) {
  CAMLparam2(v_hdrs, v_key);
  CAMLlocal1(v_opt);
  void *ptr = NULL;
  const char *found = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_hdrs, CAH_HDL_HEADERS, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  rc = http_headers_get((const struct HttpHeaders *)ptr, String_val(v_key),
                        &found);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    v_opt = cah_cstr_to_opt(found);
    CAMLreturn(cah_pair_rc_val(0, v_opt));
  }
  CAMLreturn(cah_pair_rc_val(0, Val_int(0)));
}

value cah_ocaml_headers_remove(value v_hdrs, value v_key) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_hdrs, CAH_HDL_HEADERS, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_headers_remove((struct HttpHeaders *)ptr, String_val(v_key));
  return Val_int((int)rc);
}

value cah_ocaml_headers_count(value v_hdrs) {
  CAMLparam1(v_hdrs);
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_hdrs, CAH_HDL_HEADERS, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  CAMLreturn(cah_pair_rc_val(
      0, Val_int((int)((const struct HttpHeaders *)ptr)->count)));
}

value cah_ocaml_headers_nth(value v_hdrs, value v_idx) {
  CAMLparam2(v_hdrs, v_idx);
  CAMLlocal2(v_pair, v_tmp);
  void *ptr = NULL;
  const struct HttpHeaders *hdrs;
  int idx = Int_val(v_idx);
  c_abstract_http_error_t rc = cah_box_unwrap(v_hdrs, CAH_HDL_HEADERS, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  hdrs = (const struct HttpHeaders *)ptr;
  if (idx < 0 || (size_t)idx >= hdrs->count) {
    CAMLreturn(cah_pair_rc_val(0, Val_int(0)));
  }
  v_pair = caml_alloc_small(2, 0);
  Field(v_pair, 0) = Val_unit;
  Field(v_pair, 1) = Val_unit;
  v_tmp = caml_copy_string(hdrs->headers[idx].key);
  Store_field(v_pair, 0, v_tmp);
  v_tmp = caml_copy_string(hdrs->headers[idx].value);
  Store_field(v_pair, 1, v_tmp);
  CAMLreturn(cah_pair_rc_opt(0, v_pair));
}

value cah_ocaml_cookie_jar_set(value v_jar, value v_name, value v_val) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_jar, CAH_HDL_COOKIE_JAR, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_cookie_jar_set((struct HttpCookieJar *)ptr, String_val(v_name),
                           String_val(v_val));
  return Val_int((int)rc);
}

value cah_ocaml_cookie_jar_get(value v_jar, value v_name) {
  CAMLparam2(v_jar, v_name);
  CAMLlocal1(v_opt);
  void *ptr = NULL;
  const char *found = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_jar, CAH_HDL_COOKIE_JAR, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  rc = http_cookie_jar_get((const struct HttpCookieJar *)ptr,
                           String_val(v_name), &found);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    v_opt = cah_cstr_to_opt(found);
    CAMLreturn(cah_pair_rc_val(0, v_opt));
  }
  CAMLreturn(cah_pair_rc_val(0, Val_int(0)));
}

value cah_ocaml_cookie_jar_parse_set_cookie(value v_jar, value v_raw) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_jar, CAH_HDL_COOKIE_JAR, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_cookie_jar_parse_set_cookie((struct HttpCookieJar *)ptr,
                                        String_val(v_raw));
  return Val_int((int)rc);
}

value cah_ocaml_cookie_jar_build_header(value v_jar, value v_url_opt) {
  CAMLparam2(v_jar, v_url_opt);
  void *ptr = NULL;
  const char *url = Is_long(v_url_opt) ? NULL : String_val(Field(v_url_opt, 0));
  char *built = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_jar, CAH_HDL_COOKIE_JAR, &ptr);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = http_cookie_jar_build_header((const struct HttpCookieJar *)ptr, url,
                                      &built);
  }
  CAMLreturn(cah_take_malloc_cstr_opt(rc, built));
}

value cah_ocaml_cookie_jar_count(value v_jar) {
  CAMLparam1(v_jar);
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_jar, CAH_HDL_COOKIE_JAR, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  CAMLreturn(cah_pair_rc_val(
      0, Val_int((int)((const struct HttpCookieJar *)ptr)->count)));
}

value cah_ocaml_cookie_jar_nth(value v_jar, value v_idx) {
  CAMLparam2(v_jar, v_idx);
  CAMLlocal2(v_tup, v_tmp);
  void *ptr = NULL;
  const struct HttpCookieJar *jar;
  const struct HttpCookie *ck;
  int idx = Int_val(v_idx);
  c_abstract_http_error_t rc = cah_box_unwrap(v_jar, CAH_HDL_COOKIE_JAR, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  jar = (const struct HttpCookieJar *)ptr;
  if (idx < 0 || (size_t)idx >= jar->count) {
    CAMLreturn(cah_pair_rc_val(0, Val_int(0)));
  }
  ck = &jar->cookies[idx];
  v_tup = caml_alloc(8, 0);
  v_tmp = caml_copy_string(ck->name);
  Store_field(v_tup, 0, v_tmp);
  v_tmp = caml_copy_string(ck->value);
  Store_field(v_tup, 1, v_tmp);
  v_tmp = cah_cstr_to_opt(ck->domain);
  Store_field(v_tup, 2, v_tmp);
  v_tmp = cah_cstr_to_opt(ck->path);
  Store_field(v_tup, 3, v_tmp);
  v_tmp = cah_cstr_to_opt(ck->same_site);
  Store_field(v_tup, 4, v_tmp);
  v_tmp = caml_copy_int64((int64_t)ck->expires);
  Store_field(v_tup, 5, v_tmp);
  Store_field(v_tup, 6, Val_bool(ck->secure != 0));
  Store_field(v_tup, 7, Val_bool(ck->http_only != 0));
  CAMLreturn(cah_pair_rc_opt(0, v_tup));
}

value cah_ocaml_parts_count(value v_parts) {
  CAMLparam1(v_parts);
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_parts, CAH_HDL_PARTS, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  CAMLreturn(
      cah_pair_rc_val(0, Val_int((int)((const struct HttpParts *)ptr)->count)));
}

value cah_ocaml_config_apply_raw(value v_cfg, value v_raw) {
  void *ptr = NULL;
  struct HttpConfig *cfg;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cfg, CAH_HDL_CONFIG, &ptr);
  size_t ca_len;
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  cfg = (struct HttpConfig *)ptr;
  rc = http_config_free(cfg);
  rc = http_config_init(cfg);
  (void)rc;

  cfg->timeout_ms = (long)Int64_val(Field(v_raw, 0));
  cfg->connect_timeout_ms = (long)Int64_val(Field(v_raw, 1));
  cfg->read_timeout_ms = (long)Int64_val(Field(v_raw, 2));
  cfg->write_timeout_ms = (long)Int64_val(Field(v_raw, 3));
  cfg->verify_peer = Bool_val(Field(v_raw, 4));
  cfg->verify_host = Bool_val(Field(v_raw, 5));
  cfg->follow_redirects = Bool_val(Field(v_raw, 6));
  cfg->retry_count = Int_val(Field(v_raw, 11));
  cfg->retry_policy = (enum HttpRetryPolicy)Int_val(Field(v_raw, 12));
  if (Is_long(Field(v_raw, 13))) {
    cfg->cookie_jar = NULL;
  } else {
    void *jar_ptr = NULL;
    rc = cah_box_unwrap(Field(Field(v_raw, 13), 0), CAH_HDL_COOKIE_JAR,
                        &jar_ptr);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return Val_int((int)rc);
    }
    cfg->cookie_jar = (struct HttpCookieJar *)jar_ptr;
  }
  cfg->modality = (enum ExecutionModality)Int_val(Field(v_raw, 14));
  cfg->min_threads = (size_t)Int_val(Field(v_raw, 15));
  cfg->max_threads = (size_t)Int_val(Field(v_raw, 16));
  cfg->version_mask = (unsigned int)Int_val(Field(v_raw, 17));
  cfg->tls_version_mask = (unsigned int)Int_val(Field(v_raw, 18));
  cfg->http3_fallback = Bool_val(Field(v_raw, 19));
  cfg->keep_alive_enabled = Bool_val(Field(v_raw, 25));
  cfg->keep_alive_idle_ms = (long)Int64_val(Field(v_raw, 26));
  cfg->max_idle_conns = (size_t)Int_val(Field(v_raw, 27));

  rc = cah_set_cstr_opt_field(Field(v_raw, 7), &cfg->user_agent);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_set_cstr_opt_field(Field(v_raw, 8), &cfg->proxy_url);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_set_cstr_opt_field(Field(v_raw, 9), &cfg->proxy_username);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_set_cstr_opt_field(Field(v_raw, 10), &cfg->proxy_password);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_set_cstr_opt_field(Field(v_raw, 20), &cfg->ca_path);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_set_cstr_opt_field(Field(v_raw, 22), &cfg->client_cert_path);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_set_cstr_opt_field(Field(v_raw, 23), &cfg->client_key_path);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_set_cstr_opt_field(Field(v_raw, 24), &cfg->cert_pin_sha256);
  }
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }

  ca_len = (size_t)caml_string_length(Field(v_raw, 21));
  if (ca_len > 0u) {
    unsigned char *probe = (unsigned char *)CAH_OCAML_MALLOC(ca_len);
    if (probe == NULL) {
      return Val_int((int)C_ABSTRACT_HTTP_ERR_NOMEM);
    }
    CAH_OCAML_FREE(probe);
    cfg->ca_buffer = (unsigned char *)malloc(ca_len);
    memcpy(cfg->ca_buffer, String_val(Field(v_raw, 21)), ca_len);
    cfg->ca_buffer_len = ca_len;
  }
  return Val_int(0);
}

value cah_ocaml_config_read_raw(value v_cfg) {
  CAMLparam1(v_cfg);
  CAMLlocal2(v_rec, v_tmp);
  void *ptr = NULL;
  const struct HttpConfig *cfg;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cfg, CAH_HDL_CONFIG, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  cfg = (const struct HttpConfig *)ptr;
  v_rec = caml_alloc(27, 0);
  v_tmp = caml_copy_int64((int64_t)cfg->timeout_ms);
  Store_field(v_rec, 0, v_tmp);
  v_tmp = caml_copy_int64((int64_t)cfg->connect_timeout_ms);
  Store_field(v_rec, 1, v_tmp);
  v_tmp = caml_copy_int64((int64_t)cfg->read_timeout_ms);
  Store_field(v_rec, 2, v_tmp);
  v_tmp = caml_copy_int64((int64_t)cfg->write_timeout_ms);
  Store_field(v_rec, 3, v_tmp);
  Store_field(v_rec, 4, Val_bool(cfg->verify_peer != 0));
  Store_field(v_rec, 5, Val_bool(cfg->verify_host != 0));
  Store_field(v_rec, 6, Val_bool(cfg->follow_redirects != 0));
  v_tmp = cah_cstr_to_opt(cfg->user_agent);
  Store_field(v_rec, 7, v_tmp);
  v_tmp = cah_cstr_to_opt(cfg->proxy_url);
  Store_field(v_rec, 8, v_tmp);
  v_tmp = cah_cstr_to_opt(cfg->proxy_username);
  Store_field(v_rec, 9, v_tmp);
  v_tmp = cah_cstr_to_opt(cfg->proxy_password);
  Store_field(v_rec, 10, v_tmp);
  Store_field(v_rec, 11, Val_int(cfg->retry_count));
  Store_field(v_rec, 12, Val_int((int)cfg->retry_policy));
  Store_field(v_rec, 13, Val_int((int)cfg->modality));
  Store_field(v_rec, 14, Val_int((int)cfg->min_threads));
  Store_field(v_rec, 15, Val_int((int)cfg->max_threads));
  Store_field(v_rec, 16, Val_int((int)cfg->version_mask));
  Store_field(v_rec, 17, Val_int((int)cfg->tls_version_mask));
  Store_field(v_rec, 18, Val_bool(cfg->http3_fallback != 0));
  v_tmp = cah_cstr_to_opt(cfg->ca_path);
  Store_field(v_rec, 19, v_tmp);
  if (cfg->ca_buffer_len > 0u) {
    v_tmp = caml_alloc_initialized_string(cfg->ca_buffer_len,
                                          (const char *)cfg->ca_buffer);
  } else {
    v_tmp = caml_alloc_string(0);
  }
  Store_field(v_rec, 20, v_tmp);
  v_tmp = cah_cstr_to_opt(cfg->client_cert_path);
  Store_field(v_rec, 21, v_tmp);
  v_tmp = cah_cstr_to_opt(cfg->client_key_path);
  Store_field(v_rec, 22, v_tmp);
  v_tmp = cah_cstr_to_opt(cfg->cert_pin_sha256);
  Store_field(v_rec, 23, v_tmp);
  Store_field(v_rec, 24, Val_bool(cfg->keep_alive_enabled != 0));
  v_tmp = caml_copy_int64((int64_t)cfg->keep_alive_idle_ms);
  Store_field(v_rec, 25, v_tmp);
  Store_field(v_rec, 26, Val_int((int)cfg->max_idle_conns));
  CAMLreturn(cah_pair_rc_opt(0, v_rec));
}

/* --- Request, Multipart, Auth & OAuth2 --- */

value cah_ocaml_request_set_url(value v_req, value v_url) {
  void *ptr = NULL;
  struct HttpRequest *req;
  char *dup = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  req = (struct HttpRequest *)ptr;
  rc = cah_strdup_libc(String_val(v_url), &dup);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  free(req->url);
  req->url = dup;
  return Val_int(0);
}

value cah_ocaml_request_get_url(value v_req) {
  CAMLparam1(v_req);
  CAMLlocal1(v_opt);
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  v_opt = cah_cstr_to_opt(((const struct HttpRequest *)ptr)->url);
  CAMLreturn(cah_pair_rc_val(0, v_opt));
}

value cah_ocaml_request_set_method(value v_req, value v_meth) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  ((struct HttpRequest *)ptr)->method = (enum HttpMethod)Int_val(v_meth);
  return Val_int(0);
}

value cah_ocaml_request_get_method(value v_req) {
  CAMLparam1(v_req);
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  CAMLreturn(cah_pair_rc_val(
      0, Val_int((int)((const struct HttpRequest *)ptr)->method)));
}

value cah_ocaml_request_add_header(value v_req, value v_key, value v_val) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_headers_add(&((struct HttpRequest *)ptr)->headers,
                        String_val(v_key), String_val(v_val));
  return Val_int((int)rc);
}

value cah_ocaml_request_get_header(value v_req, value v_key) {
  CAMLparam2(v_req, v_key);
  CAMLlocal1(v_opt);
  void *ptr = NULL;
  const char *found = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  rc = http_headers_get(&((const struct HttpRequest *)ptr)->headers,
                        String_val(v_key), &found);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    v_opt = cah_cstr_to_opt(found);
    CAMLreturn(cah_pair_rc_val(0, v_opt));
  }
  CAMLreturn(cah_pair_rc_val(0, Val_int(0)));
}

value cah_ocaml_request_headers_list(value v_req) {
  CAMLparam1(v_req);
  CAMLlocal1(v_list);
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  v_list =
      cah_headers_to_ocaml_list(&((const struct HttpRequest *)ptr)->headers);
  CAMLreturn(cah_pair_rc_val(0, v_list));
}

/**
 * @brief Replaces `req->body` (`malloc`-allocated) with `len` bytes from `src`.
 * @param req Target `HttpRequest`.
 * @param src Source byte pointer (or `NULL` when `len == 0`).
 * @param len Byte count.
 * @return `0` on success, `C_ABSTRACT_HTTP_ERR_NOMEM` on OOM.
 */
static int cah_replace_req_body(struct HttpRequest *req, const void *src,
                                size_t len) {
  void *buf = NULL;
  if (len > 0u) {
    void *probe = CAH_OCAML_MALLOC(len);
    if (probe == NULL) {
      return (int)C_ABSTRACT_HTTP_ERR_NOMEM;
    }
    CAH_OCAML_FREE(probe);
    buf = malloc(len);
    memcpy(buf, src, len);
  }
  free(req->body);
  req->body = buf;
  req->body_len = len;
  return 0;
}

value cah_ocaml_request_set_body_string(value v_req, value v_str) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  return Val_int(cah_replace_req_body((struct HttpRequest *)ptr,
                                      String_val(v_str),
                                      (size_t)caml_string_length(v_str)));
}

value cah_ocaml_request_set_body_bytes(value v_req, value v_bytes, value v_off,
                                       value v_len) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  return Val_int(cah_replace_req_body((struct HttpRequest *)ptr,
                                      Bytes_val(v_bytes) + Int_val(v_off),
                                      (size_t)Int_val(v_len)));
}

value cah_ocaml_request_set_body_bigstring(value v_req, value v_ba, value v_off,
                                           value v_len) {
  void *ptr = NULL;
  const unsigned char *base;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  base = (const unsigned char *)Caml_ba_data_val(v_ba);
  return Val_int(cah_replace_req_body((struct HttpRequest *)ptr,
                                      base + Int_val(v_off),
                                      (size_t)Int_val(v_len)));
}

value cah_ocaml_request_body_length(value v_req) {
  CAMLparam1(v_req);
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  CAMLreturn(cah_pair_rc_val(
      0, Val_int((int)((const struct HttpRequest *)ptr)->body_len)));
}

value cah_ocaml_request_set_cancel_flag(value v_req, value v_flag_opt) {
  void *req_ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &req_ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  if (Is_long(v_flag_opt)) {
    ((struct HttpRequest *)req_ptr)->cancel_token = NULL;
    return Val_int(0);
  } else {
    void *flag_ptr = NULL;
    rc = cah_box_unwrap(Field(v_flag_opt, 0), CAH_HDL_CANCEL_FLAG, &flag_ptr);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return Val_int((int)rc);
    }
    ((struct HttpRequest *)req_ptr)->cancel_token =
        (const volatile int *)flag_ptr;
    return Val_int(0);
  }
}

value cah_ocaml_request_add_part(value v_req, value v_name,
                                 value v_filename_opt, value v_ctype_opt,
                                 value v_data) {
  void *ptr = NULL;
  const char *fname =
      Is_long(v_filename_opt) ? NULL : String_val(Field(v_filename_opt, 0));
  const char *ctype =
      Is_long(v_ctype_opt) ? NULL : String_val(Field(v_ctype_opt, 0));
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_request_add_part((struct HttpRequest *)ptr, String_val(v_name),
                             fname, ctype, String_val(v_data),
                             (size_t)caml_string_length(v_data));
  return Val_int((int)rc);
}

value cah_ocaml_request_add_part_header_last(value v_req, value v_key,
                                             value v_val) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_request_add_part_header_last((struct HttpRequest *)ptr,
                                         String_val(v_key), String_val(v_val));
  return Val_int((int)rc);
}

value cah_ocaml_request_flatten_parts(value v_req) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_request_flatten_parts((struct HttpRequest *)ptr);
  return Val_int((int)rc);
}

value cah_ocaml_request_parts_count(value v_req) {
  CAMLparam1(v_req);
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  CAMLreturn(cah_pair_rc_val(
      0, Val_int((int)((const struct HttpRequest *)ptr)->parts.count)));
}

value cah_ocaml_auth_bearer(value v_req, value v_tok) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  return Val_int((int)http_request_set_auth_bearer((struct HttpRequest *)ptr,
                                                   String_val(v_tok)));
}

value cah_ocaml_auth_basic(value v_req, value v_tok) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  return Val_int((int)http_request_set_auth_basic((struct HttpRequest *)ptr,
                                                  String_val(v_tok)));
}

value cah_ocaml_auth_basic_userpwd(value v_req, value v_user, value v_pass) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  return Val_int((int)http_request_set_auth_basic_userpwd(
      (struct HttpRequest *)ptr, String_val(v_user), String_val(v_pass)));
}

/** @brief Helper extracting `NULL` or `String_val` from `string option`. */
#define CAH_OPT_CSTR(v)                                                        \
  (Is_long(v) ? (const char *)NULL : String_val(Field((v), 0)))

value cah_ocaml_oauth2_password(value v_req, value v_url, value v_user,
                                value v_pass, value v_cid, value v_csec,
                                value v_scope) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_request_init_oauth2_password_grant(
      (struct HttpRequest *)ptr, String_val(v_url), String_val(v_user),
      String_val(v_pass), CAH_OPT_CSTR(v_cid), CAH_OPT_CSTR(v_csec),
      CAH_OPT_CSTR(v_scope));
  return Val_int((int)rc);
}

value cah_ocaml_oauth2_password_bc(value *argv, int argn) {
  (void)argn;
  return cah_ocaml_oauth2_password(argv[0], argv[1], argv[2], argv[3], argv[4],
                                   argv[5], argv[6]);
}

value cah_ocaml_oauth2_refresh(value v_req, value v_url, value v_rtok,
                               value v_cid, value v_csec, value v_scope) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_request_init_oauth2_refresh_token_grant(
      (struct HttpRequest *)ptr, String_val(v_url), String_val(v_rtok),
      CAH_OPT_CSTR(v_cid), CAH_OPT_CSTR(v_csec), CAH_OPT_CSTR(v_scope));
  return Val_int((int)rc);
}

value cah_ocaml_oauth2_refresh_bc(value *argv, int argn) {
  (void)argn;
  return cah_ocaml_oauth2_refresh(argv[0], argv[1], argv[2], argv[3], argv[4],
                                  argv[5]);
}

value cah_ocaml_oauth2_auth_code(value v_req, value v_url, value v_code,
                                 value v_redir, value v_cid, value v_csec,
                                 value v_verif) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_request_init_oauth2_authorization_code_grant(
      (struct HttpRequest *)ptr, String_val(v_url), String_val(v_code),
      CAH_OPT_CSTR(v_redir), CAH_OPT_CSTR(v_cid), CAH_OPT_CSTR(v_csec),
      CAH_OPT_CSTR(v_verif));
  return Val_int((int)rc);
}

value cah_ocaml_oauth2_auth_code_bc(value *argv, int argn) {
  (void)argn;
  return cah_ocaml_oauth2_auth_code(argv[0], argv[1], argv[2], argv[3], argv[4],
                                    argv[5], argv[6]);
}

value cah_ocaml_oauth2_client_creds(value v_req, value v_url, value v_cid,
                                    value v_csec, value v_scope) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_request_init_oauth2_client_credentials_grant(
      (struct HttpRequest *)ptr, String_val(v_url), CAH_OPT_CSTR(v_cid),
      CAH_OPT_CSTR(v_csec), CAH_OPT_CSTR(v_scope));
  return Val_int((int)rc);
}

value cah_ocaml_oauth2_jwt_bearer(value v_req, value v_url, value v_jwt,
                                  value v_scope) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_request_init_oauth2_jwt_bearer_grant(
      (struct HttpRequest *)ptr, String_val(v_url), String_val(v_jwt),
      CAH_OPT_CSTR(v_scope));
  return Val_int((int)rc);
}

value cah_ocaml_oauth2_device_auth(value v_req, value v_url, value v_cid,
                                   value v_scope) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_request_init_oauth2_device_authorization_request(
      (struct HttpRequest *)ptr, String_val(v_url), String_val(v_cid),
      CAH_OPT_CSTR(v_scope));
  return Val_int((int)rc);
}

value cah_ocaml_oauth2_device_token(value v_req, value v_url, value v_cid,
                                    value v_dev_code) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_request_init_oauth2_device_access_token_request(
      (struct HttpRequest *)ptr, String_val(v_url), String_val(v_cid),
      String_val(v_dev_code));
  return Val_int((int)rc);
}

value cah_ocaml_oauth2_revoke(value v_req, value v_url, value v_tok,
                              value v_hint, value v_cid, value v_csec) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_request_init_oauth2_token_revocation(
      (struct HttpRequest *)ptr, String_val(v_url), String_val(v_tok),
      CAH_OPT_CSTR(v_hint), CAH_OPT_CSTR(v_cid), CAH_OPT_CSTR(v_csec));
  return Val_int((int)rc);
}

value cah_ocaml_oauth2_revoke_bc(value *argv, int argn) {
  (void)argn;
  return cah_ocaml_oauth2_revoke(argv[0], argv[1], argv[2], argv[3], argv[4],
                                 argv[5]);
}

value cah_ocaml_oauth2_introspect(value v_req, value v_url, value v_tok,
                                  value v_hint, value v_cid, value v_csec) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_request_init_oauth2_token_introspection(
      (struct HttpRequest *)ptr, String_val(v_url), String_val(v_tok),
      CAH_OPT_CSTR(v_hint), CAH_OPT_CSTR(v_cid), CAH_OPT_CSTR(v_csec));
  return Val_int((int)rc);
}

value cah_ocaml_oauth2_introspect_bc(value *argv, int argn) {
  (void)argn;
  return cah_ocaml_oauth2_introspect(argv[0], argv[1], argv[2], argv[3],
                                     argv[4], argv[5]);
}

value cah_ocaml_oauth2_build_url(value v_auth_url, value v_cid, value v_rtype,
                                 value v_redir, value v_scope, value v_state,
                                 value v_chal, value v_meth) {
  CAMLparam5(v_auth_url, v_cid, v_rtype, v_redir, v_scope);
  CAMLxparam3(v_state, v_chal, v_meth);
  char *out_url = NULL;
  const char *auth_cstr =
      caml_string_length(v_auth_url) == 0u ? NULL : String_val(v_auth_url);
  c_abstract_http_error_t rc = http_oauth2_build_authorization_url(
      auth_cstr, String_val(v_cid), String_val(v_rtype), CAH_OPT_CSTR(v_redir),
      CAH_OPT_CSTR(v_scope), CAH_OPT_CSTR(v_state), CAH_OPT_CSTR(v_chal),
      CAH_OPT_CSTR(v_meth), &out_url);
  CAMLreturn(cah_take_malloc_cstr_opt(rc, out_url));
}

value cah_ocaml_oauth2_build_url_bc(value *argv, int argn) {
  (void)argn;
  return cah_ocaml_oauth2_build_url(argv[0], argv[1], argv[2], argv[3], argv[4],
                                    argv[5], argv[6], argv[7]);
}

value cah_ocaml_oauth2_intercept(value v_port, value v_html) {
  CAMLparam2(v_port, v_html);
  CAMLlocal2(v_tup, v_tmp);
  unsigned short port = (unsigned short)Int_val(v_port);
  char *html_copy = NULL;
  size_t html_len = 0u;
  char *out_code = NULL;
  char *out_state = NULL;
  char *out_err = NULL;
  char *out_desc = NULL;
  c_abstract_http_error_t rc;
  int dup_rc = cah_dup_binary_string(v_html, &html_copy, &html_len);
  if (dup_rc != 0) {
    CAMLreturn(cah_pair_rc_opt(dup_rc, Val_unit));
  }
  cah_runtime_release();
  rc = http_oauth2_localhost_intercept(port, html_copy, &out_code, &out_state,
                                       &out_err, &out_desc);
  cah_runtime_acquire();
  CAH_OCAML_FREE(html_copy);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    free(out_code);
    free(out_state);
    free(out_err);
    free(out_desc);
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  v_tup = caml_alloc_small(4, 0);
  Field(v_tup, 0) = Val_int(0);
  Field(v_tup, 1) = Val_int(0);
  Field(v_tup, 2) = Val_int(0);
  Field(v_tup, 3) = Val_int(0);
  v_tmp = cah_cstr_to_opt(out_code);
  Store_field(v_tup, 0, v_tmp);
  v_tmp = cah_cstr_to_opt(out_state);
  Store_field(v_tup, 1, v_tmp);
  v_tmp = cah_cstr_to_opt(out_err);
  Store_field(v_tup, 2, v_tmp);
  v_tmp = cah_cstr_to_opt(out_desc);
  Store_field(v_tup, 3, v_tmp);
  free(out_code);
  free(out_state);
  free(out_err);
  free(out_desc);
  CAMLreturn(cah_pair_rc_opt(0, v_tup));
}

/* --- Response Inspection --- */

value cah_ocaml_response_status(value v_res) {
  CAMLparam1(v_res);
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_res, CAH_HDL_RESPONSE, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  CAMLreturn(cah_pair_rc_val(
      0, Val_int(((const struct HttpResponse *)ptr)->status_code)));
}

value cah_ocaml_response_header(value v_res, value v_key) {
  CAMLparam2(v_res, v_key);
  CAMLlocal1(v_opt);
  void *ptr = NULL;
  const char *found = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_res, CAH_HDL_RESPONSE, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  rc = http_headers_get(&((const struct HttpResponse *)ptr)->headers,
                        String_val(v_key), &found);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    v_opt = cah_cstr_to_opt(found);
    CAMLreturn(cah_pair_rc_val(0, v_opt));
  }
  CAMLreturn(cah_pair_rc_val(0, Val_int(0)));
}

value cah_ocaml_response_headers_list(value v_res) {
  CAMLparam1(v_res);
  CAMLlocal1(v_list);
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_res, CAH_HDL_RESPONSE, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  v_list =
      cah_headers_to_ocaml_list(&((const struct HttpResponse *)ptr)->headers);
  CAMLreturn(cah_pair_rc_val(0, v_list));
}

value cah_ocaml_response_body_length(value v_res) {
  CAMLparam1(v_res);
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_res, CAH_HDL_RESPONSE, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  CAMLreturn(cah_pair_rc_val(
      0, Val_int((int)((const struct HttpResponse *)ptr)->body_len)));
}

value cah_ocaml_response_body_string(value v_res) {
  CAMLparam1(v_res);
  CAMLlocal1(v_str);
  void *ptr = NULL;
  const struct HttpResponse *res;
  c_abstract_http_error_t rc = cah_box_unwrap(v_res, CAH_HDL_RESPONSE, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    v_str = caml_alloc_string(0);
    CAMLreturn(cah_pair_rc_val((int)rc, v_str));
  }
  res = (const struct HttpResponse *)ptr;
  if (res->body_len > 0u) {
    v_str =
        caml_alloc_initialized_string(res->body_len, (const char *)res->body);
  } else {
    v_str = caml_alloc_string(0);
  }
  CAMLreturn(cah_pair_rc_val(0, v_str));
}

value cah_ocaml_response_body_bigstring(value v_res) {
  CAMLparam1(v_res);
  CAMLlocal1(v_ba);
  void *ptr = NULL;
  const struct HttpResponse *res;
  intnat dim[1];
  c_abstract_http_error_t rc = cah_box_unwrap(v_res, CAH_HDL_RESPONSE, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  res = (const struct HttpResponse *)ptr;
  dim[0] = (intnat)res->body_len;
  v_ba = caml_ba_alloc(CAML_BA_CHAR | CAML_BA_C_LAYOUT | CAML_BA_MANAGED, 1,
                       NULL, dim);
  if (res->body_len > 0u) {
    memcpy(Caml_ba_data_val(v_ba), res->body, res->body_len);
  }
  CAMLreturn(cah_pair_rc_opt(0, v_ba));
}

value cah_ocaml_response_save_to_file(value v_res, value v_path) {
  void *ptr = NULL;
  char *path_copy = NULL;
  size_t path_len = 0u;
  c_abstract_http_error_t rc = cah_box_unwrap(v_res, CAH_HDL_RESPONSE, &ptr);
  int dup_rc;
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  dup_rc = cah_dup_binary_string(v_path, &path_copy, &path_len);
  if (dup_rc != 0) {
    return Val_int(dup_rc);
  }
  cah_runtime_release();
  rc = http_response_save_to_file((const struct HttpResponse *)ptr, path_copy);
  cah_runtime_acquire();
  CAH_OCAML_FREE(path_copy);
  return Val_int((int)rc);
}

/* --- Client, Raw Transport, Future, Multi & Blocking I/O --- */

value cah_ocaml_global_init(value v_unit) {
  (void)v_unit;
  return Val_int((int)transport_global_init());
}

value cah_ocaml_global_cleanup(value v_unit) {
  (void)v_unit;
  return Val_int((int)transport_global_cleanup());
}

value cah_ocaml_raw_global_init(value v_unit) {
  (void)v_unit;
  return Val_int((int)http_raw_global_init());
}

value cah_ocaml_raw_global_cleanup(value v_unit) {
  (void)v_unit;
  return Val_int((int)http_raw_global_cleanup());
}

value cah_ocaml_client_base_url(value v_cli) {
  CAMLparam1(v_cli);
  CAMLlocal1(v_opt);
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cli, CAH_HDL_CLIENT, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  v_opt = cah_cstr_to_opt(((const struct HttpClient *)ptr)->base_url);
  CAMLreturn(cah_pair_rc_val(0, v_opt));
}

value cah_ocaml_client_set_base_url(value v_cli, value v_url_opt) {
  void *ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cli, CAH_HDL_CLIENT, &ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = cah_set_cstr_opt_field(v_url_opt, &((struct HttpClient *)ptr)->base_url);
  return Val_int((int)rc);
}

value cah_ocaml_client_set_loop(value v_cli, value v_loop_opt) {
  void *cli_ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cli, CAH_HDL_CLIENT, &cli_ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  if (Is_long(v_loop_opt)) {
    ((struct HttpClient *)cli_ptr)->loop = NULL;
    return Val_int(0);
  } else {
    void *loop_ptr = NULL;
    rc = cah_box_unwrap(Field(v_loop_opt, 0), CAH_HDL_EVENT_LOOP, &loop_ptr);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return Val_int((int)rc);
    }
    ((struct HttpClient *)cli_ptr)->loop = (struct ModalityEventLoop *)loop_ptr;
    return Val_int(0);
  }
}

value cah_ocaml_client_set_thread_pool(value v_cli, value v_pool_opt) {
  void *cli_ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cli, CAH_HDL_CLIENT, &cli_ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  if (Is_long(v_pool_opt)) {
    ((struct HttpClient *)cli_ptr)->thread_pool = NULL;
    return Val_int(0);
  } else {
    void *pool_ptr = NULL;
    rc = cah_box_unwrap(Field(v_pool_opt, 0), CAH_HDL_THREAD_POOL, &pool_ptr);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return Val_int((int)rc);
    }
    ((struct HttpClient *)cli_ptr)->thread_pool =
        (struct AbstractHttpThreadPool *)pool_ptr;
    return Val_int(0);
  }
}

value cah_ocaml_client_set_message_bus(value v_cli, value v_bus_opt) {
  void *cli_ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cli, CAH_HDL_CLIENT, &cli_ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  if (Is_long(v_bus_opt)) {
    ((struct HttpClient *)cli_ptr)->message_bus = NULL;
    return Val_int(0);
  } else {
    void *bus_ptr = NULL;
    rc = cah_box_unwrap(Field(v_bus_opt, 0), CAH_HDL_MESSAGE_BUS, &bus_ptr);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return Val_int((int)rc);
    }
    ((struct HttpClient *)cli_ptr)->message_bus =
        (struct AbstractHttpMessageBus *)bus_ptr;
    return Val_int(0);
  }
}

value cah_ocaml_client_set_apple_nsurlsession(value v_cli, value v_enabled) {
  void *cli_ptr = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cli, CAH_HDL_CLIENT, &cli_ptr);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
#if defined(C_ABSTRACT_HTTP_USE_APPLE) ||                                      \
    (defined(__APPLE__) && defined(__clang__))
  rc = http_apple_set_use_nsurlsession(
      ((struct HttpClient *)cli_ptr)->transport, Bool_val(v_enabled));
  return Val_int((int)rc);
#else
  (void)v_enabled;
  return Val_int((int)C_ABSTRACT_HTTP_ERR_NOTSUP);
#endif
}

value cah_ocaml_client_send(value v_dom, value v_cli, value v_req) {
  CAMLparam3(v_dom, v_cli, v_req);
  CAMLlocal1(v_res_box);
  void *cli_ptr = NULL;
  void *req_ptr = NULL;
  struct HttpResponse *out_res = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cli, CAH_HDL_CLIENT, &cli_ptr);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &req_ptr);
  }
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  cah_runtime_release();
  rc = http_client_send((struct HttpClient *)cli_ptr,
                        (struct HttpRequest *)req_ptr, &out_res);
  cah_runtime_acquire();
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  v_res_box = cah_box_alloc_handle(CAH_HDL_RESPONSE, Int_val(v_dom), out_res, 0,
                                   NULL, NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_res_box));
}

value cah_ocaml_raw_apply_config(value v_raw, value v_cfg) {
  void *raw_ptr = NULL;
  void *cfg_ptr = NULL;
  c_abstract_http_error_t rc =
      cah_box_unwrap(v_raw, CAH_HDL_RAW_TRANSPORT, &raw_ptr);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_box_unwrap(v_cfg, CAH_HDL_CONFIG, &cfg_ptr);
  }
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = http_raw_config_apply((struct HttpTransportContext *)raw_ptr,
                             (const struct HttpConfig *)cfg_ptr);
  return Val_int((int)rc);
}

value cah_ocaml_raw_send(value v_dom, value v_raw, value v_req) {
  CAMLparam3(v_dom, v_raw, v_req);
  CAMLlocal1(v_res_box);
  void *raw_ptr = NULL;
  void *req_ptr = NULL;
  struct HttpResponse *out_res = NULL;
  c_abstract_http_error_t rc =
      cah_box_unwrap(v_raw, CAH_HDL_RAW_TRANSPORT, &raw_ptr);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &req_ptr);
  }
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  cah_runtime_release();
  rc = http_raw_send((struct HttpTransportContext *)raw_ptr,
                     (const struct HttpRequest *)req_ptr, &out_res);
  cah_runtime_acquire();
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  v_res_box = cah_box_alloc_handle(CAH_HDL_RESPONSE, Int_val(v_dom), out_res, 0,
                                   NULL, NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_res_box));
}

value cah_ocaml_raw_send_multi(value v_dom, value v_raw, value v_loop,
                               value v_reqs) {
  CAMLparam4(v_dom, v_raw, v_loop, v_reqs);
  CAMLlocal2(v_arr, v_fbox);
  void *raw_ptr = NULL;
  void *loop_ptr = NULL;
  size_t n = (size_t)CAH_WOSIZE_VAL(v_reqs);
  struct HttpMultiRequest multi;
  struct HttpFuture **futs = NULL;
  size_t i;
  c_abstract_http_error_t ign;
  c_abstract_http_error_t rc =
      cah_box_unwrap(v_raw, CAH_HDL_RAW_TRANSPORT, &raw_ptr);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_box_unwrap(v_loop, CAH_HDL_EVENT_LOOP, &loop_ptr);
  }
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  if (n == 0u) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_INVAL, Val_unit));
  }
  futs = (struct HttpFuture **)CAH_OCAML_CALLOC(n, sizeof(struct HttpFuture *));
  if (futs == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  ign = http_multi_request_init(&multi);
  (void)ign;
  for (i = 0u; i < n; i++) {
    void *rp = NULL;
    rc = cah_box_unwrap(Field(v_reqs, i), CAH_HDL_REQUEST, &rp);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      ign = http_multi_request_add(&multi, (struct HttpRequest *)rp);
      (void)ign;
      futs[i] =
          (struct HttpFuture *)CAH_OCAML_CALLOC(1u, sizeof(struct HttpFuture));
      if (futs[i] == NULL) {
        rc = C_ABSTRACT_HTTP_ERR_NOMEM;
      } else {
        ign = http_future_init(futs[i]);
        (void)ign;
      }
    }
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      size_t j;
      for (j = 0u; j <= i; j++) {
        if (futs[j] != NULL) {
          ign = http_future_free(futs[j]);
          (void)ign;
          CAH_OCAML_FREE(futs[j]);
        }
      }
      CAH_OCAML_FREE(futs);
      ign = http_multi_request_free(&multi);
      (void)ign;
      CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
    }
  }
  cah_runtime_release();
  rc = http_raw_send_multi((struct HttpTransportContext *)raw_ptr,
                           (struct ModalityEventLoop *)loop_ptr, &multi, futs);
  cah_runtime_acquire();
  ign = http_multi_request_free(&multi);
  (void)ign;
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    for (i = 0u; i < n; i++) {
      ign = http_future_free(futs[i]);
      (void)ign;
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
  CAMLreturn(cah_pair_rc_opt(0, v_arr));
}

value cah_ocaml_multi_add(value v_multi, value v_req) {
  void *mp = NULL;
  void *rp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_multi, CAH_HDL_MULTI, &mp);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  }
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  return Val_int((int)http_multi_request_add((struct HttpMultiRequest *)mp,
                                             (struct HttpRequest *)rp));
}

value cah_ocaml_multi_count(value v_multi) {
  CAMLparam1(v_multi);
  void *mp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_multi, CAH_HDL_MULTI, &mp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  CAMLreturn(cah_pair_rc_val(
      0, Val_int((int)((const struct HttpMultiRequest *)mp)->count)));
}

value cah_ocaml_future_is_ready(value v_fut) {
  CAMLparam1(v_fut);
  void *fp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_fut, CAH_HDL_FUTURE, &fp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_false));
  }
  CAMLreturn(cah_pair_rc_val(
      0, Val_bool(((const struct HttpFuture *)fp)->is_ready != 0)));
}

value cah_ocaml_future_error_code(value v_fut) {
  CAMLparam1(v_fut);
  void *fp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_fut, CAH_HDL_FUTURE, &fp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  CAMLreturn(
      cah_pair_rc_val(0, Val_int(((const struct HttpFuture *)fp)->error_code)));
}

value cah_ocaml_future_take_response(value v_dom, value v_fut) {
  CAMLparam2(v_dom, v_fut);
  CAMLlocal1(v_rbox);
  void *fp = NULL;
  struct HttpFuture *fut;
  struct HttpResponse *res;
  c_abstract_http_error_t rc = cah_box_unwrap(v_fut, CAH_HDL_FUTURE, &fp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  fut = (struct HttpFuture *)fp;
  res = fut->response;
  fut->response = NULL;
  if (res == NULL) {
    CAMLreturn(cah_pair_rc_val(0, Val_int(0)));
  }
  v_rbox = cah_box_alloc_handle(CAH_HDL_RESPONSE, Int_val(v_dom), res, 0, NULL,
                                NULL);
  CAMLreturn(cah_pair_rc_opt(0, v_rbox));
}

value cah_ocaml_future_await(value v_fut) {
  void *fp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_fut, CAH_HDL_FUTURE, &fp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  cah_runtime_release();
  rc = http_future_await((struct HttpFuture *)fp);
  cah_runtime_acquire();
  return Val_int((int)rc);
}

value cah_ocaml_future_cancel(value v_fut) {
  void *fp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_fut, CAH_HDL_FUTURE, &fp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  return Val_int((int)http_future_cancel((struct HttpFuture *)fp));
}

/* --- WebSockets, SSE, Log & Modalities Non-Callback Primitives --- */

value cah_ocaml_ws_init(value v_req, value v_hdrs_arr, value v_subproto_opt,
                        value v_mask) {
  void *rp = NULL;
  struct c_abstract_http_ws_config cfg;
  size_t n_hdrs = (size_t)CAH_WOSIZE_VAL(v_hdrs_arr);
  const char **hdr_ptrs = NULL;
  size_t i;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  if (n_hdrs > 0u) {
    hdr_ptrs =
        (const char **)CAH_OCAML_CALLOC(n_hdrs + 1u, sizeof(const char *));
    if (hdr_ptrs == NULL) {
      return Val_int((int)C_ABSTRACT_HTTP_ERR_NOMEM);
    }
    for (i = 0u; i < n_hdrs; i++) {
      hdr_ptrs[i] = String_val(Field(v_hdrs_arr, i));
    }
  }
  cfg.custom_headers = hdr_ptrs;
  cfg.subprotocols = CAH_OPT_CSTR(v_subproto_opt);
  cfg.masking_preference = Bool_val(v_mask);
  rc = c_abstract_http_ws_init((struct HttpRequest *)rp, &cfg);
  CAH_OCAML_FREE((void *)hdr_ptrs);
  return Val_int((int)rc);
}

value cah_ocaml_ws_send(value v_req, value v_opcode, value v_payload,
                        value v_async) {
  void *rp = NULL;
  char *buf = NULL;
  size_t len = 0u;
  int dup_rc;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  dup_rc = cah_dup_binary_string(v_payload, &buf, &len);
  if (dup_rc != 0) {
    return Val_int(dup_rc);
  }
  if (Bool_val(v_async)) {
    rc = c_abstract_http_ws_send_async(
        (struct HttpRequest *)rp,
        (enum c_abstract_http_ws_opcode)Int_val(v_opcode),
        (const unsigned char *)buf, len);
  } else {
    cah_runtime_release();
    rc = c_abstract_http_ws_send(
        (struct HttpRequest *)rp,
        (enum c_abstract_http_ws_opcode)Int_val(v_opcode),
        (const unsigned char *)buf, len);
    cah_runtime_acquire();
  }
  CAH_OCAML_FREE(buf);
  return Val_int((int)rc);
}

value cah_ocaml_ws_close(value v_req, value v_code) {
  void *rp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  cah_runtime_release();
  rc = c_abstract_http_ws_close((struct HttpRequest *)rp, Int_val(v_code));
  cah_runtime_acquire();
  return Val_int((int)rc);
}

value cah_ocaml_ws_free(value v_req) {
  void *rp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  return Val_int((int)c_abstract_http_ws_free((struct HttpRequest *)rp));
}

value cah_ocaml_sse_init(value v_req, value v_last_id_opt, value v_retry_ms) {
  void *rp = NULL;
  struct c_abstract_http_sse_config cfg;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  cfg.last_event_id = CAH_OPT_CSTR(v_last_id_opt);
  cfg.retry_timeout_ms = Int_val(v_retry_ms);
  return Val_int((int)c_abstract_http_sse_init((struct HttpRequest *)rp, &cfg));
}

value cah_ocaml_sse_free(value v_req) {
  void *rp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  return Val_int((int)c_abstract_http_sse_free((struct HttpRequest *)rp));
}

value cah_ocaml_log_debug_safe(value v_msg) {
  c_abstract_http_log_debug("%s", String_val(v_msg));
  return Val_unit;
}

value cah_ocaml_loop_get_backend(value v_loop) {
  CAMLparam1(v_loop);
  void *lp = NULL;
  enum HttpLoopBackend backend = HTTP_LOOP_BACKEND_AUTO;
  c_abstract_http_error_t rc = cah_box_unwrap(v_loop, CAH_HDL_EVENT_LOOP, &lp);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = http_loop_get_backend((const struct ModalityEventLoop *)lp, &backend);
  }
  CAMLreturn(cah_pair_rc_val((int)rc, Val_int((int)backend)));
}

value cah_ocaml_loop_run(value v_loop) {
  void *lp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_loop, CAH_HDL_EVENT_LOOP, &lp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  cah_runtime_release();
  rc = http_loop_run((struct ModalityEventLoop *)lp);
  cah_runtime_acquire();
  return Val_int((int)rc);
}

value cah_ocaml_loop_tick(value v_loop) {
  void *lp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_loop, CAH_HDL_EVENT_LOOP, &lp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  cah_runtime_release();
  rc = http_loop_tick((struct ModalityEventLoop *)lp);
  cah_runtime_acquire();
  return Val_int((int)rc);
}

value cah_ocaml_loop_stop(value v_loop) {
  void *lp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_loop, CAH_HDL_EVENT_LOOP, &lp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  return Val_int((int)http_loop_stop((struct ModalityEventLoop *)lp));
}

value cah_ocaml_loop_test_unstop(value v_loop) {
  void *lp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_loop, CAH_HDL_EVENT_LOOP, &lp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  return Val_int((int)abstract_http_event_loop_test_unstop(
      (struct ModalityEventLoop *)lp));
}

value cah_ocaml_loop_mod_fd(value v_loop, value v_fd, value v_events) {
  void *lp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_loop, CAH_HDL_EVENT_LOOP, &lp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  cah_runtime_mark_held();
  return Val_int((int)http_loop_mod_fd((struct ModalityEventLoop *)lp,
                                       Int_val(v_fd), Int_val(v_events)));
}

value cah_ocaml_loop_remove_fd(value v_loop, value v_fd) {
  void *lp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_loop, CAH_HDL_EVENT_LOOP, &lp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  cah_runtime_mark_held();
  return Val_int(
      (int)http_loop_remove_fd((struct ModalityEventLoop *)lp, Int_val(v_fd)));
}

value cah_ocaml_loop_cancel_timer(value v_loop, value v_timer_id) {
  void *lp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_loop, CAH_HDL_EVENT_LOOP, &lp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  cah_runtime_mark_held();
  return Val_int((int)http_loop_cancel_timer((struct ModalityEventLoop *)lp,
                                             Int_val(v_timer_id)));
}

value cah_ocaml_loop_wakeup(value v_loop) {
  void *lp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_loop, CAH_HDL_EVENT_LOOP, &lp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  cah_runtime_mark_held();
  return Val_int((int)http_loop_wakeup((struct ModalityEventLoop *)lp));
}

value cah_ocaml_loop_current_time_ms(value v_unit) {
  CAMLparam1(v_unit);
  CAMLlocal1(v_ms);
  abstract_http_int64_t ms = 0;
  c_abstract_http_error_t rc = c_abstract_http_get_time_ms(&ms);
  v_ms = caml_copy_int64((int64_t)ms);
  CAMLreturn(cah_pair_rc_val((int)rc, v_ms));
}

value cah_ocaml_mutex_lock(value v_mtx) {
  void *mp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_mtx, CAH_HDL_MUTEX, &mp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  cah_runtime_release();
  rc = abstract_http_mutex_lock((struct AbstractHttpMutex *)mp);
  cah_runtime_acquire();
  return Val_int((int)rc);
}

value cah_ocaml_mutex_unlock(value v_mtx) {
  void *mp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_mtx, CAH_HDL_MUTEX, &mp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  return Val_int(
      (int)abstract_http_mutex_unlock((struct AbstractHttpMutex *)mp));
}

value cah_ocaml_cond_wait(value v_cond, value v_mtx) {
  void *cp = NULL;
  void *mp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cond, CAH_HDL_COND, &cp);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_box_unwrap(v_mtx, CAH_HDL_MUTEX, &mp);
  }
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  cah_runtime_release();
  rc = abstract_http_cond_wait((struct AbstractHttpCond *)cp,
                               (struct AbstractHttpMutex *)mp);
  cah_runtime_acquire();
  return Val_int((int)rc);
}

value cah_ocaml_cond_signal(value v_cond) {
  void *cp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cond, CAH_HDL_COND, &cp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  return Val_int((int)abstract_http_cond_signal((struct AbstractHttpCond *)cp));
}

value cah_ocaml_cond_broadcast(value v_cond) {
  void *cp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cond, CAH_HDL_COND, &cp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  return Val_int(
      (int)abstract_http_cond_broadcast((struct AbstractHttpCond *)cp));
}

value cah_ocaml_coroutine_resume(value v_co) {
  void *cp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_co, CAH_HDL_COROUTINE, &cp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  cah_runtime_release();
  rc = abstract_http_coroutine_resume((struct AbstractHttpCoroutine *)cp);
  cah_runtime_acquire();
  return Val_int((int)rc);
}

value cah_ocaml_coroutine_yield(value v_unit) {
  c_abstract_http_error_t rc;
  (void)v_unit;
  cah_runtime_release();
  rc = abstract_http_coroutine_yield();
  cah_runtime_acquire();
  return Val_int((int)rc);
}

value cah_ocaml_coroutine_is_done(value v_co) {
  CAMLparam1(v_co);
  void *cp = NULL;
  int done = 0;
  c_abstract_http_error_t rc = cah_box_unwrap(v_co, CAH_HDL_COROUTINE, &cp);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    cah_runtime_mark_held();
    rc = abstract_http_coroutine_is_done(
        (const struct AbstractHttpCoroutine *)cp, &done);
  }
  CAMLreturn(cah_pair_rc_val((int)rc, Val_bool(done != 0)));
}

value cah_ocaml_message_bus_process(value v_bus) {
  CAMLparam1(v_bus);
  void *bp = NULL;
  int processed = 0;
  c_abstract_http_error_t rc = cah_box_unwrap(v_bus, CAH_HDL_MESSAGE_BUS, &bp);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    cah_runtime_release();
    rc = abstract_http_message_bus_process((struct AbstractHttpMessageBus *)bp,
                                           &processed);
    cah_runtime_acquire();
  }
  CAMLreturn(cah_pair_rc_val((int)rc, Val_int(processed)));
}

value cah_ocaml_actor_send(value v_bus, value v_sender_opt, value v_recv,
                           value v_msg_type, value v_slot_id) {
  void *bp = NULL;
  void *rp = NULL;
  void *sp = NULL;
  struct AbstractHttpMessage msg;
  c_abstract_http_error_t rc = cah_box_unwrap(v_bus, CAH_HDL_MESSAGE_BUS, &bp);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_box_unwrap(v_recv, CAH_HDL_ACTOR, &rp);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS && !Is_long(v_sender_opt)) {
    rc = cah_box_unwrap(Field(v_sender_opt, 0), CAH_HDL_ACTOR, &sp);
  }
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  cah_runtime_mark_held();
  msg.type = Int_val(v_msg_type);
  msg.payload = (void *)(size_t)Int_val(v_slot_id);
  msg.sender = (struct AbstractHttpActor *)sp;
  msg.receiver = (struct AbstractHttpActor *)rp;
  rc = abstract_http_actor_send((struct AbstractHttpMessageBus *)bp, &msg);
  return Val_int((int)rc);
}

value cah_ocaml_actor_get_state_slot(value v_actor) {
  CAMLparam1(v_actor);
  void *ap = NULL;
  void *st = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_actor, CAH_HDL_ACTOR, &ap);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    cah_runtime_mark_held();
    rc = abstract_http_actor_get_state((struct AbstractHttpActor *)ap, &st);
  }
  CAMLreturn(cah_pair_rc_val((int)rc, Val_int((int)(size_t)st)));
}

value cah_ocaml_actor_get_name(value v_actor) {
  CAMLparam1(v_actor);
  CAMLlocal1(v_str);
  void *ap = NULL;
  const char *name = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_actor, CAH_HDL_ACTOR, &ap);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    cah_runtime_mark_held();
    rc = abstract_http_actor_get_name((const struct AbstractHttpActor *)ap,
                                      &name);
  }
  v_str = caml_copy_string(name != NULL ? name : "");
  CAMLreturn(cah_pair_rc_val((int)rc, v_str));
}

value cah_ocaml_ipc_pipe_write(value v_pipe, value v_str) {
  void *pp = NULL;
  char *buf = NULL;
  size_t len = 0u;
  int dup_rc;
  c_abstract_http_error_t rc = cah_box_unwrap(v_pipe, CAH_HDL_IPC_PIPE, &pp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  dup_rc = cah_dup_binary_string(v_str, &buf, &len);
  if (dup_rc != 0) {
    return Val_int(dup_rc);
  }
  cah_runtime_release();
  rc = abstract_http_ipc_write(((struct AbstractHttpIpcPipe *)pp)->write_handle,
                               buf, len);
  cah_runtime_acquire();
  CAH_OCAML_FREE(buf);
  return Val_int((int)rc);
}

value cah_ocaml_ipc_pipe_read(value v_pipe, value v_len) {
  CAMLparam2(v_pipe, v_len);
  CAMLlocal1(v_str);
  void *pp = NULL;
  size_t len = (size_t)Int_val(v_len);
  char *buf = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_pipe, CAH_HDL_IPC_PIPE, &pp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    v_str = caml_alloc_string(0);
    CAMLreturn(cah_pair_rc_val((int)rc, v_str));
  }
  buf = (char *)CAH_OCAML_MALLOC(len + 1u);
  if (buf == NULL) {
    v_str = caml_alloc_string(0);
    CAMLreturn(cah_pair_rc_val((int)C_ABSTRACT_HTTP_ERR_NOMEM, v_str));
  }
  cah_runtime_release();
  rc = abstract_http_ipc_read(((struct AbstractHttpIpcPipe *)pp)->read_handle,
                              buf, len);
  cah_runtime_acquire();
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    v_str = caml_alloc_initialized_string(len, buf);
  } else {
    v_str = caml_alloc_string(0);
  }
  CAH_OCAML_FREE(buf);
  CAMLreturn(cah_pair_rc_val((int)rc, v_str));
}

value cah_ocaml_process_spawn(value v_dom) {
  CAMLparam1(v_dom);
  CAMLlocal4(v_tup, v_pbox, v_p2c, v_c2p);
  struct AbstractHttpProcess *proc = NULL;
  struct AbstractHttpIpcPipe *p2c =
      (struct AbstractHttpIpcPipe *)CAH_OCAML_CALLOC(
          1u, sizeof(struct AbstractHttpIpcPipe));
  struct AbstractHttpIpcPipe *c2p = NULL;
  c_abstract_http_error_t rc;
  cah_runtime_mark_held();
  if (p2c == NULL) {
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  c2p = (struct AbstractHttpIpcPipe *)CAH_OCAML_CALLOC(
      1u, sizeof(struct AbstractHttpIpcPipe));
  if (c2p == NULL) {
    CAH_OCAML_FREE(p2c);
    CAMLreturn(cah_pair_rc_opt((int)C_ABSTRACT_HTTP_ERR_NOMEM, Val_unit));
  }
  cah_runtime_release();
  rc = abstract_http_process_spawn(&proc, p2c, c2p);
  cah_runtime_acquire();
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAH_OCAML_FREE(p2c);
    CAH_OCAML_FREE(c2p);
    CAMLreturn(cah_pair_rc_opt((int)rc, Val_unit));
  }
  v_pbox = cah_box_alloc_handle(CAH_HDL_PROCESS, Int_val(v_dom), proc, 0, NULL,
                                NULL);
  v_p2c = cah_box_alloc_handle(CAH_HDL_IPC_PIPE, Int_val(v_dom), p2c, 1, NULL,
                               NULL);
  v_c2p = cah_box_alloc_handle(CAH_HDL_IPC_PIPE, Int_val(v_dom), c2p, 1, NULL,
                               NULL);
  v_tup = caml_alloc_small(3, 0);
  Field(v_tup, 0) = v_pbox;
  Field(v_tup, 1) = v_p2c;
  Field(v_tup, 2) = v_c2p;
  CAMLreturn(cah_pair_rc_opt(0, v_tup));
}

value cah_ocaml_process_wait_and_free(value v_proc) {
  CAMLparam1(v_proc);
  struct CahOcamlBox *box = (struct CahOcamlBox *)Data_custom_val(v_proc);
  void *pp = NULL;
  int exit_code = 0;
  c_abstract_http_error_t rc = cah_box_unwrap(v_proc, CAH_HDL_PROCESS, &pp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    CAMLreturn(cah_pair_rc_val((int)rc, Val_int(0)));
  }
  box->is_closed = 1;
  box->c_ptr = NULL;
  cah_runtime_release();
  rc = abstract_http_process_wait_and_free((struct AbstractHttpProcess *)pp,
                                           &exit_code);
  cah_runtime_acquire();
  CAMLreturn(cah_pair_rc_val((int)rc, Val_int(exit_code)));
}

value cah_ocaml_ipc_serialize_request(value v_req) {
  CAMLparam1(v_req);
  CAMLlocal1(v_str);
  void *rp = NULL;
  char *out_buf = NULL;
  size_t out_len = 0u;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = abstract_http_ipc_serialize_request((const struct HttpRequest *)rp,
                                             &out_buf, &out_len);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    v_str = caml_alloc_initialized_string(out_len, out_buf);
    free(out_buf);
  } else {
    free(out_buf);
    v_str = caml_alloc_string(0);
  }
  CAMLreturn(cah_pair_rc_val((int)rc, v_str));
}

value cah_ocaml_ipc_deserialize_request(value v_buf, value v_req) {
  void *rp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_req, CAH_HDL_REQUEST, &rp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = abstract_http_ipc_deserialize_request(String_val(v_buf),
                                             (size_t)caml_string_length(v_buf),
                                             (struct HttpRequest *)rp);
  return Val_int((int)rc);
}

value cah_ocaml_ipc_serialize_response(value v_res) {
  CAMLparam1(v_res);
  CAMLlocal1(v_str);
  void *rp = NULL;
  char *out_buf = NULL;
  size_t out_len = 0u;
  c_abstract_http_error_t rc = cah_box_unwrap(v_res, CAH_HDL_RESPONSE, &rp);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = abstract_http_ipc_serialize_response((const struct HttpResponse *)rp,
                                              &out_buf, &out_len);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    v_str = caml_alloc_initialized_string(out_len, out_buf);
    free(out_buf);
  } else {
    free(out_buf);
    v_str = caml_alloc_string(0);
  }
  CAMLreturn(cah_pair_rc_val((int)rc, v_str));
}

value cah_ocaml_ipc_deserialize_response(value v_buf, value v_res) {
  void *rp = NULL;
  c_abstract_http_error_t rc = cah_box_unwrap(v_res, CAH_HDL_RESPONSE, &rp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  rc = abstract_http_ipc_deserialize_response(String_val(v_buf),
                                              (size_t)caml_string_length(v_buf),
                                              (struct HttpResponse *)rp);
  return Val_int((int)rc);
}

value cah_ocaml_cmp_modality_adapter(value v_cmp_mod) {
  CAMLparam1(v_cmp_mod);
  enum ExecutionModality out_mod = MODALITY_SYNC;
  c_abstract_http_error_t rc =
      cmp_http_modality_adapter(Int_val(v_cmp_mod), &out_mod);
  CAMLreturn(cah_pair_rc_val((int)rc, Val_int((int)out_mod)));
}

value cah_ocaml_cmp_inject_config(value v_cmp_mod, value v_min_thr,
                                  value v_max_thr, value v_cfg) {
  void *cp = NULL;
  struct CmpAppConfig app;
  c_abstract_http_error_t rc = cah_box_unwrap(v_cfg, CAH_HDL_CONFIG, &cp);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return Val_int((int)rc);
  }
  app.modality = Int_val(v_cmp_mod);
  app.min_threads = (size_t)Int_val(v_min_thr);
  app.max_threads = (size_t)Int_val(v_max_thr);
  return Val_int((int)cmp_http_inject_config(&app, (struct HttpConfig *)cp));
}

value cah_ocaml_unix_fd_to_int(value v_fd) { return Val_int(Int_val(v_fd)); }
