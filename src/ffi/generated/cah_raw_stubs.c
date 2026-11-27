/**
 * @file cah_raw_stubs.c
 * @brief Auto-generated OCaml 5.5 C runtime stubs for cah.
 */

/* clang-format off */
#include <errno.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>
#include "cah_ocaml_alloc.h"
#include "c_abstract_http.h"
#include "cah_raw_stubs.h"

#if !defined(CDD_OCAML_STUB_STANDALONE)
#ifndef CAML_NAME_SPACE
/** @brief Restrict OCaml headers to prefixed namespace. */
#define CAML_NAME_SPACE
#endif
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/custom.h>
#include <caml/threads.h>
#include <caml/bigarray.h>
#else
#include "mock_ocaml_runtime.h"
#endif
#ifndef CDD_OCAML_MALLOC
/** @brief Overridable C heap allocator macro for FFI stubs. */
#define CDD_OCAML_MALLOC(sz) malloc(sz)
#endif
#ifndef CDD_OCAML_FREE_HEAP
/** @brief Overridable C heap deallocator macro for FFI stubs. */
#define CDD_OCAML_FREE_HEAP(p) free(p)
#endif
/* clang-format on */

/** @brief Boxed OCaml custom-block cell for `struct HttpTransportContext`. */
struct cdd_wrap_http_transport_context {
  struct HttpTransportContext
      *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct HttpTransportContext` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_http_transport_context(value v) {
  struct cdd_wrap_http_transport_context *w =
      (struct cdd_wrap_http_transport_context *)Data_custom_val(v);
  if (w->ptr != NULL) {
    (void)http_raw_context_free(w->ptr);
    w->ptr = NULL;
  }
}

/**
 * @brief Pointer-identity comparator for `struct HttpTransportContext` custom
 * blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_http_transport_context(value v1, value v2) {
  const struct cdd_wrap_http_transport_context *a =
      (const struct cdd_wrap_http_transport_context *)Data_custom_val(v1);
  const struct cdd_wrap_http_transport_context *b =
      (const struct cdd_wrap_http_transport_context *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct HttpTransportContext` custom blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_http_transport_context(value v) {
  const struct cdd_wrap_http_transport_context *w =
      (const struct cdd_wrap_http_transport_context *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct
 * HttpTransportContext`. */
static struct custom_operations cdd_ops_http_transport_context = {
    "cdd_ocaml.http_transport_context", cdd_finalize_http_transport_context,
    cdd_compare_http_transport_context, cdd_hash_http_transport_context,
    custom_serialize_default,           custom_deserialize_default,
    custom_compare_ext_default,         custom_fixed_length_default};

/**
 * @brief Boxes a `struct HttpTransportContext *` pointer into an OCaml custom
 * block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_http_transport_context(struct HttpTransportContext *p) {
  value v = caml_alloc_custom_mem(
      &cdd_ops_http_transport_context,
      sizeof(struct cdd_wrap_http_transport_context), 64u);
  struct cdd_wrap_http_transport_context *w =
      (struct cdd_wrap_http_transport_context *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct HttpTransportContext *` pointer from an OCaml custom
 * block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct HttpTransportContext *cdd_unbox_http_transport_context(value v) {
  struct cdd_wrap_http_transport_context *w =
      (struct cdd_wrap_http_transport_context *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_http_transport_context_of_ptr(value v);
/**
 * @brief Wraps a raw C pointer into boxed handle `http_transport_context`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
#endif
value cdd_ocaml_http_transport_context_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_http_transport_context(
      (struct HttpTransportContext *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_http_transport_context_to_ptr(value v);
/**
 * @brief Extracts the raw C pointer from boxed handle `http_transport_context`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
#endif
value cdd_ocaml_http_transport_context_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_http_transport_context(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_http_transport_context_is_valid(value v);
/**
 * @brief Checks whether boxed handle `http_transport_context` still wraps a
 * non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
#endif
value cdd_ocaml_http_transport_context_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_http_transport_context(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct ModalityEventLoop`. */
struct cdd_wrap_modality_event_loop {
  struct ModalityEventLoop
      *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct ModalityEventLoop` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_modality_event_loop(value v) {
  struct cdd_wrap_modality_event_loop *w =
      (struct cdd_wrap_modality_event_loop *)Data_custom_val(v);
  if (w->ptr != NULL) {
    (void)http_loop_free(w->ptr);
    w->ptr = NULL;
  }
}

/**
 * @brief Pointer-identity comparator for `struct ModalityEventLoop` custom
 * blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_modality_event_loop(value v1, value v2) {
  const struct cdd_wrap_modality_event_loop *a =
      (const struct cdd_wrap_modality_event_loop *)Data_custom_val(v1);
  const struct cdd_wrap_modality_event_loop *b =
      (const struct cdd_wrap_modality_event_loop *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct ModalityEventLoop` custom blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_modality_event_loop(value v) {
  const struct cdd_wrap_modality_event_loop *w =
      (const struct cdd_wrap_modality_event_loop *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct ModalityEventLoop`.
 */
static struct custom_operations cdd_ops_modality_event_loop = {
    "cdd_ocaml.modality_event_loop", cdd_finalize_modality_event_loop,
    cdd_compare_modality_event_loop, cdd_hash_modality_event_loop,
    custom_serialize_default,        custom_deserialize_default,
    custom_compare_ext_default,      custom_fixed_length_default};

/**
 * @brief Boxes a `struct ModalityEventLoop *` pointer into an OCaml custom
 * block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_modality_event_loop(struct ModalityEventLoop *p) {
  value v =
      caml_alloc_custom_mem(&cdd_ops_modality_event_loop,
                            sizeof(struct cdd_wrap_modality_event_loop), 64u);
  struct cdd_wrap_modality_event_loop *w =
      (struct cdd_wrap_modality_event_loop *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct ModalityEventLoop *` pointer from an OCaml custom
 * block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct ModalityEventLoop *cdd_unbox_modality_event_loop(value v) {
  struct cdd_wrap_modality_event_loop *w =
      (struct cdd_wrap_modality_event_loop *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_modality_event_loop_of_ptr(value v);
/**
 * @brief Wraps a raw C pointer into boxed handle `modality_event_loop`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
#endif
value cdd_ocaml_modality_event_loop_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_modality_event_loop(
      (struct ModalityEventLoop *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_modality_event_loop_to_ptr(value v);
/**
 * @brief Extracts the raw C pointer from boxed handle `modality_event_loop`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
#endif
value cdd_ocaml_modality_event_loop_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_modality_event_loop(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_modality_event_loop_is_valid(value v);
/**
 * @brief Checks whether boxed handle `modality_event_loop` still wraps a
 * non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
#endif
value cdd_ocaml_modality_event_loop_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_modality_event_loop(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct AbstractHttpThreadPool`. */
struct cdd_wrap_abstract_http_thread_pool {
  struct AbstractHttpThreadPool
      *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct AbstractHttpThreadPool` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_abstract_http_thread_pool(value v) {
  struct cdd_wrap_abstract_http_thread_pool *w =
      (struct cdd_wrap_abstract_http_thread_pool *)Data_custom_val(v);
  if (w->ptr != NULL) {
    (void)abstract_http_thread_pool_free(w->ptr);
    w->ptr = NULL;
  }
}

/**
 * @brief Pointer-identity comparator for `struct AbstractHttpThreadPool` custom
 * blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_abstract_http_thread_pool(value v1, value v2) {
  const struct cdd_wrap_abstract_http_thread_pool *a =
      (const struct cdd_wrap_abstract_http_thread_pool *)Data_custom_val(v1);
  const struct cdd_wrap_abstract_http_thread_pool *b =
      (const struct cdd_wrap_abstract_http_thread_pool *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct AbstractHttpThreadPool` custom
 * blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_abstract_http_thread_pool(value v) {
  const struct cdd_wrap_abstract_http_thread_pool *w =
      (const struct cdd_wrap_abstract_http_thread_pool *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct
 * AbstractHttpThreadPool`. */
static struct custom_operations cdd_ops_abstract_http_thread_pool = {
    "cdd_ocaml.abstract_http_thread_pool",
    cdd_finalize_abstract_http_thread_pool,
    cdd_compare_abstract_http_thread_pool,
    cdd_hash_abstract_http_thread_pool,
    custom_serialize_default,
    custom_deserialize_default,
    custom_compare_ext_default,
    custom_fixed_length_default};

/**
 * @brief Boxes a `struct AbstractHttpThreadPool *` pointer into an OCaml custom
 * block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value
cdd_box_abstract_http_thread_pool(struct AbstractHttpThreadPool *p) {
  value v = caml_alloc_custom_mem(
      &cdd_ops_abstract_http_thread_pool,
      sizeof(struct cdd_wrap_abstract_http_thread_pool), 64u);
  struct cdd_wrap_abstract_http_thread_pool *w =
      (struct cdd_wrap_abstract_http_thread_pool *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct AbstractHttpThreadPool *` pointer from an OCaml
 * custom block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct AbstractHttpThreadPool *
cdd_unbox_abstract_http_thread_pool(value v) {
  struct cdd_wrap_abstract_http_thread_pool *w =
      (struct cdd_wrap_abstract_http_thread_pool *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_thread_pool_of_ptr(value v);
/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_thread_pool`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
#endif
value cdd_ocaml_abstract_http_thread_pool_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_abstract_http_thread_pool(
      (struct AbstractHttpThreadPool *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_thread_pool_to_ptr(value v);
/**
 * @brief Extracts the raw C pointer from boxed handle
 * `abstract_http_thread_pool`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
#endif
value cdd_ocaml_abstract_http_thread_pool_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(
      caml_copy_nativeint((intnat)cdd_unbox_abstract_http_thread_pool(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_thread_pool_is_valid(value v);
/**
 * @brief Checks whether boxed handle `abstract_http_thread_pool` still wraps a
 * non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
#endif
value cdd_ocaml_abstract_http_thread_pool_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_abstract_http_thread_pool(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct AbstractHttpMessageBus`. */
struct cdd_wrap_abstract_http_message_bus {
  struct AbstractHttpMessageBus
      *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct AbstractHttpMessageBus` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_abstract_http_message_bus(value v) {
  struct cdd_wrap_abstract_http_message_bus *w =
      (struct cdd_wrap_abstract_http_message_bus *)Data_custom_val(v);
  if (w->ptr != NULL) {
    (void)abstract_http_message_bus_free(w->ptr);
    w->ptr = NULL;
  }
}

/**
 * @brief Pointer-identity comparator for `struct AbstractHttpMessageBus` custom
 * blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_abstract_http_message_bus(value v1, value v2) {
  const struct cdd_wrap_abstract_http_message_bus *a =
      (const struct cdd_wrap_abstract_http_message_bus *)Data_custom_val(v1);
  const struct cdd_wrap_abstract_http_message_bus *b =
      (const struct cdd_wrap_abstract_http_message_bus *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct AbstractHttpMessageBus` custom
 * blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_abstract_http_message_bus(value v) {
  const struct cdd_wrap_abstract_http_message_bus *w =
      (const struct cdd_wrap_abstract_http_message_bus *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct
 * AbstractHttpMessageBus`. */
static struct custom_operations cdd_ops_abstract_http_message_bus = {
    "cdd_ocaml.abstract_http_message_bus",
    cdd_finalize_abstract_http_message_bus,
    cdd_compare_abstract_http_message_bus,
    cdd_hash_abstract_http_message_bus,
    custom_serialize_default,
    custom_deserialize_default,
    custom_compare_ext_default,
    custom_fixed_length_default};

/**
 * @brief Boxes a `struct AbstractHttpMessageBus *` pointer into an OCaml custom
 * block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value
cdd_box_abstract_http_message_bus(struct AbstractHttpMessageBus *p) {
  value v = caml_alloc_custom_mem(
      &cdd_ops_abstract_http_message_bus,
      sizeof(struct cdd_wrap_abstract_http_message_bus), 64u);
  struct cdd_wrap_abstract_http_message_bus *w =
      (struct cdd_wrap_abstract_http_message_bus *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct AbstractHttpMessageBus *` pointer from an OCaml
 * custom block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct AbstractHttpMessageBus *
cdd_unbox_abstract_http_message_bus(value v) {
  struct cdd_wrap_abstract_http_message_bus *w =
      (struct cdd_wrap_abstract_http_message_bus *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_message_bus_of_ptr(value v);
/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_message_bus`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
#endif
value cdd_ocaml_abstract_http_message_bus_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_abstract_http_message_bus(
      (struct AbstractHttpMessageBus *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_message_bus_to_ptr(value v);
/**
 * @brief Extracts the raw C pointer from boxed handle
 * `abstract_http_message_bus`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
#endif
value cdd_ocaml_abstract_http_message_bus_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(
      caml_copy_nativeint((intnat)cdd_unbox_abstract_http_message_bus(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_message_bus_is_valid(value v);
/**
 * @brief Checks whether boxed handle `abstract_http_message_bus` still wraps a
 * non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
#endif
value cdd_ocaml_abstract_http_message_bus_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_abstract_http_message_bus(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct AbstractHttpMutex`. */
struct cdd_wrap_abstract_http_mutex {
  struct AbstractHttpMutex
      *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct AbstractHttpMutex` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_abstract_http_mutex(value v) {
  struct cdd_wrap_abstract_http_mutex *w =
      (struct cdd_wrap_abstract_http_mutex *)Data_custom_val(v);
  if (w->ptr != NULL) {
    (void)abstract_http_mutex_free(w->ptr);
    w->ptr = NULL;
  }
}

/**
 * @brief Pointer-identity comparator for `struct AbstractHttpMutex` custom
 * blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_abstract_http_mutex(value v1, value v2) {
  const struct cdd_wrap_abstract_http_mutex *a =
      (const struct cdd_wrap_abstract_http_mutex *)Data_custom_val(v1);
  const struct cdd_wrap_abstract_http_mutex *b =
      (const struct cdd_wrap_abstract_http_mutex *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct AbstractHttpMutex` custom blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_abstract_http_mutex(value v) {
  const struct cdd_wrap_abstract_http_mutex *w =
      (const struct cdd_wrap_abstract_http_mutex *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct AbstractHttpMutex`.
 */
static struct custom_operations cdd_ops_abstract_http_mutex = {
    "cdd_ocaml.abstract_http_mutex", cdd_finalize_abstract_http_mutex,
    cdd_compare_abstract_http_mutex, cdd_hash_abstract_http_mutex,
    custom_serialize_default,        custom_deserialize_default,
    custom_compare_ext_default,      custom_fixed_length_default};

/**
 * @brief Boxes a `struct AbstractHttpMutex *` pointer into an OCaml custom
 * block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_abstract_http_mutex(struct AbstractHttpMutex *p) {
  value v =
      caml_alloc_custom_mem(&cdd_ops_abstract_http_mutex,
                            sizeof(struct cdd_wrap_abstract_http_mutex), 64u);
  struct cdd_wrap_abstract_http_mutex *w =
      (struct cdd_wrap_abstract_http_mutex *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct AbstractHttpMutex *` pointer from an OCaml custom
 * block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct AbstractHttpMutex *cdd_unbox_abstract_http_mutex(value v) {
  struct cdd_wrap_abstract_http_mutex *w =
      (struct cdd_wrap_abstract_http_mutex *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_mutex_of_ptr(value v);
/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_mutex`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
#endif
value cdd_ocaml_abstract_http_mutex_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_abstract_http_mutex(
      (struct AbstractHttpMutex *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_mutex_to_ptr(value v);
/**
 * @brief Extracts the raw C pointer from boxed handle `abstract_http_mutex`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
#endif
value cdd_ocaml_abstract_http_mutex_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_abstract_http_mutex(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_mutex_is_valid(value v);
/**
 * @brief Checks whether boxed handle `abstract_http_mutex` still wraps a
 * non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
#endif
value cdd_ocaml_abstract_http_mutex_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_abstract_http_mutex(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct AbstractHttpCond`. */
struct cdd_wrap_abstract_http_cond {
  struct AbstractHttpCond
      *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct AbstractHttpCond` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_abstract_http_cond(value v) {
  struct cdd_wrap_abstract_http_cond *w =
      (struct cdd_wrap_abstract_http_cond *)Data_custom_val(v);
  if (w->ptr != NULL) {
    (void)abstract_http_cond_free(w->ptr);
    w->ptr = NULL;
  }
}

/**
 * @brief Pointer-identity comparator for `struct AbstractHttpCond` custom
 * blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_abstract_http_cond(value v1, value v2) {
  const struct cdd_wrap_abstract_http_cond *a =
      (const struct cdd_wrap_abstract_http_cond *)Data_custom_val(v1);
  const struct cdd_wrap_abstract_http_cond *b =
      (const struct cdd_wrap_abstract_http_cond *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct AbstractHttpCond` custom blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_abstract_http_cond(value v) {
  const struct cdd_wrap_abstract_http_cond *w =
      (const struct cdd_wrap_abstract_http_cond *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct AbstractHttpCond`. */
static struct custom_operations cdd_ops_abstract_http_cond = {
    "cdd_ocaml.abstract_http_cond", cdd_finalize_abstract_http_cond,
    cdd_compare_abstract_http_cond, cdd_hash_abstract_http_cond,
    custom_serialize_default,       custom_deserialize_default,
    custom_compare_ext_default,     custom_fixed_length_default};

/**
 * @brief Boxes a `struct AbstractHttpCond *` pointer into an OCaml custom
 * block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_abstract_http_cond(struct AbstractHttpCond *p) {
  value v =
      caml_alloc_custom_mem(&cdd_ops_abstract_http_cond,
                            sizeof(struct cdd_wrap_abstract_http_cond), 64u);
  struct cdd_wrap_abstract_http_cond *w =
      (struct cdd_wrap_abstract_http_cond *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct AbstractHttpCond *` pointer from an OCaml custom
 * block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct AbstractHttpCond *cdd_unbox_abstract_http_cond(value v) {
  struct cdd_wrap_abstract_http_cond *w =
      (struct cdd_wrap_abstract_http_cond *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_cond_of_ptr(value v);
/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_cond`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
#endif
value cdd_ocaml_abstract_http_cond_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(
      cdd_box_abstract_http_cond((struct AbstractHttpCond *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_cond_to_ptr(value v);
/**
 * @brief Extracts the raw C pointer from boxed handle `abstract_http_cond`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
#endif
value cdd_ocaml_abstract_http_cond_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_abstract_http_cond(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_cond_is_valid(value v);
/**
 * @brief Checks whether boxed handle `abstract_http_cond` still wraps a
 * non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
#endif
value cdd_ocaml_abstract_http_cond_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_abstract_http_cond(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct AbstractHttpTlsKey`. */
struct cdd_wrap_abstract_http_tls_key {
  struct AbstractHttpTlsKey
      *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct AbstractHttpTlsKey` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_abstract_http_tls_key(value v) {
  struct cdd_wrap_abstract_http_tls_key *w =
      (struct cdd_wrap_abstract_http_tls_key *)Data_custom_val(v);
  w->ptr = NULL;
}

/**
 * @brief Pointer-identity comparator for `struct AbstractHttpTlsKey` custom
 * blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_abstract_http_tls_key(value v1, value v2) {
  const struct cdd_wrap_abstract_http_tls_key *a =
      (const struct cdd_wrap_abstract_http_tls_key *)Data_custom_val(v1);
  const struct cdd_wrap_abstract_http_tls_key *b =
      (const struct cdd_wrap_abstract_http_tls_key *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct AbstractHttpTlsKey` custom blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_abstract_http_tls_key(value v) {
  const struct cdd_wrap_abstract_http_tls_key *w =
      (const struct cdd_wrap_abstract_http_tls_key *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct AbstractHttpTlsKey`.
 */
static struct custom_operations cdd_ops_abstract_http_tls_key = {
    "cdd_ocaml.abstract_http_tls_key", cdd_finalize_abstract_http_tls_key,
    cdd_compare_abstract_http_tls_key, cdd_hash_abstract_http_tls_key,
    custom_serialize_default,          custom_deserialize_default,
    custom_compare_ext_default,        custom_fixed_length_default};

/**
 * @brief Boxes a `struct AbstractHttpTlsKey *` pointer into an OCaml custom
 * block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_abstract_http_tls_key(struct AbstractHttpTlsKey *p) {
  value v =
      caml_alloc_custom_mem(&cdd_ops_abstract_http_tls_key,
                            sizeof(struct cdd_wrap_abstract_http_tls_key), 64u);
  struct cdd_wrap_abstract_http_tls_key *w =
      (struct cdd_wrap_abstract_http_tls_key *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct AbstractHttpTlsKey *` pointer from an OCaml custom
 * block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct AbstractHttpTlsKey *cdd_unbox_abstract_http_tls_key(value v) {
  struct cdd_wrap_abstract_http_tls_key *w =
      (struct cdd_wrap_abstract_http_tls_key *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_tls_key_of_ptr(value v);
/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_tls_key`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
#endif
value cdd_ocaml_abstract_http_tls_key_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_abstract_http_tls_key(
      (struct AbstractHttpTlsKey *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_tls_key_to_ptr(value v);
/**
 * @brief Extracts the raw C pointer from boxed handle `abstract_http_tls_key`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
#endif
value cdd_ocaml_abstract_http_tls_key_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_abstract_http_tls_key(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_tls_key_is_valid(value v);
/**
 * @brief Checks whether boxed handle `abstract_http_tls_key` still wraps a
 * non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
#endif
value cdd_ocaml_abstract_http_tls_key_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_abstract_http_tls_key(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct AbstractHttpCoroutine`. */
struct cdd_wrap_abstract_http_coroutine {
  struct AbstractHttpCoroutine
      *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct AbstractHttpCoroutine` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_abstract_http_coroutine(value v) {
  struct cdd_wrap_abstract_http_coroutine *w =
      (struct cdd_wrap_abstract_http_coroutine *)Data_custom_val(v);
  if (w->ptr != NULL) {
    (void)abstract_http_coroutine_free(w->ptr);
    w->ptr = NULL;
  }
}

/**
 * @brief Pointer-identity comparator for `struct AbstractHttpCoroutine` custom
 * blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_abstract_http_coroutine(value v1, value v2) {
  const struct cdd_wrap_abstract_http_coroutine *a =
      (const struct cdd_wrap_abstract_http_coroutine *)Data_custom_val(v1);
  const struct cdd_wrap_abstract_http_coroutine *b =
      (const struct cdd_wrap_abstract_http_coroutine *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct AbstractHttpCoroutine` custom
 * blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_abstract_http_coroutine(value v) {
  const struct cdd_wrap_abstract_http_coroutine *w =
      (const struct cdd_wrap_abstract_http_coroutine *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct
 * AbstractHttpCoroutine`. */
static struct custom_operations cdd_ops_abstract_http_coroutine = {
    "cdd_ocaml.abstract_http_coroutine",
    cdd_finalize_abstract_http_coroutine,
    cdd_compare_abstract_http_coroutine,
    cdd_hash_abstract_http_coroutine,
    custom_serialize_default,
    custom_deserialize_default,
    custom_compare_ext_default,
    custom_fixed_length_default};

/**
 * @brief Boxes a `struct AbstractHttpCoroutine *` pointer into an OCaml custom
 * block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_abstract_http_coroutine(struct AbstractHttpCoroutine *p) {
  value v = caml_alloc_custom_mem(
      &cdd_ops_abstract_http_coroutine,
      sizeof(struct cdd_wrap_abstract_http_coroutine), 64u);
  struct cdd_wrap_abstract_http_coroutine *w =
      (struct cdd_wrap_abstract_http_coroutine *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct AbstractHttpCoroutine *` pointer from an OCaml
 * custom block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct AbstractHttpCoroutine *
cdd_unbox_abstract_http_coroutine(value v) {
  struct cdd_wrap_abstract_http_coroutine *w =
      (struct cdd_wrap_abstract_http_coroutine *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_coroutine_of_ptr(value v);
/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_coroutine`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
#endif
value cdd_ocaml_abstract_http_coroutine_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_abstract_http_coroutine(
      (struct AbstractHttpCoroutine *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_coroutine_to_ptr(value v);
/**
 * @brief Extracts the raw C pointer from boxed handle
 * `abstract_http_coroutine`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
#endif
value cdd_ocaml_abstract_http_coroutine_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_abstract_http_coroutine(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_coroutine_is_valid(value v);
/**
 * @brief Checks whether boxed handle `abstract_http_coroutine` still wraps a
 * non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
#endif
value cdd_ocaml_abstract_http_coroutine_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_abstract_http_coroutine(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct AbstractHttpActor`. */
struct cdd_wrap_abstract_http_actor {
  struct AbstractHttpActor
      *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct AbstractHttpActor` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_abstract_http_actor(value v) {
  struct cdd_wrap_abstract_http_actor *w =
      (struct cdd_wrap_abstract_http_actor *)Data_custom_val(v);
  w->ptr = NULL;
}

/**
 * @brief Pointer-identity comparator for `struct AbstractHttpActor` custom
 * blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_abstract_http_actor(value v1, value v2) {
  const struct cdd_wrap_abstract_http_actor *a =
      (const struct cdd_wrap_abstract_http_actor *)Data_custom_val(v1);
  const struct cdd_wrap_abstract_http_actor *b =
      (const struct cdd_wrap_abstract_http_actor *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct AbstractHttpActor` custom blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_abstract_http_actor(value v) {
  const struct cdd_wrap_abstract_http_actor *w =
      (const struct cdd_wrap_abstract_http_actor *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct AbstractHttpActor`.
 */
static struct custom_operations cdd_ops_abstract_http_actor = {
    "cdd_ocaml.abstract_http_actor", cdd_finalize_abstract_http_actor,
    cdd_compare_abstract_http_actor, cdd_hash_abstract_http_actor,
    custom_serialize_default,        custom_deserialize_default,
    custom_compare_ext_default,      custom_fixed_length_default};

/**
 * @brief Boxes a `struct AbstractHttpActor *` pointer into an OCaml custom
 * block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_abstract_http_actor(struct AbstractHttpActor *p) {
  value v =
      caml_alloc_custom_mem(&cdd_ops_abstract_http_actor,
                            sizeof(struct cdd_wrap_abstract_http_actor), 64u);
  struct cdd_wrap_abstract_http_actor *w =
      (struct cdd_wrap_abstract_http_actor *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct AbstractHttpActor *` pointer from an OCaml custom
 * block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct AbstractHttpActor *cdd_unbox_abstract_http_actor(value v) {
  struct cdd_wrap_abstract_http_actor *w =
      (struct cdd_wrap_abstract_http_actor *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_actor_of_ptr(value v);
/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_actor`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
#endif
value cdd_ocaml_abstract_http_actor_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_abstract_http_actor(
      (struct AbstractHttpActor *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_actor_to_ptr(value v);
/**
 * @brief Extracts the raw C pointer from boxed handle `abstract_http_actor`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
#endif
value cdd_ocaml_abstract_http_actor_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_abstract_http_actor(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_actor_is_valid(value v);
/**
 * @brief Checks whether boxed handle `abstract_http_actor` still wraps a
 * non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
#endif
value cdd_ocaml_abstract_http_actor_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_abstract_http_actor(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct AbstractHttpProcess`. */
struct cdd_wrap_abstract_http_process {
  struct AbstractHttpProcess
      *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct AbstractHttpProcess` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_abstract_http_process(value v) {
  struct cdd_wrap_abstract_http_process *w =
      (struct cdd_wrap_abstract_http_process *)Data_custom_val(v);
  w->ptr = NULL;
}

/**
 * @brief Pointer-identity comparator for `struct AbstractHttpProcess` custom
 * blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_abstract_http_process(value v1, value v2) {
  const struct cdd_wrap_abstract_http_process *a =
      (const struct cdd_wrap_abstract_http_process *)Data_custom_val(v1);
  const struct cdd_wrap_abstract_http_process *b =
      (const struct cdd_wrap_abstract_http_process *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct AbstractHttpProcess` custom blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_abstract_http_process(value v) {
  const struct cdd_wrap_abstract_http_process *w =
      (const struct cdd_wrap_abstract_http_process *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct AbstractHttpProcess`.
 */
static struct custom_operations cdd_ops_abstract_http_process = {
    "cdd_ocaml.abstract_http_process", cdd_finalize_abstract_http_process,
    cdd_compare_abstract_http_process, cdd_hash_abstract_http_process,
    custom_serialize_default,          custom_deserialize_default,
    custom_compare_ext_default,        custom_fixed_length_default};

/**
 * @brief Boxes a `struct AbstractHttpProcess *` pointer into an OCaml custom
 * block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_abstract_http_process(struct AbstractHttpProcess *p) {
  value v =
      caml_alloc_custom_mem(&cdd_ops_abstract_http_process,
                            sizeof(struct cdd_wrap_abstract_http_process), 64u);
  struct cdd_wrap_abstract_http_process *w =
      (struct cdd_wrap_abstract_http_process *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct AbstractHttpProcess *` pointer from an OCaml custom
 * block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct AbstractHttpProcess *cdd_unbox_abstract_http_process(value v) {
  struct cdd_wrap_abstract_http_process *w =
      (struct cdd_wrap_abstract_http_process *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_process_of_ptr(value v);
/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_process`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
#endif
value cdd_ocaml_abstract_http_process_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_abstract_http_process(
      (struct AbstractHttpProcess *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_process_to_ptr(value v);
/**
 * @brief Extracts the raw C pointer from boxed handle `abstract_http_process`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
#endif
value cdd_ocaml_abstract_http_process_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_abstract_http_process(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_abstract_http_process_is_valid(value v);
/**
 * @brief Checks whether boxed handle `abstract_http_process` still wraps a
 * non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
#endif
value cdd_ocaml_abstract_http_process_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_abstract_http_process(v) != NULL));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_const_c_abstract_http_err_acces(value _unit);
/**
 * @brief Returns host compile-time value of `C_ABSTRACT_HTTP_ERR_ACCES`.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml integer.
 */
#endif
value cdd_ocaml_const_c_abstract_http_err_acces(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)C_ABSTRACT_HTTP_ERR_ACCES));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_const_c_abstract_http_err_exist(value _unit);
/**
 * @brief Returns host compile-time value of `C_ABSTRACT_HTTP_ERR_EXIST`.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml integer.
 */
#endif
value cdd_ocaml_const_c_abstract_http_err_exist(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)C_ABSTRACT_HTTP_ERR_EXIST));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_const_c_abstract_http_err_loop(value _unit);
/**
 * @brief Returns host compile-time value of `C_ABSTRACT_HTTP_ERR_LOOP`.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml integer.
 */
#endif
value cdd_ocaml_const_c_abstract_http_err_loop(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)C_ABSTRACT_HTTP_ERR_LOOP));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_const_c_abstract_http_err_connrefused(value _unit);
/**
 * @brief Returns host compile-time value of `C_ABSTRACT_HTTP_ERR_CONNREFUSED`.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml integer.
 */
#endif
value cdd_ocaml_const_c_abstract_http_err_connrefused(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)C_ABSTRACT_HTTP_ERR_CONNREFUSED));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_const_c_abstract_http_err_hostunreach(value _unit);
/**
 * @brief Returns host compile-time value of `C_ABSTRACT_HTTP_ERR_HOSTUNREACH`.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml integer.
 */
#endif
value cdd_ocaml_const_c_abstract_http_err_hostunreach(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)C_ABSTRACT_HTTP_ERR_HOSTUNREACH));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_const_c_abstract_http_err_canceled(value _unit);
/**
 * @brief Returns host compile-time value of `C_ABSTRACT_HTTP_ERR_CANCELED`.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml integer.
 */
#endif
value cdd_ocaml_const_c_abstract_http_err_canceled(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)C_ABSTRACT_HTTP_ERR_CANCELED));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_http_header(value _unit);
/**
 * @brief Returns `sizeof(struct HttpHeader)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_http_header(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct HttpHeader)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_header_key(value _unit);
/**
 * @brief Returns `offsetof(struct HttpHeader, key)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_header_key(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpHeader, key)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_header_value(value _unit);
/**
 * @brief Returns `offsetof(struct HttpHeader, value)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_header_value(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpHeader, value)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_http_headers(value _unit);
/**
 * @brief Returns `sizeof(struct HttpHeaders)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_http_headers(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct HttpHeaders)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_headers_headers(value _unit);
/**
 * @brief Returns `offsetof(struct HttpHeaders, headers)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_headers_headers(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpHeaders, headers)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_headers_count(value _unit);
/**
 * @brief Returns `offsetof(struct HttpHeaders, count)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_headers_count(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpHeaders, count)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_headers_capacity(value _unit);
/**
 * @brief Returns `offsetof(struct HttpHeaders, capacity)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_headers_capacity(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpHeaders, capacity)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_http_part(value _unit);
/**
 * @brief Returns `sizeof(struct HttpPart)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_http_part(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct HttpPart)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_part_name(value _unit);
/**
 * @brief Returns `offsetof(struct HttpPart, name)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_part_name(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpPart, name)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_part_filename(value _unit);
/**
 * @brief Returns `offsetof(struct HttpPart, filename)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_part_filename(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpPart, filename)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_part_content_type(value _unit);
/**
 * @brief Returns `offsetof(struct HttpPart, content_type)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_part_content_type(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpPart, content_type)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_part_headers(value _unit);
/**
 * @brief Returns `offsetof(struct HttpPart, headers)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_part_headers(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpPart, headers)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_part_data(value _unit);
/**
 * @brief Returns `offsetof(struct HttpPart, data)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_part_data(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpPart, data)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_part_data_len(value _unit);
/**
 * @brief Returns `offsetof(struct HttpPart, data_len)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_part_data_len(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpPart, data_len)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_http_parts(value _unit);
/**
 * @brief Returns `sizeof(struct HttpParts)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_http_parts(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct HttpParts)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_parts_parts(value _unit);
/**
 * @brief Returns `offsetof(struct HttpParts, parts)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_parts_parts(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpParts, parts)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_parts_count(value _unit);
/**
 * @brief Returns `offsetof(struct HttpParts, count)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_parts_count(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpParts, count)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_parts_capacity(value _unit);
/**
 * @brief Returns `offsetof(struct HttpParts, capacity)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_parts_capacity(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpParts, capacity)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_http_request(value _unit);
/**
 * @brief Returns `sizeof(struct HttpRequest)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_http_request(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct HttpRequest)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_url(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, url)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_url(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRequest, url)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_method_(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, method)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_method_(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRequest, method)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_headers(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, headers)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_headers(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRequest, headers)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_body(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, body)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_body(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRequest, body)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_body_len(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, body_len)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_body_len(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRequest, body_len)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_parts(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, parts)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_parts(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRequest, parts)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_on_chunk(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, on_chunk)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_on_chunk(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRequest, on_chunk)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_on_chunk_user_data(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, on_chunk_user_data)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_on_chunk_user_data(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRequest, on_chunk_user_data)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_read_chunk(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, read_chunk)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_read_chunk(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRequest, read_chunk)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_read_chunk_user_data(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, read_chunk_user_data)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_read_chunk_user_data(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct HttpRequest, read_chunk_user_data)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_expected_body_len(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, expected_body_len)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_expected_body_len(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRequest, expected_body_len)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_on_progress(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, on_progress)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_on_progress(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRequest, on_progress)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_on_progress_user_data(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, on_progress_user_data)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_on_progress_user_data(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct HttpRequest, on_progress_user_data)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_cancel_token(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, cancel_token)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_cancel_token(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRequest, cancel_token)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_ws_ctx(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, ws_ctx)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_ws_ctx(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRequest, ws_ctx)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_request_sse_ctx(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRequest, sse_ctx)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_request_sse_ctx(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRequest, sse_ctx)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_http_response(value _unit);
/**
 * @brief Returns `sizeof(struct HttpResponse)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_http_response(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct HttpResponse)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_response_status_code(value _unit);
/**
 * @brief Returns `offsetof(struct HttpResponse, status_code)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_response_status_code(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpResponse, status_code)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_response_headers(value _unit);
/**
 * @brief Returns `offsetof(struct HttpResponse, headers)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_response_headers(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpResponse, headers)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_response_body(value _unit);
/**
 * @brief Returns `offsetof(struct HttpResponse, body)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_response_body(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpResponse, body)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_response_body_len(value _unit);
/**
 * @brief Returns `offsetof(struct HttpResponse, body_len)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_response_body_len(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpResponse, body_len)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_http_cookie(value _unit);
/**
 * @brief Returns `sizeof(struct HttpCookie)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_http_cookie(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct HttpCookie)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_cookie_name(value _unit);
/**
 * @brief Returns `offsetof(struct HttpCookie, name)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_cookie_name(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpCookie, name)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_cookie_value(value _unit);
/**
 * @brief Returns `offsetof(struct HttpCookie, value)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_cookie_value(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpCookie, value)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_cookie_domain(value _unit);
/**
 * @brief Returns `offsetof(struct HttpCookie, domain)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_cookie_domain(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpCookie, domain)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_cookie_path(value _unit);
/**
 * @brief Returns `offsetof(struct HttpCookie, path)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_cookie_path(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpCookie, path)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_cookie_same_site(value _unit);
/**
 * @brief Returns `offsetof(struct HttpCookie, same_site)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_cookie_same_site(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpCookie, same_site)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_cookie_expires(value _unit);
/**
 * @brief Returns `offsetof(struct HttpCookie, expires)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_cookie_expires(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpCookie, expires)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_cookie_secure(value _unit);
/**
 * @brief Returns `offsetof(struct HttpCookie, secure)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_cookie_secure(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpCookie, secure)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_cookie_http_only(value _unit);
/**
 * @brief Returns `offsetof(struct HttpCookie, http_only)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_cookie_http_only(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpCookie, http_only)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_http_cookie_jar(value _unit);
/**
 * @brief Returns `sizeof(struct HttpCookieJar)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_http_cookie_jar(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct HttpCookieJar)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_cookie_jar_cookies(value _unit);
/**
 * @brief Returns `offsetof(struct HttpCookieJar, cookies)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_cookie_jar_cookies(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpCookieJar, cookies)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_cookie_jar_count(value _unit);
/**
 * @brief Returns `offsetof(struct HttpCookieJar, count)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_cookie_jar_count(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpCookieJar, count)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_cookie_jar_capacity(value _unit);
/**
 * @brief Returns `offsetof(struct HttpCookieJar, capacity)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_cookie_jar_capacity(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpCookieJar, capacity)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_modality_context(value _unit);
/**
 * @brief Returns `sizeof(struct ModalityContext)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_modality_context(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct ModalityContext)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_modality_context_modality(value _unit);
/**
 * @brief Returns `offsetof(struct ModalityContext, modality)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_modality_context_modality(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ModalityContext, modality)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_modality_context_internal_ctx(value _unit);
/**
 * @brief Returns `offsetof(struct ModalityContext, internal_ctx)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_modality_context_internal_ctx(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ModalityContext, internal_ctx)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_http_future(value _unit);
/**
 * @brief Returns `sizeof(struct HttpFuture)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_http_future(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct HttpFuture)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_future_is_ready(value _unit);
/**
 * @brief Returns `offsetof(struct HttpFuture, is_ready)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_future_is_ready(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpFuture, is_ready)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_future_error_code(value _unit);
/**
 * @brief Returns `offsetof(struct HttpFuture, error_code)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_future_error_code(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpFuture, error_code)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_future_response(value _unit);
/**
 * @brief Returns `offsetof(struct HttpFuture, response)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_future_response(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpFuture, response)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_future_internal_state(value _unit);
/**
 * @brief Returns `offsetof(struct HttpFuture, internal_state)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_future_internal_state(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpFuture, internal_state)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_http_multi_request(value _unit);
/**
 * @brief Returns `sizeof(struct HttpMultiRequest)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_http_multi_request(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct HttpMultiRequest)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_multi_request_requests(value _unit);
/**
 * @brief Returns `offsetof(struct HttpMultiRequest, requests)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_multi_request_requests(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpMultiRequest, requests)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_multi_request_count(value _unit);
/**
 * @brief Returns `offsetof(struct HttpMultiRequest, count)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_multi_request_count(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpMultiRequest, count)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_multi_request_capacity(value _unit);
/**
 * @brief Returns `offsetof(struct HttpMultiRequest, capacity)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_multi_request_capacity(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpMultiRequest, capacity)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_http_config(value _unit);
/**
 * @brief Returns `sizeof(struct HttpConfig)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_http_config(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct HttpConfig)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_timeout_ms(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, timeout_ms)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_timeout_ms(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, timeout_ms)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_connect_timeout_ms(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, connect_timeout_ms)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_connect_timeout_ms(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, connect_timeout_ms)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_read_timeout_ms(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, read_timeout_ms)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_read_timeout_ms(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, read_timeout_ms)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_write_timeout_ms(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, write_timeout_ms)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_write_timeout_ms(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, write_timeout_ms)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_verify_peer(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, verify_peer)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_verify_peer(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, verify_peer)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_verify_host(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, verify_host)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_verify_host(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, verify_host)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_follow_redirects(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, follow_redirects)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_follow_redirects(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, follow_redirects)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_user_agent(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, user_agent)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_user_agent(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, user_agent)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_proxy_url(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, proxy_url)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_proxy_url(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, proxy_url)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_proxy_username(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, proxy_username)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_proxy_username(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, proxy_username)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_proxy_password(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, proxy_password)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_proxy_password(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, proxy_password)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_retry_count(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, retry_count)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_retry_count(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, retry_count)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_retry_policy(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, retry_policy)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_retry_policy(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, retry_policy)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_cookie_jar(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, cookie_jar)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_cookie_jar(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, cookie_jar)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_modality(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, modality)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_modality(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, modality)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_min_threads(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, min_threads)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_min_threads(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, min_threads)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_max_threads(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, max_threads)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_max_threads(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, max_threads)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_version_mask(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, version_mask)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_version_mask(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, version_mask)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_tls_version_mask(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, tls_version_mask)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_tls_version_mask(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, tls_version_mask)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_http3_fallback(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, http3_fallback)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_http3_fallback(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, http3_fallback)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_ca_path(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, ca_path)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_ca_path(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, ca_path)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_ca_buffer(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, ca_buffer)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_ca_buffer(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, ca_buffer)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_ca_buffer_len(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, ca_buffer_len)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_ca_buffer_len(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, ca_buffer_len)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_client_cert_path(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, client_cert_path)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_client_cert_path(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, client_cert_path)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_client_key_path(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, client_key_path)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_client_key_path(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, client_key_path)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_cert_pin_sha256(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, cert_pin_sha256)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_cert_pin_sha256(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, cert_pin_sha256)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_keep_alive_enabled(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, keep_alive_enabled)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_keep_alive_enabled(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, keep_alive_enabled)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_keep_alive_idle_ms(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, keep_alive_idle_ms)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_keep_alive_idle_ms(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, keep_alive_idle_ms)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_config_max_idle_conns(value _unit);
/**
 * @brief Returns `offsetof(struct HttpConfig, max_idle_conns)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_config_max_idle_conns(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpConfig, max_idle_conns)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_http_client(value _unit);
/**
 * @brief Returns `sizeof(struct HttpClient)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_http_client(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct HttpClient)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_client_transport(value _unit);
/**
 * @brief Returns `offsetof(struct HttpClient, transport)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_client_transport(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpClient, transport)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_client_send(value _unit);
/**
 * @brief Returns `offsetof(struct HttpClient, send)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_client_send(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpClient, send)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_client_send_multi(value _unit);
/**
 * @brief Returns `offsetof(struct HttpClient, send_multi)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_client_send_multi(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpClient, send_multi)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_client_base_url(value _unit);
/**
 * @brief Returns `offsetof(struct HttpClient, base_url)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_client_base_url(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpClient, base_url)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_client_config(value _unit);
/**
 * @brief Returns `offsetof(struct HttpClient, config)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_client_config(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpClient, config)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_client_loop(value _unit);
/**
 * @brief Returns `offsetof(struct HttpClient, loop)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_client_loop(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpClient, loop)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_client_thread_pool(value _unit);
/**
 * @brief Returns `offsetof(struct HttpClient, thread_pool)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_client_thread_pool(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpClient, thread_pool)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_client_message_bus(value _unit);
/**
 * @brief Returns `offsetof(struct HttpClient, message_bus)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_client_message_bus(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpClient, message_bus)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_client_use_multiprocess_ipc(value _unit);
/**
 * @brief Returns `offsetof(struct HttpClient, use_multiprocess_ipc)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_client_use_multiprocess_ipc(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpClient, use_multiprocess_ipc)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_cmp_app_config(value _unit);
/**
 * @brief Returns `sizeof(struct CmpAppConfig)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_cmp_app_config(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct CmpAppConfig)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_cmp_app_config_modality(value _unit);
/**
 * @brief Returns `offsetof(struct CmpAppConfig, modality)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_cmp_app_config_modality(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct CmpAppConfig, modality)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_cmp_app_config_min_threads(value _unit);
/**
 * @brief Returns `offsetof(struct CmpAppConfig, min_threads)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_cmp_app_config_min_threads(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct CmpAppConfig, min_threads)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_cmp_app_config_max_threads(value _unit);
/**
 * @brief Returns `offsetof(struct CmpAppConfig, max_threads)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_cmp_app_config_max_threads(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct CmpAppConfig, max_threads)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_cmp_progress_binding(value _unit);
/**
 * @brief Returns `sizeof(struct CmpProgressBinding)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_cmp_progress_binding(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct CmpProgressBinding)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_cmp_progress_binding_ui_component(value _unit);
/**
 * @brief Returns `offsetof(struct CmpProgressBinding, ui_component)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_cmp_progress_binding_ui_component(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct CmpProgressBinding, ui_component)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_cmp_progress_binding_update_progress(value _unit);
/**
 * @brief Returns `offsetof(struct CmpProgressBinding, update_progress)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_cmp_progress_binding_update_progress(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct CmpProgressBinding, update_progress)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_cmp_progress_binding_cancel_requested(value _unit);
/**
 * @brief Returns `offsetof(struct CmpProgressBinding, cancel_requested)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_cmp_progress_binding_cancel_requested(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct CmpProgressBinding, cancel_requested)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_cmp_progress_binding_framework_cb(value _unit);
/**
 * @brief Returns `offsetof(struct CmpProgressBinding, framework_cb)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_cmp_progress_binding_framework_cb(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct CmpProgressBinding, framework_cb)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_cmp_progress_binding_context(value _unit);
/**
 * @brief Returns `offsetof(struct CmpProgressBinding, context)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_cmp_progress_binding_context(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct CmpProgressBinding, context)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_http_loop_hooks(value _unit);
/**
 * @brief Returns `sizeof(struct HttpLoopHooks)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_http_loop_hooks(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct HttpLoopHooks)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_loop_hooks_external_context(value _unit);
/**
 * @brief Returns `offsetof(struct HttpLoopHooks, external_context)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_loop_hooks_external_context(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpLoopHooks, external_context)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_loop_hooks_add_fd(value _unit);
/**
 * @brief Returns `offsetof(struct HttpLoopHooks, add_fd)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_loop_hooks_add_fd(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpLoopHooks, add_fd)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_loop_hooks_mod_fd(value _unit);
/**
 * @brief Returns `offsetof(struct HttpLoopHooks, mod_fd)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_loop_hooks_mod_fd(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpLoopHooks, mod_fd)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_loop_hooks_remove_fd(value _unit);
/**
 * @brief Returns `offsetof(struct HttpLoopHooks, remove_fd)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_loop_hooks_remove_fd(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpLoopHooks, remove_fd)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_loop_hooks_add_timer(value _unit);
/**
 * @brief Returns `offsetof(struct HttpLoopHooks, add_timer)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_loop_hooks_add_timer(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpLoopHooks, add_timer)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_loop_hooks_cancel_timer(value _unit);
/**
 * @brief Returns `offsetof(struct HttpLoopHooks, cancel_timer)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_loop_hooks_cancel_timer(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpLoopHooks, cancel_timer)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_loop_hooks_wakeup(value _unit);
/**
 * @brief Returns `offsetof(struct HttpLoopHooks, wakeup)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_loop_hooks_wakeup(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpLoopHooks, wakeup)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_abstract_http_thread_pool_hooks(value _unit);
/**
 * @brief Returns `sizeof(struct AbstractHttpThreadPoolHooks)` as an OCaml
 * integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_abstract_http_thread_pool_hooks(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct AbstractHttpThreadPoolHooks)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_thread_pool_hooks_external_context(
    value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpThreadPoolHooks,
 * external_context)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_thread_pool_hooks_external_context(
    value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long(
      (long)offsetof(struct AbstractHttpThreadPoolHooks, external_context)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_thread_pool_hooks_push(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpThreadPoolHooks, push)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_thread_pool_hooks_push(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct AbstractHttpThreadPoolHooks, push)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_abstract_http_coroutine_hooks(value _unit);
/**
 * @brief Returns `sizeof(struct AbstractHttpCoroutineHooks)` as an OCaml
 * integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_abstract_http_coroutine_hooks(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct AbstractHttpCoroutineHooks)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_coroutine_hooks_init(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpCoroutineHooks, init)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_coroutine_hooks_init(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct AbstractHttpCoroutineHooks, init)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_coroutine_hooks_free(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpCoroutineHooks, free)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_coroutine_hooks_free(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct AbstractHttpCoroutineHooks, free)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_coroutine_hooks_resume(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpCoroutineHooks, resume)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_coroutine_hooks_resume(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct AbstractHttpCoroutineHooks, resume)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_coroutine_hooks_yield(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpCoroutineHooks, yield)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_coroutine_hooks_yield(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct AbstractHttpCoroutineHooks, yield)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_coroutine_hooks_is_done(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpCoroutineHooks, is_done)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_coroutine_hooks_is_done(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct AbstractHttpCoroutineHooks, is_done)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_abstract_http_message(value _unit);
/**
 * @brief Returns `sizeof(struct AbstractHttpMessage)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_abstract_http_message(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct AbstractHttpMessage)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_message_type_(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpMessage, type)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_message_type_(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct AbstractHttpMessage, type)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_message_payload(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpMessage, payload)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_message_payload(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct AbstractHttpMessage, payload)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_message_sender(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpMessage, sender)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_message_sender(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct AbstractHttpMessage, sender)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_message_receiver(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpMessage, receiver)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_message_receiver(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct AbstractHttpMessage, receiver)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_abstract_http_actor_hooks(value _unit);
/**
 * @brief Returns `sizeof(struct AbstractHttpActorHooks)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_abstract_http_actor_hooks(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct AbstractHttpActorHooks)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_init(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpActorHooks, bus_init)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_init(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct AbstractHttpActorHooks, bus_init)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_free(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpActorHooks, bus_free)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_free(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct AbstractHttpActorHooks, bus_free)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_process(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpActorHooks, bus_process)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_process(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct AbstractHttpActorHooks, bus_process)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_spawn(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpActorHooks, actor_spawn)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_spawn(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct AbstractHttpActorHooks, actor_spawn)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_send(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpActorHooks, actor_send)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_send(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct AbstractHttpActorHooks, actor_send)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_get_state(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpActorHooks, actor_get_state)` as
 * an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_get_state(
    value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct AbstractHttpActorHooks, actor_get_state)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_get_name(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpActorHooks, actor_get_name)` as
 * an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_get_name(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct AbstractHttpActorHooks, actor_get_name)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_abstract_http_ipc_pipe(value _unit);
/**
 * @brief Returns `sizeof(struct AbstractHttpIpcPipe)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_abstract_http_ipc_pipe(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct AbstractHttpIpcPipe)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_ipc_pipe_read_handle(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpIpcPipe, read_handle)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_ipc_pipe_read_handle(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct AbstractHttpIpcPipe, read_handle)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_ipc_pipe_write_handle(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpIpcPipe, write_handle)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_ipc_pipe_write_handle(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct AbstractHttpIpcPipe, write_handle)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_abstract_http_process_hooks(value _unit);
/**
 * @brief Returns `sizeof(struct AbstractHttpProcessHooks)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_abstract_http_process_hooks(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct AbstractHttpProcessHooks)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_process_hooks_spawn(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpProcessHooks, spawn)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_process_hooks_spawn(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct AbstractHttpProcessHooks, spawn)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_process_hooks_wait_and_free(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpProcessHooks, wait_and_free)` as
 * an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_process_hooks_wait_and_free(
    value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct AbstractHttpProcessHooks, wait_and_free)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_process_hooks_ipc_write(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpProcessHooks, ipc_write)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_process_hooks_ipc_write(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct AbstractHttpProcessHooks, ipc_write)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_abstract_http_process_hooks_ipc_read(value _unit);
/**
 * @brief Returns `offsetof(struct AbstractHttpProcessHooks, ipc_read)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_abstract_http_process_hooks_ipc_read(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct AbstractHttpProcessHooks, ipc_read)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_http_raw_tls_hooks(value _unit);
/**
 * @brief Returns `sizeof(struct HttpRawTlsHooks)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_http_raw_tls_hooks(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct HttpRawTlsHooks)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_raw_tls_hooks_provider_data(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRawTlsHooks, provider_data)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_raw_tls_hooks_provider_data(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRawTlsHooks, provider_data)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_raw_tls_hooks_open_(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRawTlsHooks, open)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_raw_tls_hooks_open_(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRawTlsHooks, open)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_raw_tls_hooks_handshake(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRawTlsHooks, handshake)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_raw_tls_hooks_handshake(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRawTlsHooks, handshake)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_raw_tls_hooks_read(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRawTlsHooks, read)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_raw_tls_hooks_read(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRawTlsHooks, read)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_raw_tls_hooks_write(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRawTlsHooks, write)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_raw_tls_hooks_write(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRawTlsHooks, write)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_http_raw_tls_hooks_close(value _unit);
/**
 * @brief Returns `offsetof(struct HttpRawTlsHooks, close)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_http_raw_tls_hooks_close(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct HttpRawTlsHooks, close)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_c_abstract_http_ws_event(value _unit);
/**
 * @brief Returns `sizeof(struct c_abstract_http_ws_event)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_c_abstract_http_ws_event(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct c_abstract_http_ws_event)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_c_abstract_http_ws_event_opcode(value _unit);
/**
 * @brief Returns `offsetof(struct c_abstract_http_ws_event, opcode)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_c_abstract_http_ws_event_opcode(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct c_abstract_http_ws_event, opcode)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_c_abstract_http_ws_event_payload(value _unit);
/**
 * @brief Returns `offsetof(struct c_abstract_http_ws_event, payload)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_c_abstract_http_ws_event_payload(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct c_abstract_http_ws_event, payload)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_c_abstract_http_ws_event_payload_len(value _unit);
/**
 * @brief Returns `offsetof(struct c_abstract_http_ws_event, payload_len)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_c_abstract_http_ws_event_payload_len(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct c_abstract_http_ws_event, payload_len)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_c_abstract_http_ws_event_is_fin(value _unit);
/**
 * @brief Returns `offsetof(struct c_abstract_http_ws_event, is_fin)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_c_abstract_http_ws_event_is_fin(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct c_abstract_http_ws_event, is_fin)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_c_abstract_http_ws_config(value _unit);
/**
 * @brief Returns `sizeof(struct c_abstract_http_ws_config)` as an OCaml
 * integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_c_abstract_http_ws_config(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct c_abstract_http_ws_config)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_c_abstract_http_ws_config_custom_headers(value _unit);
/**
 * @brief Returns `offsetof(struct c_abstract_http_ws_config, custom_headers)`
 * as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_c_abstract_http_ws_config_custom_headers(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long(
      (long)offsetof(struct c_abstract_http_ws_config, custom_headers)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_c_abstract_http_ws_config_subprotocols(value _unit);
/**
 * @brief Returns `offsetof(struct c_abstract_http_ws_config, subprotocols)` as
 * an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_c_abstract_http_ws_config_subprotocols(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct c_abstract_http_ws_config, subprotocols)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_c_abstract_http_ws_config_masking_preference(
    value _unit);
/**
 * @brief Returns `offsetof(struct c_abstract_http_ws_config,
 * masking_preference)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_c_abstract_http_ws_config_masking_preference(
    value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long(
      (long)offsetof(struct c_abstract_http_ws_config, masking_preference)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_c_abstract_http_sse_event(value _unit);
/**
 * @brief Returns `sizeof(struct c_abstract_http_sse_event)` as an OCaml
 * integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_c_abstract_http_sse_event(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct c_abstract_http_sse_event)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_c_abstract_http_sse_event_id(value _unit);
/**
 * @brief Returns `offsetof(struct c_abstract_http_sse_event, id)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_c_abstract_http_sse_event_id(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct c_abstract_http_sse_event, id)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_c_abstract_http_sse_event_event(value _unit);
/**
 * @brief Returns `offsetof(struct c_abstract_http_sse_event, event)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_c_abstract_http_sse_event_event(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct c_abstract_http_sse_event, event)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_c_abstract_http_sse_event_data(value _unit);
/**
 * @brief Returns `offsetof(struct c_abstract_http_sse_event, data)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_c_abstract_http_sse_event_data(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct c_abstract_http_sse_event, data)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_c_abstract_http_sse_event_data_len(value _unit);
/**
 * @brief Returns `offsetof(struct c_abstract_http_sse_event, data_len)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_c_abstract_http_sse_event_data_len(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(
      Val_long((long)offsetof(struct c_abstract_http_sse_event, data_len)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_c_abstract_http_sse_config(value _unit);
/**
 * @brief Returns `sizeof(struct c_abstract_http_sse_config)` as an OCaml
 * integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
#endif
value cdd_ocaml_sizeof_c_abstract_http_sse_config(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct c_abstract_http_sse_config)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_c_abstract_http_sse_config_last_event_id(value _unit);
/**
 * @brief Returns `offsetof(struct c_abstract_http_sse_config, last_event_id)`
 * as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_c_abstract_http_sse_config_last_event_id(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long(
      (long)offsetof(struct c_abstract_http_sse_config, last_event_id)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_c_abstract_http_sse_config_retry_timeout_ms(
    value _unit);
/**
 * @brief Returns `offsetof(struct c_abstract_http_sse_config,
 * retry_timeout_ms)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
#endif
value cdd_ocaml_offsetof_c_abstract_http_sse_config_retry_timeout_ms(
    value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long(
      (long)offsetof(struct c_abstract_http_sse_config, retry_timeout_ms)));
}

/**
 * @brief Populates `struct CmpAppConfig` from an OCaml record value.
 * @param v OCaml record value.
 * @param dst Destination C struct pointer.
 */
static void cdd_ml_to_c_cmp_app_config(value v, struct CmpAppConfig *dst) {
  size_t _ai;
  (void)_ai;
  memset(dst, 0, sizeof(*dst));
  dst->modality = (int32_t)Int32_val(Field(v, 0u));
  dst->min_threads = (size_t)Long_val(Field(v, 1u));
  dst->max_threads = (size_t)Long_val(Field(v, 2u));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_strdup(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_strdup`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_strdup(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  char *_in_0 = NULL;
  void *_in_1;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  _in_1 = (void *)Nativeint_val(_p1);
  _ret = c_abstract_http_strdup((const char *)_in_0, _in_1);
  if (_in_0)
    CDD_OCAML_FREE_HEAP(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_client_send(value _p0, value _p1, value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `http_client_send`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_client_send(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpClient *_in_0;
  struct HttpRequest *_in_1;
  void *_in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpClient *)Nativeint_val(_p0);
  _in_1 = (struct HttpRequest *)Nativeint_val(_p1);
  _in_2 = (void *)Nativeint_val(_p2);
  caml_release_runtime_system();
  _ret = http_client_send(_in_0, _in_1, _in_2);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_client_send_multi(value _p0, value _p1, value _p2,
                                           value _p3, value _p4, value _p5,
                                           value _p6);
/**
 * @brief Native OCaml 5.5 C stub for `http_client_send_multi`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @param _p6 Input OCaml value 6.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_client_send_multi(value _p0, value _p1, value _p2,
                                           value _p3, value _p4, value _p5,
                                           value _p6) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam2(_p5, _p6);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpClient *_in_0;
  void *_in_1;
  size_t _in_2;
  void *_in_3;
  http_multi_progress_cb _in_4;
  void *_in_5;
  int32_t _in_6;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpClient *)Nativeint_val(_p0);
  _in_1 = (void *)Nativeint_val(_p1);
  _in_2 = (size_t)Long_val(_p2);
  _in_3 = (void *)Nativeint_val(_p3);
  {
    union {
      intnat _raw;
      http_multi_progress_cb _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p4);
    _in_4 = _ufp._fn;
  }
  _in_5 = (void *)Nativeint_val(_p5);
  _in_6 = (int32_t)Int32_val(_p6);
  caml_release_runtime_system();
  _ret =
      http_client_send_multi(_in_0, _in_1, _in_2, _in_3, _in_4, _in_5, _in_6);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_client_send_multi_byte(value *argv, int argn);
/**
 * @brief Bytecode trampoline (>5 arguments) for `http_client_send_multi`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (7).
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_client_send_multi_byte(value *argv, int argn) {
  (void)argn;
  return cdd_ocaml_nat_http_client_send_multi(
      argv[0], argv[1], argv[2], argv[3], argv[4], argv[5], argv[6]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_headers_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_headers_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_headers_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpHeaders *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpHeaders *)Nativeint_val(_p0);
  _ret = http_headers_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_headers_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_headers_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_headers_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpHeaders *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpHeaders *)Nativeint_val(_p0);
  _ret = http_headers_free(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_headers_add(value _p0, value _p1, value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `http_headers_add`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_headers_add(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpHeaders *_in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpHeaders *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  _ret = http_headers_add(_in_0, (const char *)_in_1, (const char *)_in_2);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_headers_get(value _p0, value _p1, value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `http_headers_get`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_headers_get(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  const struct HttpHeaders *_in_0;
  char *_in_1 = NULL;
  void *_in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct HttpHeaders *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (void *)Nativeint_val(_p2);
  _ret = http_headers_get(_in_0, (const char *)_in_1, _in_2);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_headers_remove(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `http_headers_remove`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_headers_remove(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpHeaders *_in_0;
  char *_in_1 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpHeaders *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _ret = http_headers_remove(_in_0, (const char *)_in_1);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_cookie_jar_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_cookie_jar_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_cookie_jar_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpCookieJar *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpCookieJar *)Nativeint_val(_p0);
  _ret = http_cookie_jar_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_cookie_jar_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_cookie_jar_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_cookie_jar_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpCookieJar *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpCookieJar *)Nativeint_val(_p0);
  _ret = http_cookie_jar_free(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_cookie_jar_set(value _p0, value _p1, value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `http_cookie_jar_set`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_cookie_jar_set(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpCookieJar *_in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpCookieJar *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  _ret = http_cookie_jar_set(_in_0, (const char *)_in_1, (const char *)_in_2);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_cookie_jar_get(value _p0, value _p1, value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `http_cookie_jar_get`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_cookie_jar_get(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  const struct HttpCookieJar *_in_0;
  char *_in_1 = NULL;
  void *_in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct HttpCookieJar *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (void *)Nativeint_val(_p2);
  _ret = http_cookie_jar_get(_in_0, (const char *)_in_1, _in_2);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_cookie_jar_parse_set_cookie(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `http_cookie_jar_parse_set_cookie`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_cookie_jar_parse_set_cookie(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpCookieJar *_in_0;
  char *_in_1 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpCookieJar *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _ret = http_cookie_jar_parse_set_cookie(_in_0, (const char *)_in_1);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_cookie_jar_build_header(value _p0, value _p1,
                                                 value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `http_cookie_jar_build_header`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_cookie_jar_build_header(value _p0, value _p1,
                                                 value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  const struct HttpCookieJar *_in_0;
  char *_in_1 = NULL;
  void *_in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct HttpCookieJar *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (void *)Nativeint_val(_p2);
  _ret = http_cookie_jar_build_header(_in_0, (const char *)_in_1, _in_2);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_config_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_config_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_config_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpConfig *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpConfig *)Nativeint_val(_p0);
  _ret = http_config_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_config_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_config_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_config_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpConfig *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpConfig *)Nativeint_val(_p0);
  _ret = http_config_free(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_client_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_client_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_client_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpClient *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpClient *)Nativeint_val(_p0);
  _ret = http_client_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_client_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_client_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_client_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpClient *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpClient *)Nativeint_val(_p0);
  _ret = http_client_free(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_request_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  _ret = http_request_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_request_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  _ret = http_request_free(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_modality_context_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_modality_context_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_modality_context_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct ModalityContext *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ModalityContext *)Nativeint_val(_p0);
  _ret = http_modality_context_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_modality_context_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_modality_context_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_modality_context_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct ModalityContext *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ModalityContext *)Nativeint_val(_p0);
  _ret = http_modality_context_free(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_future_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_future_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_future_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpFuture *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpFuture *)Nativeint_val(_p0);
  _ret = http_future_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_future_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_future_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_future_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpFuture *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpFuture *)Nativeint_val(_p0);
  _ret = http_future_free(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_future_await(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_future_await`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_future_await(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpFuture *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpFuture *)Nativeint_val(_p0);
  caml_release_runtime_system();
  _ret = http_future_await(_in_0);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_future_cancel(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_future_cancel`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_future_cancel(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpFuture *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpFuture *)Nativeint_val(_p0);
  _ret = http_future_cancel(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_multi_request_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_multi_request_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_multi_request_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpMultiRequest *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpMultiRequest *)Nativeint_val(_p0);
  _ret = http_multi_request_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_multi_request_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_multi_request_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_multi_request_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpMultiRequest *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpMultiRequest *)Nativeint_val(_p0);
  _ret = http_multi_request_free(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_multi_request_add(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `http_multi_request_add`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_multi_request_add(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpMultiRequest *_in_0;
  struct HttpRequest *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpMultiRequest *)Nativeint_val(_p0);
  _in_1 = (struct HttpRequest *)Nativeint_val(_p1);
  _ret = http_multi_request_add(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_set_auth_bearer(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `http_request_set_auth_bearer`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_set_auth_bearer(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  char *_in_1 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _ret = http_request_set_auth_bearer(_in_0, (const char *)_in_1);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_set_auth_basic(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `http_request_set_auth_basic`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_set_auth_basic(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  char *_in_1 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _ret = http_request_set_auth_basic(_in_0, (const char *)_in_1);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_set_auth_basic_userpwd(value _p0, value _p1,
                                                        value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `http_request_set_auth_basic_userpwd`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_set_auth_basic_userpwd(value _p0, value _p1,
                                                        value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  _ret = http_request_set_auth_basic_userpwd(_in_0, (const char *)_in_1,
                                             (const char *)_in_2);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_init_oauth2_password_grant(
    value _p0, value _p1, value _p2, value _p3, value _p4, value _p5,
    value _p6);
/**
 * @brief Native OCaml 5.5 C stub for `http_request_init_oauth2_password_grant`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @param _p6 Input OCaml value 6.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_init_oauth2_password_grant(
    value _p0, value _p1, value _p2, value _p3, value _p4, value _p5,
    value _p6) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam2(_p5, _p6);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  char *_in_3 = NULL;
  char *_in_4 = NULL;
  char *_in_5 = NULL;
  char *_in_6 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p3);
    _in_3 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_3) {
      memcpy(_in_3, String_val(_p3), _slen);
      _in_3[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p4);
    _in_4 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_4) {
      memcpy(_in_4, String_val(_p4), _slen);
      _in_4[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p5);
    _in_5 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_5) {
      memcpy(_in_5, String_val(_p5), _slen);
      _in_5[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p6);
    _in_6 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_6) {
      memcpy(_in_6, String_val(_p6), _slen);
      _in_6[_slen] = '\0';
    }
  }
  _ret = http_request_init_oauth2_password_grant(
      _in_0, (const char *)_in_1, (const char *)_in_2, (const char *)_in_3,
      (const char *)_in_4, (const char *)_in_5, (const char *)_in_6);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  if (_in_3)
    CDD_OCAML_FREE_HEAP(_in_3);
  if (_in_4)
    CDD_OCAML_FREE_HEAP(_in_4);
  if (_in_5)
    CDD_OCAML_FREE_HEAP(_in_5);
  if (_in_6)
    CDD_OCAML_FREE_HEAP(_in_6);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_init_oauth2_password_grant_byte(value *argv,
                                                                 int argn);
/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `http_request_init_oauth2_password_grant`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (7).
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_init_oauth2_password_grant_byte(value *argv,
                                                                 int argn) {
  (void)argn;
  return cdd_ocaml_nat_http_request_init_oauth2_password_grant(
      argv[0], argv[1], argv[2], argv[3], argv[4], argv[5], argv[6]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant(
    value _p0, value _p1, value _p2, value _p3, value _p4, value _p5);
/**
 * @brief Native OCaml 5.5 C stub for
 * `http_request_init_oauth2_refresh_token_grant`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant(
    value _p0, value _p1, value _p2, value _p3, value _p4, value _p5) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam1(_p5);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  char *_in_3 = NULL;
  char *_in_4 = NULL;
  char *_in_5 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p3);
    _in_3 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_3) {
      memcpy(_in_3, String_val(_p3), _slen);
      _in_3[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p4);
    _in_4 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_4) {
      memcpy(_in_4, String_val(_p4), _slen);
      _in_4[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p5);
    _in_5 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_5) {
      memcpy(_in_5, String_val(_p5), _slen);
      _in_5[_slen] = '\0';
    }
  }
  _ret = http_request_init_oauth2_refresh_token_grant(
      _in_0, (const char *)_in_1, (const char *)_in_2, (const char *)_in_3,
      (const char *)_in_4, (const char *)_in_5);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  if (_in_3)
    CDD_OCAML_FREE_HEAP(_in_3);
  if (_in_4)
    CDD_OCAML_FREE_HEAP(_in_4);
  if (_in_5)
    CDD_OCAML_FREE_HEAP(_in_5);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant_byte(
    value *argv, int argn);
/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `http_request_init_oauth2_refresh_token_grant`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant_byte(
    value *argv, int argn) {
  (void)argn;
  return cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant(
      argv[0], argv[1], argv[2], argv[3], argv[4], argv[5]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant(
    value _p0, value _p1, value _p2, value _p3, value _p4, value _p5,
    value _p6);
/**
 * @brief Native OCaml 5.5 C stub for
 * `http_request_init_oauth2_authorization_code_grant`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @param _p6 Input OCaml value 6.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant(
    value _p0, value _p1, value _p2, value _p3, value _p4, value _p5,
    value _p6) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam2(_p5, _p6);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  char *_in_3 = NULL;
  char *_in_4 = NULL;
  char *_in_5 = NULL;
  char *_in_6 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p3);
    _in_3 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_3) {
      memcpy(_in_3, String_val(_p3), _slen);
      _in_3[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p4);
    _in_4 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_4) {
      memcpy(_in_4, String_val(_p4), _slen);
      _in_4[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p5);
    _in_5 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_5) {
      memcpy(_in_5, String_val(_p5), _slen);
      _in_5[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p6);
    _in_6 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_6) {
      memcpy(_in_6, String_val(_p6), _slen);
      _in_6[_slen] = '\0';
    }
  }
  _ret = http_request_init_oauth2_authorization_code_grant(
      _in_0, (const char *)_in_1, (const char *)_in_2, (const char *)_in_3,
      (const char *)_in_4, (const char *)_in_5, (const char *)_in_6);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  if (_in_3)
    CDD_OCAML_FREE_HEAP(_in_3);
  if (_in_4)
    CDD_OCAML_FREE_HEAP(_in_4);
  if (_in_5)
    CDD_OCAML_FREE_HEAP(_in_5);
  if (_in_6)
    CDD_OCAML_FREE_HEAP(_in_6);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant_byte(
    value *argv, int argn);
/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `http_request_init_oauth2_authorization_code_grant`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (7).
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant_byte(
    value *argv, int argn) {
  (void)argn;
  return cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant(
      argv[0], argv[1], argv[2], argv[3], argv[4], argv[5], argv[6]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_init_oauth2_client_credentials_grant(
    value _p0, value _p1, value _p2, value _p3, value _p4);
/**
 * @brief Native OCaml 5.5 C stub for
 * `http_request_init_oauth2_client_credentials_grant`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_init_oauth2_client_credentials_grant(
    value _p0, value _p1, value _p2, value _p3, value _p4) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  char *_in_3 = NULL;
  char *_in_4 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p3);
    _in_3 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_3) {
      memcpy(_in_3, String_val(_p3), _slen);
      _in_3[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p4);
    _in_4 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_4) {
      memcpy(_in_4, String_val(_p4), _slen);
      _in_4[_slen] = '\0';
    }
  }
  _ret = http_request_init_oauth2_client_credentials_grant(
      _in_0, (const char *)_in_1, (const char *)_in_2, (const char *)_in_3,
      (const char *)_in_4);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  if (_in_3)
    CDD_OCAML_FREE_HEAP(_in_3);
  if (_in_4)
    CDD_OCAML_FREE_HEAP(_in_4);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_init_oauth2_jwt_bearer_grant(value _p0,
                                                              value _p1,
                                                              value _p2,
                                                              value _p3);
/**
 * @brief Native OCaml 5.5 C stub for
 * `http_request_init_oauth2_jwt_bearer_grant`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_init_oauth2_jwt_bearer_grant(value _p0,
                                                              value _p1,
                                                              value _p2,
                                                              value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  char *_in_3 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p3);
    _in_3 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_3) {
      memcpy(_in_3, String_val(_p3), _slen);
      _in_3[_slen] = '\0';
    }
  }
  _ret = http_request_init_oauth2_jwt_bearer_grant(
      _in_0, (const char *)_in_1, (const char *)_in_2, (const char *)_in_3);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  if (_in_3)
    CDD_OCAML_FREE_HEAP(_in_3);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_init_oauth2_device_authorization_request(
    value _p0, value _p1, value _p2, value _p3);
/**
 * @brief Native OCaml 5.5 C stub for
 * `http_request_init_oauth2_device_authorization_request`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_init_oauth2_device_authorization_request(
    value _p0, value _p1, value _p2, value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  char *_in_3 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p3);
    _in_3 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_3) {
      memcpy(_in_3, String_val(_p3), _slen);
      _in_3[_slen] = '\0';
    }
  }
  _ret = http_request_init_oauth2_device_authorization_request(
      _in_0, (const char *)_in_1, (const char *)_in_2, (const char *)_in_3);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  if (_in_3)
    CDD_OCAML_FREE_HEAP(_in_3);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_init_oauth2_device_access_token_request(
    value _p0, value _p1, value _p2, value _p3);
/**
 * @brief Native OCaml 5.5 C stub for
 * `http_request_init_oauth2_device_access_token_request`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_init_oauth2_device_access_token_request(
    value _p0, value _p1, value _p2, value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  char *_in_3 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p3);
    _in_3 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_3) {
      memcpy(_in_3, String_val(_p3), _slen);
      _in_3[_slen] = '\0';
    }
  }
  _ret = http_request_init_oauth2_device_access_token_request(
      _in_0, (const char *)_in_1, (const char *)_in_2, (const char *)_in_3);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  if (_in_3)
    CDD_OCAML_FREE_HEAP(_in_3);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_init_oauth2_token_revocation(
    value _p0, value _p1, value _p2, value _p3, value _p4, value _p5);
/**
 * @brief Native OCaml 5.5 C stub for
 * `http_request_init_oauth2_token_revocation`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_init_oauth2_token_revocation(
    value _p0, value _p1, value _p2, value _p3, value _p4, value _p5) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam1(_p5);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  char *_in_3 = NULL;
  char *_in_4 = NULL;
  char *_in_5 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p3);
    _in_3 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_3) {
      memcpy(_in_3, String_val(_p3), _slen);
      _in_3[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p4);
    _in_4 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_4) {
      memcpy(_in_4, String_val(_p4), _slen);
      _in_4[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p5);
    _in_5 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_5) {
      memcpy(_in_5, String_val(_p5), _slen);
      _in_5[_slen] = '\0';
    }
  }
  _ret = http_request_init_oauth2_token_revocation(
      _in_0, (const char *)_in_1, (const char *)_in_2, (const char *)_in_3,
      (const char *)_in_4, (const char *)_in_5);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  if (_in_3)
    CDD_OCAML_FREE_HEAP(_in_3);
  if (_in_4)
    CDD_OCAML_FREE_HEAP(_in_4);
  if (_in_5)
    CDD_OCAML_FREE_HEAP(_in_5);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_init_oauth2_token_revocation_byte(value *argv,
                                                                   int argn);
/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `http_request_init_oauth2_token_revocation`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_init_oauth2_token_revocation_byte(value *argv,
                                                                   int argn) {
  (void)argn;
  return cdd_ocaml_nat_http_request_init_oauth2_token_revocation(
      argv[0], argv[1], argv[2], argv[3], argv[4], argv[5]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_init_oauth2_token_introspection(
    value _p0, value _p1, value _p2, value _p3, value _p4, value _p5);
/**
 * @brief Native OCaml 5.5 C stub for
 * `http_request_init_oauth2_token_introspection`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_init_oauth2_token_introspection(
    value _p0, value _p1, value _p2, value _p3, value _p4, value _p5) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam1(_p5);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  char *_in_3 = NULL;
  char *_in_4 = NULL;
  char *_in_5 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p3);
    _in_3 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_3) {
      memcpy(_in_3, String_val(_p3), _slen);
      _in_3[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p4);
    _in_4 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_4) {
      memcpy(_in_4, String_val(_p4), _slen);
      _in_4[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p5);
    _in_5 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_5) {
      memcpy(_in_5, String_val(_p5), _slen);
      _in_5[_slen] = '\0';
    }
  }
  _ret = http_request_init_oauth2_token_introspection(
      _in_0, (const char *)_in_1, (const char *)_in_2, (const char *)_in_3,
      (const char *)_in_4, (const char *)_in_5);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  if (_in_3)
    CDD_OCAML_FREE_HEAP(_in_3);
  if (_in_4)
    CDD_OCAML_FREE_HEAP(_in_4);
  if (_in_5)
    CDD_OCAML_FREE_HEAP(_in_5);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_init_oauth2_token_introspection_byte(
    value *argv, int argn);
/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `http_request_init_oauth2_token_introspection`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_init_oauth2_token_introspection_byte(
    value *argv, int argn) {
  (void)argn;
  return cdd_ocaml_nat_http_request_init_oauth2_token_introspection(
      argv[0], argv[1], argv[2], argv[3], argv[4], argv[5]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_oauth2_build_authorization_url(value _p0, value _p1,
                                                        value _p2, value _p3,
                                                        value _p4, value _p5,
                                                        value _p6, value _p7,
                                                        value _p8);
/**
 * @brief Native OCaml 5.5 C stub for `http_oauth2_build_authorization_url`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @param _p6 Input OCaml value 6.
 * @param _p7 Input OCaml value 7.
 * @param _p8 Input OCaml value 8.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_oauth2_build_authorization_url(value _p0, value _p1,
                                                        value _p2, value _p3,
                                                        value _p4, value _p5,
                                                        value _p6, value _p7,
                                                        value _p8) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam4(_p5, _p6, _p7, _p8);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  char *_in_0 = NULL;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  char *_in_3 = NULL;
  char *_in_4 = NULL;
  char *_in_5 = NULL;
  char *_in_6 = NULL;
  char *_in_7 = NULL;
  void *_in_8;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p3);
    _in_3 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_3) {
      memcpy(_in_3, String_val(_p3), _slen);
      _in_3[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p4);
    _in_4 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_4) {
      memcpy(_in_4, String_val(_p4), _slen);
      _in_4[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p5);
    _in_5 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_5) {
      memcpy(_in_5, String_val(_p5), _slen);
      _in_5[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p6);
    _in_6 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_6) {
      memcpy(_in_6, String_val(_p6), _slen);
      _in_6[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p7);
    _in_7 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_7) {
      memcpy(_in_7, String_val(_p7), _slen);
      _in_7[_slen] = '\0';
    }
  }
  _in_8 = (void *)Nativeint_val(_p8);
  _ret = http_oauth2_build_authorization_url(
      (const char *)_in_0, (const char *)_in_1, (const char *)_in_2,
      (const char *)_in_3, (const char *)_in_4, (const char *)_in_5,
      (const char *)_in_6, (const char *)_in_7, _in_8);
  if (_in_0)
    CDD_OCAML_FREE_HEAP(_in_0);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  if (_in_3)
    CDD_OCAML_FREE_HEAP(_in_3);
  if (_in_4)
    CDD_OCAML_FREE_HEAP(_in_4);
  if (_in_5)
    CDD_OCAML_FREE_HEAP(_in_5);
  if (_in_6)
    CDD_OCAML_FREE_HEAP(_in_6);
  if (_in_7)
    CDD_OCAML_FREE_HEAP(_in_7);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_oauth2_build_authorization_url_byte(value *argv,
                                                             int argn);
/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `http_oauth2_build_authorization_url`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (9).
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_oauth2_build_authorization_url_byte(value *argv,
                                                             int argn) {
  (void)argn;
  return cdd_ocaml_nat_http_oauth2_build_authorization_url(
      argv[0], argv[1], argv[2], argv[3], argv[4], argv[5], argv[6], argv[7],
      argv[8]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_oauth2_localhost_intercept(value _p0, value _p1,
                                                    value _p2, value _p3,
                                                    value _p4, value _p5);
/**
 * @brief Native OCaml 5.5 C stub for `http_oauth2_localhost_intercept`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_oauth2_localhost_intercept(value _p0, value _p1,
                                                    value _p2, value _p3,
                                                    value _p4, value _p5) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam1(_p5);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  int _in_0;
  char *_in_1 = NULL;
  void *_in_2;
  void *_in_3;
  void *_in_4;
  void *_in_5;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (int)Long_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (void *)Nativeint_val(_p2);
  _in_3 = (void *)Nativeint_val(_p3);
  _in_4 = (void *)Nativeint_val(_p4);
  _in_5 = (void *)Nativeint_val(_p5);
  caml_release_runtime_system();
  _ret = http_oauth2_localhost_intercept(_in_0, (const char *)_in_1, _in_2,
                                         _in_3, _in_4, _in_5);
  caml_acquire_runtime_system();
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_oauth2_localhost_intercept_byte(value *argv, int argn);
/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `http_oauth2_localhost_intercept`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_oauth2_localhost_intercept_byte(value *argv,
                                                         int argn) {
  (void)argn;
  return cdd_ocaml_nat_http_oauth2_localhost_intercept(
      argv[0], argv[1], argv[2], argv[3], argv[4], argv[5]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_response_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_response_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_response_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpResponse *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpResponse *)Nativeint_val(_p0);
  _ret = http_response_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_response_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_response_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_response_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpResponse *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpResponse *)Nativeint_val(_p0);
  _ret = http_response_free(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_response_save_to_file(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `http_response_save_to_file`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_response_save_to_file(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  const struct HttpResponse *_in_0;
  char *_in_1 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct HttpResponse *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  caml_release_runtime_system();
  _ret = http_response_save_to_file(_in_0, (const char *)_in_1);
  caml_acquire_runtime_system();
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_parts_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_parts_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_parts_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpParts *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpParts *)Nativeint_val(_p0);
  _ret = http_parts_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_parts_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_parts_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_parts_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpParts *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpParts *)Nativeint_val(_p0);
  _ret = http_parts_free(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_add_part(value _p0, value _p1, value _p2,
                                          value _p3, value _p4, value _p5);
/**
 * @brief Native OCaml 5.5 C stub for `http_request_add_part`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_add_part(value _p0, value _p1, value _p2,
                                          value _p3, value _p4, value _p5) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam1(_p5);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  char *_in_3 = NULL;
  void *_in_4;
  size_t _in_5;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p3);
    _in_3 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_3) {
      memcpy(_in_3, String_val(_p3), _slen);
      _in_3[_slen] = '\0';
    }
  }
  _in_4 = (void *)Nativeint_val(_p4);
  _in_5 = (size_t)Long_val(_p5);
  _ret = http_request_add_part(_in_0, (const char *)_in_1, (const char *)_in_2,
                               (const char *)_in_3, _in_4, _in_5);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  if (_in_3)
    CDD_OCAML_FREE_HEAP(_in_3);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_add_part_byte(value *argv, int argn);
/**
 * @brief Bytecode trampoline (>5 arguments) for `http_request_add_part`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_add_part_byte(value *argv, int argn) {
  (void)argn;
  return cdd_ocaml_nat_http_request_add_part(argv[0], argv[1], argv[2], argv[3],
                                             argv[4], argv[5]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_add_part_header_last(value _p0, value _p1,
                                                      value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `http_request_add_part_header_last`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_add_part_header_last(value _p0, value _p1,
                                                      value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  _ret = http_request_add_part_header_last(_in_0, (const char *)_in_1,
                                           (const char *)_in_2);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_request_flatten_parts(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_request_flatten_parts`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_request_flatten_parts(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  _ret = http_request_flatten_parts(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_cmp_http_modality_adapter(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `cmp_http_modality_adapter`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_cmp_http_modality_adapter(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  int32_t _in_0;
  void *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (int32_t)Int32_val(_p0);
  _in_1 = (void *)Nativeint_val(_p1);
  _ret = cmp_http_modality_adapter(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_cmp_http_inject_config(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `cmp_http_inject_config`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_cmp_http_inject_config(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct CmpAppConfig _in_0;
  struct HttpConfig *_in_1;
  (void)_tup;
  (void)_vtmp;
  cdd_ml_to_c_cmp_app_config(_p0, &_in_0);
  _in_1 = (struct HttpConfig *)Nativeint_val(_p1);
  _ret = cmp_http_inject_config(&_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_cmp_http_progress_adapter(value _p0, value _p1, value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `cmp_http_progress_adapter`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_cmp_http_progress_adapter(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  size_t _in_0;
  size_t _in_1;
  void *_in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (size_t)Long_val(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _in_2 = (void *)Nativeint_val(_p2);
  _ret = cmp_http_progress_adapter(_in_0, _in_1, _in_2);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_cmp_http_bind_request(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `cmp_http_bind_request`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_cmp_http_bind_request(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  struct CmpProgressBinding *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  _in_1 = (struct CmpProgressBinding *)Nativeint_val(_p1);
  _ret = cmp_http_bind_request(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_loop_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_loop_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_loop_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _ret = http_loop_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_loop_init_with_backend(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `http_loop_init_with_backend`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_loop_init_with_backend(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  enum HttpLoopBackend _in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _in_1 = (enum HttpLoopBackend)Long_val(_p1);
  _ret = http_loop_init_with_backend(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_loop_get_backend(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `http_loop_get_backend`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_loop_get_backend(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  const struct ModalityEventLoop *_in_0;
  void *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ModalityEventLoop *)cdd_unbox_modality_event_loop(_p0);
  _in_1 = (void *)Nativeint_val(_p1);
  _ret = http_loop_get_backend(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_loop_init_external(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `http_loop_init_external`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_loop_init_external(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  const struct HttpLoopHooks *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _in_1 = (const struct HttpLoopHooks *)Nativeint_val(_p1);
  _ret = http_loop_init_external(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_loop_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_loop_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_loop_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct ModalityEventLoop *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ModalityEventLoop *)cdd_unbox_modality_event_loop(_p0);
  _ret = http_loop_free(_in_0);
  {
    struct cdd_wrap_modality_event_loop *_dw =
        (struct cdd_wrap_modality_event_loop *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_loop_run(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_loop_run`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_loop_run(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct ModalityEventLoop *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ModalityEventLoop *)cdd_unbox_modality_event_loop(_p0);
  caml_release_runtime_system();
  _ret = http_loop_run(_in_0);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_loop_tick(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_loop_tick`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_loop_tick(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct ModalityEventLoop *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ModalityEventLoop *)cdd_unbox_modality_event_loop(_p0);
  caml_release_runtime_system();
  _ret = http_loop_tick(_in_0);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_loop_stop(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_loop_stop`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_loop_stop(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct ModalityEventLoop *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ModalityEventLoop *)cdd_unbox_modality_event_loop(_p0);
  _ret = http_loop_stop(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_loop_add_fd(value _p0, value _p1, value _p2, value _p3,
                                     value _p4);
/**
 * @brief Native OCaml 5.5 C stub for `http_loop_add_fd`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_loop_add_fd(value _p0, value _p1, value _p2, value _p3,
                                     value _p4) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct ModalityEventLoop *_in_0;
  int32_t _in_1;
  int32_t _in_2;
  http_loop_cb _in_3;
  void *_in_4;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ModalityEventLoop *)cdd_unbox_modality_event_loop(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  _in_2 = (int32_t)Int32_val(_p2);
  {
    union {
      intnat _raw;
      http_loop_cb _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p3);
    _in_3 = _ufp._fn;
  }
  _in_4 = (void *)Nativeint_val(_p4);
  _ret = http_loop_add_fd(_in_0, _in_1, _in_2, _in_3, _in_4);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_loop_mod_fd(value _p0, value _p1, value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `http_loop_mod_fd`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_loop_mod_fd(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct ModalityEventLoop *_in_0;
  int32_t _in_1;
  int32_t _in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ModalityEventLoop *)cdd_unbox_modality_event_loop(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  _in_2 = (int32_t)Int32_val(_p2);
  _ret = http_loop_mod_fd(_in_0, _in_1, _in_2);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_loop_remove_fd(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `http_loop_remove_fd`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_loop_remove_fd(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct ModalityEventLoop *_in_0;
  int32_t _in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ModalityEventLoop *)cdd_unbox_modality_event_loop(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  _ret = http_loop_remove_fd(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_loop_add_timer(value _p0, value _p1, value _p2,
                                        value _p3, value _p4);
/**
 * @brief Native OCaml 5.5 C stub for `http_loop_add_timer`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_loop_add_timer(value _p0, value _p1, value _p2,
                                        value _p3, value _p4) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct ModalityEventLoop *_in_0;
  long _in_1;
  http_timer_cb _in_2;
  void *_in_3;
  void *_in_4;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ModalityEventLoop *)cdd_unbox_modality_event_loop(_p0);
  _in_1 = (long)Long_val(_p1);
  {
    union {
      intnat _raw;
      http_timer_cb _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p2);
    _in_2 = _ufp._fn;
  }
  _in_3 = (void *)Nativeint_val(_p3);
  _in_4 = (void *)Nativeint_val(_p4);
  _ret = http_loop_add_timer(_in_0, _in_1, _in_2, _in_3, _in_4);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_loop_cancel_timer(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `http_loop_cancel_timer`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_loop_cancel_timer(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct ModalityEventLoop *_in_0;
  int32_t _in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ModalityEventLoop *)cdd_unbox_modality_event_loop(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  _ret = http_loop_cancel_timer(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_loop_wakeup(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_loop_wakeup`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_loop_wakeup(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct ModalityEventLoop *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ModalityEventLoop *)cdd_unbox_modality_event_loop(_p0);
  _ret = http_loop_wakeup(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_get_time_ms(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_get_time_ms`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_get_time_ms(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _ret = c_abstract_http_get_time_ms(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_real_c_abstract_http_get_time_ms(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `real_c_abstract_http_get_time_ms`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_real_c_abstract_http_get_time_ms(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _ret = real_c_abstract_http_get_time_ms(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_event_loop_test_unstop(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_event_loop_test_unstop`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_event_loop_test_unstop(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct ModalityEventLoop *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ModalityEventLoop *)cdd_unbox_modality_event_loop(_p0);
  _ret = abstract_http_event_loop_test_unstop(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_mutex_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_mutex_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_mutex_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _ret = abstract_http_mutex_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_mutex_lock(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_mutex_lock`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_mutex_lock(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpMutex *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct AbstractHttpMutex *)cdd_unbox_abstract_http_mutex(_p0);
  _ret = abstract_http_mutex_lock(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_mutex_unlock(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_mutex_unlock`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_mutex_unlock(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpMutex *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct AbstractHttpMutex *)cdd_unbox_abstract_http_mutex(_p0);
  _ret = abstract_http_mutex_unlock(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_mutex_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_mutex_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_mutex_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpMutex *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct AbstractHttpMutex *)cdd_unbox_abstract_http_mutex(_p0);
  _ret = abstract_http_mutex_free(_in_0);
  {
    struct cdd_wrap_abstract_http_mutex *_dw =
        (struct cdd_wrap_abstract_http_mutex *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_cond_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_cond_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_cond_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _ret = abstract_http_cond_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_cond_wait(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_cond_wait`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_cond_wait(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpCond *_in_0;
  struct AbstractHttpMutex *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct AbstractHttpCond *)cdd_unbox_abstract_http_cond(_p0);
  _in_1 = (struct AbstractHttpMutex *)cdd_unbox_abstract_http_mutex(_p1);
  caml_release_runtime_system();
  _ret = abstract_http_cond_wait(_in_0, _in_1);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_cond_signal(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_cond_signal`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_cond_signal(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpCond *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct AbstractHttpCond *)cdd_unbox_abstract_http_cond(_p0);
  _ret = abstract_http_cond_signal(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_cond_broadcast(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_cond_broadcast`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_cond_broadcast(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpCond *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct AbstractHttpCond *)cdd_unbox_abstract_http_cond(_p0);
  _ret = abstract_http_cond_broadcast(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_cond_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_cond_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_cond_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpCond *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct AbstractHttpCond *)cdd_unbox_abstract_http_cond(_p0);
  _ret = abstract_http_cond_free(_in_0);
  {
    struct cdd_wrap_abstract_http_cond *_dw =
        (struct cdd_wrap_abstract_http_cond *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_thread_pool_init(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_thread_pool_init`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_thread_pool_init(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  size_t _in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _ret = abstract_http_thread_pool_init(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_thread_pool_init_external(value _p0,
                                                            value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_thread_pool_init_external`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_thread_pool_init_external(value _p0,
                                                            value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  const struct AbstractHttpThreadPoolHooks *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _in_1 = (const struct AbstractHttpThreadPoolHooks *)Nativeint_val(_p1);
  _ret = abstract_http_thread_pool_init_external(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_thread_pool_push(value _p0, value _p1,
                                                   value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_thread_pool_push`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_thread_pool_push(value _p0, value _p1,
                                                   value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpThreadPool *_in_0;
  abstract_http_thread_task_cb _in_1;
  void *_in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 =
      (struct AbstractHttpThreadPool *)cdd_unbox_abstract_http_thread_pool(_p0);
  {
    union {
      intnat _raw;
      abstract_http_thread_task_cb _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p1);
    _in_1 = _ufp._fn;
  }
  _in_2 = (void *)Nativeint_val(_p2);
  _ret = abstract_http_thread_pool_push(_in_0, _in_1, _in_2);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_thread_pool_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_thread_pool_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_thread_pool_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpThreadPool *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 =
      (struct AbstractHttpThreadPool *)cdd_unbox_abstract_http_thread_pool(_p0);
  _ret = abstract_http_thread_pool_free(_in_0);
  {
    struct cdd_wrap_abstract_http_thread_pool *_dw =
        (struct cdd_wrap_abstract_http_thread_pool *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_tls_set(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_tls_set`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_tls_set(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpTlsKey *_in_0;
  void *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct AbstractHttpTlsKey *)cdd_unbox_abstract_http_tls_key(_p0);
  _in_1 = (void *)Nativeint_val(_p1);
  _ret = abstract_http_tls_set(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_tls_get(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_tls_get`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_tls_get(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpTlsKey *_in_0;
  void *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct AbstractHttpTlsKey *)cdd_unbox_abstract_http_tls_key(_p0);
  _in_1 = (void *)Nativeint_val(_p1);
  _ret = abstract_http_tls_get(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_tls_key_delete(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_tls_key_delete`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_tls_key_delete(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpTlsKey *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct AbstractHttpTlsKey *)cdd_unbox_abstract_http_tls_key(_p0);
  _ret = abstract_http_tls_key_delete(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_coroutine_set_hooks(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_coroutine_set_hooks`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_coroutine_set_hooks(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  const struct AbstractHttpCoroutineHooks *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct AbstractHttpCoroutineHooks *)Nativeint_val(_p0);
  _ret = abstract_http_coroutine_set_hooks(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_coroutine_init(value _p0, value _p1,
                                                 value _p2, value _p3);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_coroutine_init`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_coroutine_init(value _p0, value _p1,
                                                 value _p2, value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  size_t _in_1;
  abstract_http_coroutine_cb _in_2;
  void *_in_3;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _in_1 = (size_t)Long_val(_p1);
  {
    union {
      intnat _raw;
      abstract_http_coroutine_cb _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p2);
    _in_2 = _ufp._fn;
  }
  _in_3 = (void *)Nativeint_val(_p3);
  _ret = abstract_http_coroutine_init(_in_0, _in_1, _in_2, _in_3);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_coroutine_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_coroutine_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_coroutine_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpCoroutine *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 =
      (struct AbstractHttpCoroutine *)cdd_unbox_abstract_http_coroutine(_p0);
  _ret = abstract_http_coroutine_free(_in_0);
  {
    struct cdd_wrap_abstract_http_coroutine *_dw =
        (struct cdd_wrap_abstract_http_coroutine *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_coroutine_resume(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_coroutine_resume`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_coroutine_resume(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpCoroutine *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 =
      (struct AbstractHttpCoroutine *)cdd_unbox_abstract_http_coroutine(_p0);
  _ret = abstract_http_coroutine_resume(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_coroutine_yield(value _unit);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_coroutine_yield`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_coroutine_yield(value _unit) {
  CAMLparam1(_unit);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  (void)_tup;
  (void)_vtmp;
  (void)_unit;
  _ret = abstract_http_coroutine_yield();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_coroutine_is_done(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_coroutine_is_done`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_coroutine_is_done(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  const struct AbstractHttpCoroutine *_in_0;
  void *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 =
      (const struct AbstractHttpCoroutine *)cdd_unbox_abstract_http_coroutine(
          _p0);
  _in_1 = (void *)Nativeint_val(_p1);
  _ret = abstract_http_coroutine_is_done(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_actor_set_hooks(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_actor_set_hooks`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_actor_set_hooks(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  const struct AbstractHttpActorHooks *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct AbstractHttpActorHooks *)Nativeint_val(_p0);
  _ret = abstract_http_actor_set_hooks(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_message_bus_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_message_bus_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_message_bus_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _ret = abstract_http_message_bus_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_message_bus_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_message_bus_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_message_bus_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpMessageBus *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 =
      (struct AbstractHttpMessageBus *)cdd_unbox_abstract_http_message_bus(_p0);
  _ret = abstract_http_message_bus_free(_in_0);
  {
    struct cdd_wrap_abstract_http_message_bus *_dw =
        (struct cdd_wrap_abstract_http_message_bus *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_message_bus_process(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_message_bus_process`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_message_bus_process(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpMessageBus *_in_0;
  void *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 =
      (struct AbstractHttpMessageBus *)cdd_unbox_abstract_http_message_bus(_p0);
  _in_1 = (void *)Nativeint_val(_p1);
  _ret = abstract_http_message_bus_process(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_actor_spawn(value _p0, value _p1, value _p2,
                                              value _p3, value _p4);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_actor_spawn`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_actor_spawn(value _p0, value _p1, value _p2,
                                              value _p3, value _p4) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpMessageBus *_in_0;
  char *_in_1 = NULL;
  abstract_http_actor_handler_cb _in_2;
  void *_in_3;
  void *_in_4;
  (void)_tup;
  (void)_vtmp;
  _in_0 =
      (struct AbstractHttpMessageBus *)cdd_unbox_abstract_http_message_bus(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    union {
      intnat _raw;
      abstract_http_actor_handler_cb _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p2);
    _in_2 = _ufp._fn;
  }
  _in_3 = (void *)Nativeint_val(_p3);
  _in_4 = (void *)Nativeint_val(_p4);
  _ret = abstract_http_actor_spawn(_in_0, (const char *)_in_1, _in_2, _in_3,
                                   _in_4);
  if (_in_1)
    CDD_OCAML_FREE_HEAP(_in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_actor_send(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_actor_send`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_actor_send(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpMessageBus *_in_0;
  const struct AbstractHttpMessage *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 =
      (struct AbstractHttpMessageBus *)cdd_unbox_abstract_http_message_bus(_p0);
  _in_1 = (const struct AbstractHttpMessage *)Nativeint_val(_p1);
  caml_release_runtime_system();
  _ret = abstract_http_actor_send(_in_0, _in_1);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_actor_get_state(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_actor_get_state`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_actor_get_state(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpActor *_in_0;
  void *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct AbstractHttpActor *)cdd_unbox_abstract_http_actor(_p0);
  _in_1 = (void *)Nativeint_val(_p1);
  _ret = abstract_http_actor_get_state(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_actor_get_name(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_actor_get_name`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_actor_get_name(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  const struct AbstractHttpActor *_in_0;
  void *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct AbstractHttpActor *)cdd_unbox_abstract_http_actor(_p0);
  _in_1 = (void *)Nativeint_val(_p1);
  _ret = abstract_http_actor_get_name(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_process_set_hooks(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_process_set_hooks`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_process_set_hooks(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  const struct AbstractHttpProcessHooks *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct AbstractHttpProcessHooks *)Nativeint_val(_p0);
  _ret = abstract_http_process_set_hooks(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_ipc_pipe_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_pipe_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_ipc_pipe_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpIpcPipe *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct AbstractHttpIpcPipe *)Nativeint_val(_p0);
  _ret = abstract_http_ipc_pipe_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_ipc_pipe_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_pipe_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_ipc_pipe_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpIpcPipe *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct AbstractHttpIpcPipe *)Nativeint_val(_p0);
  _ret = abstract_http_ipc_pipe_free(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_process_spawn(value _p0, value _p1,
                                                value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_process_spawn`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_process_spawn(value _p0, value _p1,
                                                value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  struct AbstractHttpIpcPipe *_in_1;
  struct AbstractHttpIpcPipe *_in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _in_1 = (struct AbstractHttpIpcPipe *)Nativeint_val(_p1);
  _in_2 = (struct AbstractHttpIpcPipe *)Nativeint_val(_p2);
  caml_release_runtime_system();
  _ret = abstract_http_process_spawn(_in_0, _in_1, _in_2);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_process_wait_and_free(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_process_wait_and_free`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_process_wait_and_free(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct AbstractHttpProcess *_in_0;
  void *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct AbstractHttpProcess *)cdd_unbox_abstract_http_process(_p0);
  _in_1 = (void *)Nativeint_val(_p1);
  caml_release_runtime_system();
  _ret = abstract_http_process_wait_and_free(_in_0, _in_1);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_ipc_serialize_request(value _p0, value _p1,
                                                        value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_serialize_request`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_ipc_serialize_request(value _p0, value _p1,
                                                        value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  const struct HttpRequest *_in_0;
  void *_in_1;
  void *_in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct HttpRequest *)Nativeint_val(_p0);
  _in_1 = (void *)Nativeint_val(_p1);
  _in_2 = (void *)Nativeint_val(_p2);
  _ret = abstract_http_ipc_serialize_request(_in_0, _in_1, _in_2);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_ipc_deserialize_request(value _p0, value _p1,
                                                          value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_deserialize_request`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_ipc_deserialize_request(value _p0, value _p1,
                                                          value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  char *_in_0 = NULL;
  size_t _in_1;
  struct HttpRequest *_in_2;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  _in_1 = (size_t)Long_val(_p1);
  _in_2 = (struct HttpRequest *)Nativeint_val(_p2);
  _ret =
      abstract_http_ipc_deserialize_request((const char *)_in_0, _in_1, _in_2);
  if (_in_0)
    CDD_OCAML_FREE_HEAP(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_ipc_serialize_response(value _p0, value _p1,
                                                         value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_serialize_response`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_ipc_serialize_response(value _p0, value _p1,
                                                         value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  const struct HttpResponse *_in_0;
  void *_in_1;
  void *_in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct HttpResponse *)Nativeint_val(_p0);
  _in_1 = (void *)Nativeint_val(_p1);
  _in_2 = (void *)Nativeint_val(_p2);
  _ret = abstract_http_ipc_serialize_response(_in_0, _in_1, _in_2);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_ipc_deserialize_response(value _p0, value _p1,
                                                           value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_deserialize_response`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_ipc_deserialize_response(value _p0, value _p1,
                                                           value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  char *_in_0 = NULL;
  size_t _in_1;
  struct HttpResponse *_in_2;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  _in_1 = (size_t)Long_val(_p1);
  _in_2 = (struct HttpResponse *)Nativeint_val(_p2);
  _ret =
      abstract_http_ipc_deserialize_response((const char *)_in_0, _in_1, _in_2);
  if (_in_0)
    CDD_OCAML_FREE_HEAP(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_ipc_write(value _p0, value _p1, value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_write`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_ipc_write(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  void *_in_1;
  size_t _in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _in_1 = (void *)Nativeint_val(_p1);
  _in_2 = (size_t)Long_val(_p2);
  caml_release_runtime_system();
  _ret = abstract_http_ipc_write(_in_0, _in_1, _in_2);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_abstract_http_ipc_read(value _p0, value _p1, value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_read`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_abstract_http_ipc_read(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  void *_in_1;
  size_t _in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _in_1 = (void *)Nativeint_val(_p1);
  _in_2 = (size_t)Long_val(_p2);
  caml_release_runtime_system();
  _ret = abstract_http_ipc_read(_in_0, _in_1, _in_2);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_transport_global_init(value _unit);
/**
 * @brief Native OCaml 5.5 C stub for `transport_global_init`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_transport_global_init(value _unit) {
  CAMLparam1(_unit);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  (void)_tup;
  (void)_vtmp;
  (void)_unit;
  _ret = transport_global_init();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_transport_global_cleanup(value _unit);
/**
 * @brief Native OCaml 5.5 C stub for `transport_global_cleanup`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_transport_global_cleanup(value _unit) {
  CAMLparam1(_unit);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  (void)_tup;
  (void)_vtmp;
  (void)_unit;
  _ret = transport_global_cleanup();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_transport_factory_init_client(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `transport_factory_init_client`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_transport_factory_init_client(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpClient *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpClient *)Nativeint_val(_p0);
  _ret = transport_factory_init_client(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_transport_factory_cleanup_client(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `transport_factory_cleanup_client`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_transport_factory_cleanup_client(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpClient *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpClient *)Nativeint_val(_p0);
  _ret = transport_factory_cleanup_client(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_raw_global_init(value _unit);
/**
 * @brief Native OCaml 5.5 C stub for `http_raw_global_init`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_raw_global_init(value _unit) {
  CAMLparam1(_unit);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  (void)_tup;
  (void)_vtmp;
  (void)_unit;
  _ret = http_raw_global_init();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_raw_global_cleanup(value _unit);
/**
 * @brief Native OCaml 5.5 C stub for `http_raw_global_cleanup`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_raw_global_cleanup(value _unit) {
  CAMLparam1(_unit);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  (void)_tup;
  (void)_vtmp;
  (void)_unit;
  _ret = http_raw_global_cleanup();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_raw_context_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_raw_context_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_raw_context_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _ret = http_raw_context_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_raw_context_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_raw_context_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_raw_context_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpTransportContext *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpTransportContext *)cdd_unbox_http_transport_context(_p0);
  _ret = http_raw_context_free(_in_0);
  {
    struct cdd_wrap_http_transport_context *_dw =
        (struct cdd_wrap_http_transport_context *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_raw_config_apply(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `http_raw_config_apply`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_raw_config_apply(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpTransportContext *_in_0;
  const struct HttpConfig *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpTransportContext *)cdd_unbox_http_transport_context(_p0);
  _in_1 = (const struct HttpConfig *)Nativeint_val(_p1);
  _ret = http_raw_config_apply(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_raw_set_tls_hooks(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `http_raw_set_tls_hooks`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_raw_set_tls_hooks(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpTransportContext *_in_0;
  const struct HttpRawTlsHooks *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpTransportContext *)cdd_unbox_http_transport_context(_p0);
  _in_1 = (const struct HttpRawTlsHooks *)Nativeint_val(_p1);
  _ret = http_raw_set_tls_hooks(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_raw_send(value _p0, value _p1, value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `http_raw_send`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_raw_send(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpTransportContext *_in_0;
  const struct HttpRequest *_in_1;
  void *_in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpTransportContext *)cdd_unbox_http_transport_context(_p0);
  _in_1 = (const struct HttpRequest *)Nativeint_val(_p1);
  _in_2 = (void *)Nativeint_val(_p2);
  caml_release_runtime_system();
  _ret = http_raw_send(_in_0, _in_1, _in_2);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_raw_send_multi(value _p0, value _p1, value _p2,
                                        value _p3);
/**
 * @brief Native OCaml 5.5 C stub for `http_raw_send_multi`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_raw_send_multi(value _p0, value _p1, value _p2,
                                        value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpTransportContext *_in_0;
  struct ModalityEventLoop *_in_1;
  const struct HttpMultiRequest *_in_2;
  void *_in_3;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpTransportContext *)cdd_unbox_http_transport_context(_p0);
  _in_1 = (struct ModalityEventLoop *)cdd_unbox_modality_event_loop(_p1);
  _in_2 = (const struct HttpMultiRequest *)Nativeint_val(_p2);
  _in_3 = (void *)Nativeint_val(_p3);
  caml_release_runtime_system();
  _ret = http_raw_send_multi(_in_0, _in_1, _in_2, _in_3);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_ws_init(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_ws_init`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_ws_init(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  const struct c_abstract_http_ws_config *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  _in_1 = (const struct c_abstract_http_ws_config *)Nativeint_val(_p1);
  _ret = c_abstract_http_ws_init(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_ws_sync_read_loop(value _p0, value _p1,
                                                      value _p2, value _p3,
                                                      value _p4, value _p5,
                                                      value _p6);
/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_ws_sync_read_loop`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @param _p6 Input OCaml value 6.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_ws_sync_read_loop(value _p0, value _p1,
                                                      value _p2, value _p3,
                                                      value _p4, value _p5,
                                                      value _p6) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam2(_p5, _p6);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpClient *_in_0;
  struct HttpRequest *_in_1;
  c_abstract_http_ws_on_message _in_2;
  c_abstract_http_ws_on_error _in_3;
  c_abstract_http_ws_on_close _in_4;
  void *_in_5;
  void *_in_6;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpClient *)Nativeint_val(_p0);
  _in_1 = (struct HttpRequest *)Nativeint_val(_p1);
  {
    union {
      intnat _raw;
      c_abstract_http_ws_on_message _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p2);
    _in_2 = _ufp._fn;
  }
  {
    union {
      intnat _raw;
      c_abstract_http_ws_on_error _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p3);
    _in_3 = _ufp._fn;
  }
  {
    union {
      intnat _raw;
      c_abstract_http_ws_on_close _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p4);
    _in_4 = _ufp._fn;
  }
  _in_5 = (void *)Nativeint_val(_p5);
  _in_6 = (void *)Nativeint_val(_p6);
  caml_release_runtime_system();
  _ret = c_abstract_http_ws_sync_read_loop(_in_0, _in_1, _in_2, _in_3, _in_4,
                                           _in_5, _in_6);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_ws_sync_read_loop_byte(value *argv,
                                                           int argn);
/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `c_abstract_http_ws_sync_read_loop`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (7).
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_ws_sync_read_loop_byte(value *argv,
                                                           int argn) {
  (void)argn;
  return cdd_ocaml_nat_c_abstract_http_ws_sync_read_loop(
      argv[0], argv[1], argv[2], argv[3], argv[4], argv[5], argv[6]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_ws_async_connect(value _p0, value _p1,
                                                     value _p2, value _p3,
                                                     value _p4, value _p5);
/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_ws_async_connect`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_ws_async_connect(value _p0, value _p1,
                                                     value _p2, value _p3,
                                                     value _p4, value _p5) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam1(_p5);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpClient *_in_0;
  struct HttpRequest *_in_1;
  c_abstract_http_ws_on_message _in_2;
  c_abstract_http_ws_on_error _in_3;
  c_abstract_http_ws_on_close _in_4;
  void *_in_5;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpClient *)Nativeint_val(_p0);
  _in_1 = (struct HttpRequest *)Nativeint_val(_p1);
  {
    union {
      intnat _raw;
      c_abstract_http_ws_on_message _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p2);
    _in_2 = _ufp._fn;
  }
  {
    union {
      intnat _raw;
      c_abstract_http_ws_on_error _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p3);
    _in_3 = _ufp._fn;
  }
  {
    union {
      intnat _raw;
      c_abstract_http_ws_on_close _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p4);
    _in_4 = _ufp._fn;
  }
  _in_5 = (void *)Nativeint_val(_p5);
  caml_release_runtime_system();
  _ret = c_abstract_http_ws_async_connect(_in_0, _in_1, _in_2, _in_3, _in_4,
                                          _in_5);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_ws_async_connect_byte(value *argv,
                                                          int argn);
/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `c_abstract_http_ws_async_connect`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_ws_async_connect_byte(value *argv,
                                                          int argn) {
  (void)argn;
  return cdd_ocaml_nat_c_abstract_http_ws_async_connect(
      argv[0], argv[1], argv[2], argv[3], argv[4], argv[5]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_ws_async_register(value _p0, value _p1,
                                                      value _p2, value _p3,
                                                      value _p4, value _p5);
/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_ws_async_register`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_ws_async_register(value _p0, value _p1,
                                                      value _p2, value _p3,
                                                      value _p4, value _p5) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam1(_p5);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpClient *_in_0;
  struct HttpRequest *_in_1;
  c_abstract_http_ws_on_message _in_2;
  c_abstract_http_ws_on_error _in_3;
  c_abstract_http_ws_on_close _in_4;
  void *_in_5;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpClient *)Nativeint_val(_p0);
  _in_1 = (struct HttpRequest *)Nativeint_val(_p1);
  {
    union {
      intnat _raw;
      c_abstract_http_ws_on_message _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p2);
    _in_2 = _ufp._fn;
  }
  {
    union {
      intnat _raw;
      c_abstract_http_ws_on_error _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p3);
    _in_3 = _ufp._fn;
  }
  {
    union {
      intnat _raw;
      c_abstract_http_ws_on_close _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p4);
    _in_4 = _ufp._fn;
  }
  _in_5 = (void *)Nativeint_val(_p5);
  _ret = c_abstract_http_ws_async_register(_in_0, _in_1, _in_2, _in_3, _in_4,
                                           _in_5);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_ws_async_register_byte(value *argv,
                                                           int argn);
/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `c_abstract_http_ws_async_register`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_ws_async_register_byte(value *argv,
                                                           int argn) {
  (void)argn;
  return cdd_ocaml_nat_c_abstract_http_ws_async_register(
      argv[0], argv[1], argv[2], argv[3], argv[4], argv[5]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_ws_send_async(value _p0, value _p1,
                                                  value _p2, value _p3);
/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_ws_send_async`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_ws_send_async(value _p0, value _p1,
                                                  value _p2, value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  enum c_abstract_http_ws_opcode _in_1;
  uint8_t *_in_2 = NULL;
  size_t _in_3;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  _in_1 = (enum c_abstract_http_ws_opcode)Long_val(_p1);
  {
    size_t _blen = caml_string_length(_p2);
    _in_2 = (uint8_t *)CDD_OCAML_MALLOC(_blen + 1u);
    if (_in_2) {
      memcpy(_in_2, Bytes_val(_p2), _blen);
      _in_2[_blen] = 0u;
    }
  }
  _in_3 = (size_t)Long_val(_p3);
  caml_release_runtime_system();
  _ret = c_abstract_http_ws_send_async(_in_0, _in_1, (const uint8_t *)_in_2,
                                       _in_3);
  caml_acquire_runtime_system();
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_ws_send(value _p0, value _p1, value _p2,
                                            value _p3);
/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_ws_send`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_ws_send(value _p0, value _p1, value _p2,
                                            value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  enum c_abstract_http_ws_opcode _in_1;
  uint8_t *_in_2 = NULL;
  size_t _in_3;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  _in_1 = (enum c_abstract_http_ws_opcode)Long_val(_p1);
  {
    size_t _blen = caml_string_length(_p2);
    _in_2 = (uint8_t *)CDD_OCAML_MALLOC(_blen + 1u);
    if (_in_2) {
      memcpy(_in_2, Bytes_val(_p2), _blen);
      _in_2[_blen] = 0u;
    }
  }
  _in_3 = (size_t)Long_val(_p3);
  caml_release_runtime_system();
  _ret = c_abstract_http_ws_send(_in_0, _in_1, (const uint8_t *)_in_2, _in_3);
  caml_acquire_runtime_system();
  if (_in_2)
    CDD_OCAML_FREE_HEAP(_in_2);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_ws_close(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_ws_close`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_ws_close(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  int32_t _in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  _ret = c_abstract_http_ws_close(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_ws_set_tls_hooks(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_ws_set_tls_hooks`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_ws_set_tls_hooks(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  const struct HttpRawTlsHooks *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  _in_1 = (const struct HttpRawTlsHooks *)Nativeint_val(_p1);
  _ret = c_abstract_http_ws_set_tls_hooks(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_ws_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_ws_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_ws_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  _ret = c_abstract_http_ws_free(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_sse_init(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_sse_init`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_sse_init(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  const struct c_abstract_http_sse_config *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  _in_1 = (const struct c_abstract_http_sse_config *)Nativeint_val(_p1);
  _ret = c_abstract_http_sse_init(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_sse_sync_read_loop(value _p0, value _p1,
                                                       value _p2, value _p3,
                                                       value _p4, value _p5,
                                                       value _p6);
/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_sse_sync_read_loop`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @param _p6 Input OCaml value 6.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_sse_sync_read_loop(value _p0, value _p1,
                                                       value _p2, value _p3,
                                                       value _p4, value _p5,
                                                       value _p6) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam2(_p5, _p6);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpClient *_in_0;
  struct HttpRequest *_in_1;
  c_abstract_http_sse_on_event _in_2;
  c_abstract_http_sse_on_error _in_3;
  c_abstract_http_sse_on_close _in_4;
  void *_in_5;
  void *_in_6;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpClient *)Nativeint_val(_p0);
  _in_1 = (struct HttpRequest *)Nativeint_val(_p1);
  {
    union {
      intnat _raw;
      c_abstract_http_sse_on_event _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p2);
    _in_2 = _ufp._fn;
  }
  {
    union {
      intnat _raw;
      c_abstract_http_sse_on_error _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p3);
    _in_3 = _ufp._fn;
  }
  {
    union {
      intnat _raw;
      c_abstract_http_sse_on_close _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p4);
    _in_4 = _ufp._fn;
  }
  _in_5 = (void *)Nativeint_val(_p5);
  _in_6 = (void *)Nativeint_val(_p6);
  caml_release_runtime_system();
  _ret = c_abstract_http_sse_sync_read_loop(_in_0, _in_1, _in_2, _in_3, _in_4,
                                            _in_5, _in_6);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_sse_sync_read_loop_byte(value *argv,
                                                            int argn);
/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `c_abstract_http_sse_sync_read_loop`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (7).
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_sse_sync_read_loop_byte(value *argv,
                                                            int argn) {
  (void)argn;
  return cdd_ocaml_nat_c_abstract_http_sse_sync_read_loop(
      argv[0], argv[1], argv[2], argv[3], argv[4], argv[5], argv[6]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_sse_async_register(value _p0, value _p1,
                                                       value _p2, value _p3,
                                                       value _p4, value _p5);
/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_sse_async_register`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_sse_async_register(value _p0, value _p1,
                                                       value _p2, value _p3,
                                                       value _p4, value _p5) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam1(_p5);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpClient *_in_0;
  struct HttpRequest *_in_1;
  c_abstract_http_sse_on_event _in_2;
  c_abstract_http_sse_on_error _in_3;
  c_abstract_http_sse_on_close _in_4;
  void *_in_5;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpClient *)Nativeint_val(_p0);
  _in_1 = (struct HttpRequest *)Nativeint_val(_p1);
  {
    union {
      intnat _raw;
      c_abstract_http_sse_on_event _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p2);
    _in_2 = _ufp._fn;
  }
  {
    union {
      intnat _raw;
      c_abstract_http_sse_on_error _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p3);
    _in_3 = _ufp._fn;
  }
  {
    union {
      intnat _raw;
      c_abstract_http_sse_on_close _fn;
    } _ufp;
    _ufp._raw = Nativeint_val(_p4);
    _in_4 = _ufp._fn;
  }
  _in_5 = (void *)Nativeint_val(_p5);
  _ret = c_abstract_http_sse_async_register(_in_0, _in_1, _in_2, _in_3, _in_4,
                                            _in_5);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_sse_async_register_byte(value *argv,
                                                            int argn);
/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `c_abstract_http_sse_async_register`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_sse_async_register_byte(value *argv,
                                                            int argn) {
  (void)argn;
  return cdd_ocaml_nat_c_abstract_http_sse_async_register(
      argv[0], argv[1], argv[2], argv[3], argv[4], argv[5]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_c_abstract_http_sse_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_sse_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_c_abstract_http_sse_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpRequest *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpRequest *)Nativeint_val(_p0);
  _ret = c_abstract_http_sse_free(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_apple_global_init(value _unit);
/**
 * @brief Native OCaml 5.5 C stub for `http_apple_global_init`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_apple_global_init(value _unit) {
  CAMLparam1(_unit);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  (void)_tup;
  (void)_vtmp;
  (void)_unit;
  _ret = http_apple_global_init();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_apple_global_cleanup(value _unit);
/**
 * @brief Native OCaml 5.5 C stub for `http_apple_global_cleanup`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_apple_global_cleanup(value _unit) {
  CAMLparam1(_unit);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  (void)_tup;
  (void)_vtmp;
  (void)_unit;
  _ret = http_apple_global_cleanup();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_apple_context_init(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_apple_context_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_apple_context_init(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  void *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (void *)Nativeint_val(_p0);
  _ret = http_apple_context_init(_in_0);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_apple_context_free(value _p0);
/**
 * @brief Native OCaml 5.5 C stub for `http_apple_context_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_apple_context_free(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpTransportContext *_in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpTransportContext *)cdd_unbox_http_transport_context(_p0);
  _ret = http_apple_context_free(_in_0);
  {
    struct cdd_wrap_http_transport_context *_dw =
        (struct cdd_wrap_http_transport_context *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_apple_config_apply(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `http_apple_config_apply`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_apple_config_apply(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpTransportContext *_in_0;
  const struct HttpConfig *_in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpTransportContext *)cdd_unbox_http_transport_context(_p0);
  _in_1 = (const struct HttpConfig *)Nativeint_val(_p1);
  _ret = http_apple_config_apply(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_apple_set_use_nsurlsession(value _p0, value _p1);
/**
 * @brief Native OCaml 5.5 C stub for `http_apple_set_use_nsurlsession`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_apple_set_use_nsurlsession(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpTransportContext *_in_0;
  int32_t _in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpTransportContext *)cdd_unbox_http_transport_context(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  _ret = http_apple_set_use_nsurlsession(_in_0, _in_1);
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_apple_send(value _p0, value _p1, value _p2);
/**
 * @brief Native OCaml 5.5 C stub for `http_apple_send`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_apple_send(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpTransportContext *_in_0;
  const struct HttpRequest *_in_1;
  void *_in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpTransportContext *)cdd_unbox_http_transport_context(_p0);
  _in_1 = (const struct HttpRequest *)Nativeint_val(_p1);
  _in_2 = (void *)Nativeint_val(_p2);
  caml_release_runtime_system();
  _ret = http_apple_send(_in_0, _in_1, _in_2);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_http_apple_send_multi(value _p0, value _p1, value _p2,
                                          value _p3);
/**
 * @brief Native OCaml 5.5 C stub for `http_apple_send_multi`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
#endif
value cdd_ocaml_nat_http_apple_send_multi(value _p0, value _p1, value _p2,
                                          value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  c_abstract_http_error_t _ret;
  struct HttpTransportContext *_in_0;
  struct ModalityEventLoop *_in_1;
  const struct HttpMultiRequest *_in_2;
  void *_in_3;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct HttpTransportContext *)cdd_unbox_http_transport_context(_p0);
  _in_1 = (struct ModalityEventLoop *)cdd_unbox_modality_event_loop(_p1);
  _in_2 = (const struct HttpMultiRequest *)Nativeint_val(_p2);
  _in_3 = (void *)Nativeint_val(_p3);
  caml_release_runtime_system();
  _ret = http_apple_send_multi(_in_0, _in_1, _in_2, _in_3);
  caml_acquire_runtime_system();
  {
    _res = Val_long((long)(_ret));
  }
  CAMLreturn(_res);
}
