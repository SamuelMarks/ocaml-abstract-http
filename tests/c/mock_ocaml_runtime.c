/**
 * @file mock_ocaml_runtime.c
 * @brief Thread-safe ISO C89 arena-backed implementation of
 * `mock_ocaml_runtime.h`.
 */
#include "mock_ocaml_runtime.h"

#include <pthread.h>
#include <stdlib.h>
#include <string.h>

/** @brief Discriminant of mock heap object kinds. */
enum MockBlockKind {
  MOCK_BLK_TUPLE = 1,
  MOCK_BLK_STRING = 2,
  MOCK_BLK_INT32 = 3,
  MOCK_BLK_INT64 = 4,
  MOCK_BLK_NATIVEINT = 5,
  MOCK_BLK_DOUBLE = 6,
  MOCK_BLK_BIGARRAY = 7,
  MOCK_BLK_CUSTOM = 8,
  MOCK_BLK_CLOSURE = 9
};

/** @brief Header stored immediately before every mock heap block payload. */
struct MockBlockHeader {
  struct MockBlockHeader *next;    /**< Intrusive arena linked-list pointer. */
  enum MockBlockKind kind;         /**< Object kind discriminant. */
  int tag;                         /**< OCaml block tag (`0..255`). */
  mlsize_t size;                   /**< Word count or byte length. */
  struct custom_operations *c_ops; /**< Custom operations when `CUSTOM`. */
  void *ba_buf;     /**< Owned Bigarray buffer when `BIGARRAY`. */
  int ba_owned;     /**< `1` if `ba_buf` is owned by arena. */
  double align_pad; /**< Ensures 8-byte payload alignment. */
};

/** @brief Payload of `MOCK_BLK_CLOSURE` blocks. */
struct MockClosure {
  void *env;                          /**< Closure environment pointer. */
  value (*fn1)(void *, value);        /**< 1-arg entry point. */
  value (*fn2)(void *, value, value); /**< 2-arg entry point. */
  value (*fn3)(void *, value, value, value); /**< 3-arg entry point. */
};

/** @brief Global mutex protecting the mock block arena and root counters. */
static pthread_mutex_t g_mock_mtx = PTHREAD_MUTEX_INITIALIZER;
/** @brief Head of allocated mock blocks freed on `mock_ocaml_reset_arena`. */
static struct MockBlockHeader *g_arena_head = NULL;
/** @brief Count of active generational global roots. */
static int g_active_roots = 0;
/** @brief Return value configured for `caml_c_thread_register`. */
static int g_thread_reg_rc = 1;

/**
 * @brief Allocates a mock block header + `payload_bytes` in the arena.
 * @param kind Mock block kind.
 * @param tag Block tag.
 * @param size Logical `wosize` or byte count.
 * @param payload_bytes Byte size of payload trailing header.
 * @return Aligned `value` pointing to payload.
 */
static value mock_alloc_raw(enum MockBlockKind kind, int tag, mlsize_t size,
                            size_t payload_bytes) {
  size_t total = sizeof(struct MockBlockHeader) +
                 (payload_bytes > 0u ? payload_bytes : 8u);
  struct MockBlockHeader *hdr = (struct MockBlockHeader *)calloc(1u, total);
  hdr->kind = kind;
  hdr->tag = tag;
  hdr->size = size;
  pthread_mutex_lock(&g_mock_mtx);
  hdr->next = g_arena_head;
  g_arena_head = hdr;
  pthread_mutex_unlock(&g_mock_mtx);
  return (value)(hdr + 1);
}

/**
 * @brief Recovers the `MockBlockHeader` preceding `v`.
 * @param v Heap block `value`.
 * @return Pointer to `struct MockBlockHeader`.
 */
static struct MockBlockHeader *mock_hdr(value v) {
  return ((struct MockBlockHeader *)v) - 1;
}

value mock_val_long(long x) {
  return (value)(((uintnat)(intnat)x << 1u) | (uintnat)1u);
}

long mock_long_val(value v) { return (long)((intnat)v >> 1); }

value mock_val_bool(int cond) { return cond ? Val_true : Val_false; }

int mock_bool_val(value v) { return v != Val_false; }

int mock_is_long(value v) { return ((uintnat)v & (uintnat)1u) != 0u; }

int mock_tag_val(value v) { return mock_hdr(v)->tag; }

mlsize_t mock_wosize_val(value v) { return mock_hdr(v)->size; }

value *mock_field_ptr(value v, size_t idx) { return &(((value *)v)[idx]); }

void mock_store_field(value v, size_t idx, value val) {
  ((value *)v)[idx] = val;
}

const char *mock_string_val(value v) { return (const char *)v; }

unsigned char *mock_bytes_val(value v) { return (unsigned char *)v; }

mlsize_t caml_string_length(value v) { return mock_hdr(v)->size; }

int32_t mock_int32_val(value v) {
  if (mock_is_long(v)) {
    return (int32_t)mock_long_val(v);
  }
  return *((const int32_t *)v);
}

int64_t mock_int64_val(value v) {
  if (mock_is_long(v)) {
    return (int64_t)mock_long_val(v);
  }
  return *((const int64_t *)v);
}

intnat mock_nativeint_val(value v) {
  if (mock_is_long(v)) {
    return (intnat)mock_long_val(v);
  }
  return *((const intnat *)v);
}

double mock_double_val(value v) { return *((const double *)v); }

void *mock_ba_data_val(value v) { return mock_hdr(v)->ba_buf; }

void *mock_data_custom_val(value v) { return (void *)v; }

value caml_alloc(mlsize_t wosize, int tag) {
  size_t i;
  value v = mock_alloc_raw(MOCK_BLK_TUPLE, tag, wosize, wosize * sizeof(value));
  for (i = 0u; i < wosize; i++) {
    ((value *)v)[i] = Val_unit;
  }
  return v;
}

value caml_alloc_small(mlsize_t wosize, int tag) {
  return caml_alloc(wosize, tag);
}

value caml_alloc_tuple(mlsize_t wosize) { return caml_alloc(wosize, 0); }

value caml_alloc_string(mlsize_t len) {
  return mock_alloc_raw(MOCK_BLK_STRING, 252, len, len + 1u);
}

value caml_alloc_initialized_string(mlsize_t len, const char *src) {
  value v = caml_alloc_string(len);
  if (len > 0u && src != NULL) {
    memcpy((void *)v, src, len);
  }
  ((char *)v)[len] = '\0';
  return v;
}

value caml_copy_string(const char *s) {
  size_t len = (s != NULL) ? strlen(s) : 0u;
  return caml_alloc_initialized_string(len, s);
}

value caml_copy_int32(int32_t x) {
  value v = mock_alloc_raw(MOCK_BLK_INT32, 255, 1u, sizeof(int32_t));
  *((int32_t *)v) = x;
  return v;
}

value caml_copy_int64(int64_t x) {
  value v = mock_alloc_raw(MOCK_BLK_INT64, 255, 1u, sizeof(int64_t));
  *((int64_t *)v) = x;
  return v;
}

value caml_copy_nativeint(intnat x) {
  value v = mock_alloc_raw(MOCK_BLK_NATIVEINT, 255, 1u, sizeof(intnat));
  *((intnat *)v) = x;
  return v;
}

value caml_copy_double(double d) {
  value v = mock_alloc_raw(MOCK_BLK_DOUBLE, 253, 1u, sizeof(double));
  *((double *)v) = d;
  return v;
}

value caml_ba_alloc(int flags, int num_dims, void *data, const intnat *dim) {
  size_t n = (num_dims > 0 && dim != NULL && dim[0] > 0) ? (size_t)dim[0] : 0u;
  value v = mock_alloc_raw(MOCK_BLK_BIGARRAY, 255, n, sizeof(void *));
  struct MockBlockHeader *h = mock_hdr(v);
  (void)flags;
  if (data != NULL) {
    h->ba_buf = data;
    h->ba_owned = 0;
  } else {
    h->ba_buf = calloc(1u, n > 0u ? n : 1u);
    h->ba_owned = 1;
  }
  return v;
}

value caml_alloc_custom(struct custom_operations *ops, uintnat bsize,
                        mlsize_t used, mlsize_t max) {
  value v =
      mock_alloc_raw(MOCK_BLK_CUSTOM, 255, (mlsize_t)bsize, (size_t)bsize);
  (void)used;
  (void)max;
  mock_hdr(v)->c_ops = ops;
  return v;
}

value caml_alloc_custom_mem(struct custom_operations *ops, uintnat bsize,
                            mlsize_t mem) {
  return caml_alloc_custom(ops, bsize, mem, 1u);
}

void caml_register_generational_global_root(value *root_ptr) {
  (void)root_ptr;
  pthread_mutex_lock(&g_mock_mtx);
  g_active_roots++;
  pthread_mutex_unlock(&g_mock_mtx);
}

void caml_remove_generational_global_root(value *root_ptr) {
  (void)root_ptr;
  pthread_mutex_lock(&g_mock_mtx);
  g_active_roots--;
  pthread_mutex_unlock(&g_mock_mtx);
}

void caml_release_runtime_system(void) {}

void caml_acquire_runtime_system(void) {}

int caml_c_thread_register(void) { return g_thread_reg_rc; }

int caml_c_thread_unregister(void) { return 1; }

int mock_is_exception_result(value v) {
  return ((uintnat)v & (uintnat)3u) == (uintnat)2u;
}

value mock_make_exception_result(value exn) {
  (void)exn;
  return (value)2;
}

value caml_callback_exn(value closure, value a1) {
  const struct MockClosure *c = (const struct MockClosure *)closure;
  return c->fn1(c->env, a1);
}

value caml_callback2_exn(value closure, value a1, value a2) {
  const struct MockClosure *c = (const struct MockClosure *)closure;
  return c->fn2(c->env, a1, a2);
}

value caml_callback3_exn(value closure, value a1, value a2, value a3) {
  const struct MockClosure *c = (const struct MockClosure *)closure;
  return c->fn3(c->env, a1, a2, a3);
}

value mock_ocaml_make_closure1(value (*fn)(void *env, value a1), void *env) {
  value v =
      mock_alloc_raw(MOCK_BLK_CLOSURE, 247, 1u, sizeof(struct MockClosure));
  struct MockClosure *c = (struct MockClosure *)v;
  c->env = env;
  c->fn1 = fn;
  return v;
}

value mock_ocaml_make_closure2(value (*fn)(void *env, value a1, value a2),
                               void *env) {
  value v =
      mock_alloc_raw(MOCK_BLK_CLOSURE, 247, 1u, sizeof(struct MockClosure));
  struct MockClosure *c = (struct MockClosure *)v;
  c->env = env;
  c->fn2 = fn;
  return v;
}

value mock_ocaml_make_closure3(value (*fn)(void *env, value a1, value a2,
                                           value a3),
                               void *env) {
  value v =
      mock_alloc_raw(MOCK_BLK_CLOSURE, 247, 1u, sizeof(struct MockClosure));
  struct MockClosure *c = (struct MockClosure *)v;
  c->env = env;
  c->fn3 = fn;
  return v;
}

value mock_ocaml_result_ok(value v_ok) {
  value r = caml_alloc_small(1u, 0);
  Field(r, 0) = v_ok;
  return r;
}

value mock_ocaml_result_err(int rc, const char *msg) {
  value pair = caml_alloc_small(2u, 0);
  value r = caml_alloc_small(1u, 1);
  Field(pair, 0) = Val_int(rc);
  Field(pair, 1) = caml_copy_string(msg);
  Field(r, 0) = pair;
  return r;
}

void mock_ocaml_set_thread_register_rc(int rc) { g_thread_reg_rc = rc; }

int mock_ocaml_active_roots(void) {
  int n;
  pthread_mutex_lock(&g_mock_mtx);
  n = g_active_roots;
  pthread_mutex_unlock(&g_mock_mtx);
  return n;
}

int mock_ocaml_exercise_custom_ops(value v1, value v2, int run_finalize) {
  struct custom_operations *ops = mock_hdr(v1)->c_ops;
  int cmp = 0;
  if (ops != NULL) {
    if (ops->hash != NULL) {
      (void)ops->hash(v1);
    }
    if (ops->compare != NULL) {
      cmp = ops->compare(v1, v2);
    }
    if (run_finalize && ops->finalize != NULL) {
      ops->finalize(v1);
    }
  }
  return cmp;
}

void mock_ocaml_reset_arena(void) {
  struct MockBlockHeader *cur;
  pthread_mutex_lock(&g_mock_mtx);
  cur = g_arena_head;
  g_arena_head = NULL;
  pthread_mutex_unlock(&g_mock_mtx);
  while (cur != NULL) {
    struct MockBlockHeader *nxt = cur->next;
    if (cur->ba_owned && cur->ba_buf != NULL) {
      free(cur->ba_buf);
    }
    free(cur);
    cur = nxt;
  }
}
