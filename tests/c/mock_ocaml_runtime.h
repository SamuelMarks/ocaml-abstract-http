/**
 * @file mock_ocaml_runtime.h
 * @brief Thread-safe ISO C89 mock of the OCaml 5.5 C runtime
 * (`<caml/mlvalues.h>`) enabling standalone C89 ABI, callback, foreign-thread,
 * and OOM coverage testing with zero macro-branch artifacts.
 */
#ifndef CAH_MOCK_OCAML_RUNTIME_H
/** @brief Header guard for `mock_ocaml_runtime.h`. */
#define CAH_MOCK_OCAML_RUNTIME_H

#include <stddef.h>
#if defined(_MSC_VER) && _MSC_VER < 1600
typedef __int32 int32_t;
typedef unsigned __int32 uint32_t;
typedef __int64 int64_t;
typedef unsigned __int64 uint64_t;
typedef unsigned char uint8_t;
#else
#include <stdint.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

/** @brief Mock OCaml tagged word / heap block pointer type. */
typedef intptr_t value;
/** @brief Mock OCaml signed native integer type. */
typedef intptr_t intnat;
/** @brief Mock OCaml unsigned native integer type. */
typedef uintptr_t uintnat;
/** @brief Mock OCaml block/string size type. */
typedef size_t mlsize_t;

/** @brief Tagged OCaml `()` / `0` / `false` / `None` immediate (`1`). */
#define Val_unit ((value)1)
/** @brief Tagged OCaml `false` immediate (`1`). */
#define Val_false ((value)1)
/** @brief Tagged OCaml `true` immediate (`3`). */
#define Val_true ((value)3)

/**
 * @brief Encodes a signed C long into a tagged OCaml immediate.
 * @param x Signed integer to tag.
 * @return Tagged odd `value`.
 */
value mock_val_long(long x);

/**
 * @brief Decodes a tagged OCaml immediate into a signed C long.
 * @param v Tagged OCaml immediate.
 * @return Untaggged signed `long`.
 */
long mock_long_val(value v);

/**
 * @brief Encodes a C boolean (`0` / non-zero) as `Val_false` or `Val_true`.
 * @param cond C boolean integer.
 * @return `Val_true` or `Val_false`.
 */
value mock_val_bool(int cond);

/**
 * @brief Decodes an OCaml boolean immediate into `0` or `1`.
 * @param v OCaml boolean value.
 * @return `1` if `Val_true`, `0` if `Val_false`.
 */
int mock_bool_val(value v);

/**
 * @brief Tests whether `v` is an immediate integer (`(v & 1) != 0`).
 * @param v OCaml value.
 * @return `1` when immediate, `0` when heap block or exception result.
 */
int mock_is_long(value v);

/**
 * @brief Queries the tag byte (`0..255`) of heap block `v`.
 * @param v Heap-allocated mock block.
 * @return Block tag integer.
 */
int mock_tag_val(value v);

/**
 * @brief Queries the word count (`wosize`) of heap block `v`.
 * @param v Heap-allocated mock block.
 * @return Number of `value` fields in `v`.
 */
mlsize_t mock_wosize_val(value v);

/**
 * @brief Returns a mutable pointer to field `idx` of tuple/record block `v`.
 * @param v Heap-allocated tuple/record block.
 * @param idx Zero-based field index.
 * @return Pointer to `Field(v, idx)`.
 */
value *mock_field_ptr(value v, size_t idx);

/**
 * @brief Stores `val` into field `idx` of tuple/record block `v`.
 * @param v Heap-allocated tuple/record block.
 * @param idx Zero-based field index.
 * @param val Value to store.
 */
void mock_store_field(value v, size_t idx, value val);

/**
 * @brief Returns the NUL-padded byte pointer of an OCaml `string` block.
 * @param v Mock string block.
 * @return Read-only `const char *` buffer.
 */
const char *mock_string_val(value v);

/**
 * @brief Returns the mutable byte pointer of an OCaml `bytes` block.
 * @param v Mock string/bytes block.
 * @return Mutable `unsigned char *` buffer.
 */
unsigned char *mock_bytes_val(value v);

/**
 * @brief Queries exact byte length of an OCaml `string`/`bytes` block.
 * @param v Mock string/bytes block.
 * @return Exact byte count (preserving embedded `\0` bytes).
 */
mlsize_t caml_string_length(value v);

/**
 * @brief Unboxes a `caml_copy_int32` value.
 * @param v Boxed `int32` block or tagged immediate.
 * @return `int32_t` value.
 */
int32_t mock_int32_val(value v);

/**
 * @brief Unboxes a `caml_copy_int64` value.
 * @param v Boxed `int64` block or tagged immediate.
 * @return `int64_t` value.
 */
int64_t mock_int64_val(value v);

/**
 * @brief Unboxes a `caml_copy_nativeint` value.
 * @param v Boxed `nativeint` block or tagged immediate.
 * @return `intnat` value.
 */
intnat mock_nativeint_val(value v);

/**
 * @brief Unboxes a `caml_copy_double` value.
 * @param v Boxed `double` block.
 * @return `double` value.
 */
double mock_double_val(value v);

/**
 * @brief Extracts raw data buffer pointer from a mock Bigarray block.
 * @param v Mock Bigarray block.
 * @return Raw C byte buffer pointer.
 */
void *mock_ba_data_val(value v);

/**
 * @brief Extracts custom payload pointer from a `Custom_tag` block.
 * @param v Mock custom block.
 * @return Pointer to custom struct payload.
 */
void *mock_data_custom_val(value v);

/** @brief Tag integer as OCaml `int`. */
#define Val_int(x) mock_val_long((long)(x))
/** @brief Untag OCaml `int`. */
#define Int_val(v) ((int)mock_long_val(v))
/** @brief Tag `long` as OCaml immediate. */
#define Val_long(x) mock_val_long((long)(x))
/** @brief Untag OCaml immediate to `long`. */
#define Long_val(v) mock_long_val(v)
/** @brief Encode boolean as OCaml `bool`. */
#define Val_bool(x) mock_val_bool((int)(x))
/** @brief Decode OCaml `bool`. */
#define Bool_val(v) mock_bool_val(v)
/** @brief Immediate check macro. */
#define Is_long(v) mock_is_long(v)
/** @brief Block tag accessor macro. */
#define Tag_val(v) mock_tag_val(v)
/** @brief Block word-size accessor macro. */
#define Wosize_val(v) mock_wosize_val(v)
/** @brief Lvalue field accessor macro. */
#define Field(v, i) (*mock_field_ptr((v), (size_t)(i)))
/** @brief Field write macro. */
#define Store_field(b, i, v) mock_store_field((b), (size_t)(i), (v))
/** @brief Immutable string pointer macro. */
#define String_val(v) mock_string_val(v)
/** @brief Mutable bytes pointer macro. */
#define Bytes_val(v) mock_bytes_val(v)
/** @brief Boxed `int32` accessor macro. */
#define Int32_val(v) mock_int32_val(v)
/** @brief Boxed `int64` accessor macro. */
#define Int64_val(v) mock_int64_val(v)
/** @brief Boxed `nativeint` accessor macro. */
#define Nativeint_val(v) mock_nativeint_val(v)
/** @brief Boxed `double` accessor macro. */
#define Double_val(v) mock_double_val(v)
/** @brief Bigarray data pointer macro. */
#define Caml_ba_data_val(v) mock_ba_data_val(v)
/** @brief Custom block payload pointer macro. */
#define Data_custom_val(v) mock_data_custom_val(v)

/** @brief No-op GC frame root macro (`0` params). */
#define CAMLparam0() int _mock_caml_frame = 0
/** @brief No-op GC frame root macro (`1` param). */
#define CAMLparam1(a) int _mock_caml_frame = (int)((a) != 0)
/** @brief No-op GC frame root macro (`2` params). */
#define CAMLparam2(a, b) int _mock_caml_frame = (int)(((a) ^ (b)) != 0)
/** @brief No-op GC frame root macro (`3` params). */
#define CAMLparam3(a, b, c) int _mock_caml_frame = (int)(((a) ^ (b) ^ (c)) != 0)
/** @brief No-op GC frame root macro (`4` params). */
#define CAMLparam4(a, b, c, d)                                                 \
  int _mock_caml_frame = (int)(((a) ^ (b) ^ (c) ^ (d)) != 0)
/** @brief No-op GC frame root macro (`5` params). */
#define CAMLparam5(a, b, c, d, e)                                              \
  int _mock_caml_frame = (int)(((a) ^ (b) ^ (c) ^ (d) ^ (e)) != 0)
#if defined(__GNUC__) || defined(__clang__)
/** @brief Unused-declaration attribute for mock `CAMLxparam*` macros. */
#define MOCK_CAMLP_UNUSED __attribute__((__unused__))
#else
/** @brief Unused-declaration attribute fallback. */
#define MOCK_CAMLP_UNUSED
#endif

/** @brief Extra GC root macro (`1` param). */
#define CAMLxparam1(a) MOCK_CAMLP_UNUSED int _mock_xp1_##a = (int)((a) != 0)
/** @brief Extra GC root macro (`2` params). */
#define CAMLxparam2(a, b)                                                      \
  MOCK_CAMLP_UNUSED int _mock_xp2_##a = (int)(((a) ^ (b)) != 0)
/** @brief Extra GC root macro (`3` params). */
#define CAMLxparam3(a, b, c)                                                   \
  MOCK_CAMLP_UNUSED int _mock_xp3_##a = (int)(((a) ^ (b) ^ (c)) != 0)
/** @brief Extra GC root macro (`4` params). */
#define CAMLxparam4(a, b, c, d)                                                \
  MOCK_CAMLP_UNUSED int _mock_xp4_##a = (int)(((a) ^ (b) ^ (c) ^ (d)) != 0)
/** @brief Extra GC root macro (`5` params). */
#define CAMLxparam5(a, b, c, d, e)                                             \
  MOCK_CAMLP_UNUSED int _mock_xp5_##a =                                        \
      (int)(((a) ^ (b) ^ (c) ^ (d) ^ (e)) != 0)
/** @brief Local GC root macro (`1` var). */
#define CAMLlocal1(a) value a = Val_unit
/** @brief Local GC root macro (`2` vars). */
#define CAMLlocal2(a, b)                                                       \
  value a = Val_unit;                                                          \
  value b = Val_unit
/** @brief Local GC root macro (`3` vars). */
#define CAMLlocal3(a, b, c)                                                    \
  value a = Val_unit;                                                          \
  value b = Val_unit;                                                          \
  value c = Val_unit
/** @brief Local GC root macro (`4` vars). */
#define CAMLlocal4(a, b, c, d)                                                 \
  value a = Val_unit;                                                          \
  value b = Val_unit;                                                          \
  value c = Val_unit;                                                          \
  value d = Val_unit
/** @brief Frame drop macro. */
#define CAMLdrop (void)_mock_caml_frame
/** @brief Value return macro popping mock GC frame. */
#define CAMLreturn(x)                                                          \
  do {                                                                         \
    (void)_mock_caml_frame;                                                    \
    return (x);                                                                \
  } while (0)

/** @brief Mock Bigarray `char` element flag. */
#define CAML_BA_CHAR 0x02
/** @brief Mock Bigarray C layout flag. */
#define CAML_BA_C_LAYOUT 0x00
/** @brief Mock Bigarray managed memory flag. */
#define CAML_BA_MANAGED 0x200

/**
 * @brief Mock OCaml `custom_operations` descriptor table.
 */
struct custom_operations {
  const char *identifier;             /**< Custom type identifier. */
  void (*finalize)(value v);          /**< GC finalizer. */
  int (*compare)(value v1, value v2); /**< Total comparator. */
  intnat (*hash)(value v);            /**< Hash function. */
  void (*serialize)(value v, uintnat *b32, uintnat *b64); /**< Serializer. */
  uintnat (*deserialize)(void *dst);                      /**< Deserializer. */
  int (*compare_ext)(value v1, value v2); /**< External comparator. */
  const void *fixed_length;               /**< Fixed-length info. */
};

/** @brief Default null serializer pointer. */
#define custom_serialize_default NULL
/** @brief Default null deserializer pointer. */
#define custom_deserialize_default NULL
/** @brief Default null external comparator pointer. */
#define custom_compare_ext_default NULL
/** @brief Default null fixed-length descriptor. */
#define custom_fixed_length_default NULL

/**
 * @brief Allocates a mock tuple/variant block with `wosize` fields and `tag`.
 * @param wosize Field count.
 * @param tag Block tag (`0..255`).
 * @return Mock heap block `value`.
 */
value caml_alloc(mlsize_t wosize, int tag);

/**
 * @brief Allocates a small mock tuple/variant block.
 * @param wosize Field count.
 * @param tag Block tag.
 * @return Mock heap block `value`.
 */
value caml_alloc_small(mlsize_t wosize, int tag);

/**
 * @brief Allocates a mock tuple with `wosize` fields (`tag == 0`).
 * @param wosize Field count.
 * @return Mock tuple `value`.
 */
value caml_alloc_tuple(mlsize_t wosize);

/**
 * @brief Allocates a zero-filled mock `string`/`bytes` of `len` bytes.
 * @param len Byte length.
 * @return Mock string `value`.
 */
value caml_alloc_string(mlsize_t len);

/**
 * @brief Allocates a mock `string` initialized from `len` bytes at `src`.
 * @param len Exact byte count.
 * @param src Source byte pointer.
 * @return Mock string `value`.
 */
value caml_alloc_initialized_string(mlsize_t len, const char *src);

/**
 * @brief Allocates a mock `string` copied from NUL-terminated `s`.
 * @param s NUL-terminated C string.
 * @return Mock string `value`.
 */
value caml_copy_string(const char *s);

/**
 * @brief Boxes an `int32_t` value.
 * @param x 32-bit signed integer.
 * @return Mock boxed `int32` value.
 */
value caml_copy_int32(int32_t x);

/**
 * @brief Boxes an `int64_t` value.
 * @param x 64-bit signed integer.
 * @return Mock boxed `int64` value.
 */
value caml_copy_int64(int64_t x);

/**
 * @brief Boxes a `nativeint` (`intnat`) value.
 * @param x Native integer.
 * @return Mock boxed `nativeint` value.
 */
value caml_copy_nativeint(intnat x);

/**
 * @brief Boxes a `double` (`float` in OCaml) value.
 * @param d Double-precision float.
 * @return Mock boxed `double` value.
 */
value caml_copy_double(double d);

/**
 * @brief Allocates a mock C-layout Bigarray block.
 * @param flags Bigarray kind/layout flags.
 * @param num_dims Number of dimensions.
 * @param data Optional external data pointer (`NULL` allocates internally).
 * @param dim Dimension array (`dim[0]` = byte length).
 * @return Mock Bigarray `value`.
 */
value caml_ba_alloc(int flags, int num_dims, void *data, const intnat *dim);

/**
 * @brief Allocates a mock `Custom_tag` block with `ops` and `bsize` payload.
 * @param ops Custom operations table.
 * @param bsize Payload size in bytes.
 * @param used GC used memory hint.
 * @param max GC max memory hint.
 * @return Mock custom block `value`.
 */
value caml_alloc_custom(struct custom_operations *ops, uintnat bsize,
                        mlsize_t used, mlsize_t max);

/**
 * @brief Allocates a mock `Custom_tag` block (`caml_alloc_custom_mem`).
 * @param ops Custom operations table.
 * @param bsize Payload size in bytes.
 * @param mem Off-heap memory size hint.
 * @return Mock custom block `value`.
 */
value caml_alloc_custom_mem(struct custom_operations *ops, uintnat bsize,
                            mlsize_t mem);

/**
 * @brief Registers a generational global root in the mock runtime.
 * @param root_ptr Address of `value` slot.
 */
void caml_register_generational_global_root(value *root_ptr);

/**
 * @brief Removes a generational global root in the mock runtime.
 * @param root_ptr Address of `value` slot.
 */
void caml_remove_generational_global_root(value *root_ptr);

/**
 * @brief Mock OCaml 5 runtime lock release hook.
 */
void caml_release_runtime_system(void);

/**
 * @brief Mock OCaml 5 runtime lock acquire hook.
 */
void caml_acquire_runtime_system(void);

/**
 * @brief Mock foreign C thread registration (`1` on success, `0` when faulted).
 * @return `1` on success, `0` when simulated failure is enabled.
 */
int caml_c_thread_register(void);

/**
 * @brief Mock foreign C thread unregistration.
 * @return Always `1`.
 */
int caml_c_thread_unregister(void);

/**
 * @brief Tests whether `v` encodes an uncaught OCaml exception result.
 * @param v Callback return word.
 * @return Non-zero when `v` was produced by `mock_make_exception_result`.
 */
int mock_is_exception_result(value v);

/**
 * @brief Wraps an exception value in OCaml's low-bit `2` exception tag.
 * @param exn Inner value (`Val_unit` etc.).
 * @return Encoded exception-result word.
 */
value mock_make_exception_result(value exn);

/** @brief Exception result predicate macro. */
#define Is_exception_result(v) mock_is_exception_result(v)

/**
 * @brief Invokes a 1-argument mock OCaml closure.
 * @param clos Closure created via `mock_ocaml_make_closure1`.
 * @param a1 Argument 1.
 * @return Closure result or exception result.
 */
value caml_callback_exn(value clos, value a1);

/**
 * @brief Invokes a 2-argument mock OCaml closure.
 * @param clos Closure created via `mock_ocaml_make_closure2`.
 * @param a1 Argument 1.
 * @param a2 Argument 2.
 * @return Closure result or exception result.
 */
value caml_callback2_exn(value clos, value a1, value a2);

/**
 * @brief Invokes a 3-argument mock OCaml closure.
 * @param clos Closure created via `mock_ocaml_make_closure3`.
 * @param a1 Argument 1.
 * @param a2 Argument 2.
 * @param a3 Argument 3.
 * @return Closure result or exception result.
 */
value caml_callback3_exn(value clos, value a1, value a2, value a3);

/* --- Test Harness Helpers for `tests/c/` --- */

/**
 * @brief Allocates a 1-argument mock closure carrying `env`.
 * @param fn C callback `(env, a1) -> value`.
 * @param env Arbitrary test context pointer.
 * @return Mock closure `value`.
 */
value mock_ocaml_make_closure1(value (*fn)(void *env, value a1), void *env);

/**
 * @brief Allocates a 2-argument mock closure carrying `env`.
 * @param fn C callback `(env, a1, a2) -> value`.
 * @param env Arbitrary test context pointer.
 * @return Mock closure `value`.
 */
value mock_ocaml_make_closure2(value (*fn)(void *env, value a1, value a2),
                               void *env);

/**
 * @brief Allocates a 3-argument mock closure carrying `env`.
 * @param fn C callback `(env, a1, a2, a3) -> value`.
 * @param env Arbitrary test context pointer.
 * @return Mock closure `value`.
 */
value mock_ocaml_make_closure3(value (*fn)(void *env, value a1, value a2,
                                           value a3),
                               void *env);

/**
 * @brief Builds `Result.Ok v_ok` (`tag == 0`, size `1`).
 * @param v_ok Inner `Ok` value.
 * @return Mock `Ok v_ok` block.
 */
value mock_ocaml_result_ok(value v_ok);

/**
 * @brief Builds `Result.Error (Val_int(rc), caml_copy_string(msg))` (`tag ==
 * 1`).
 * @param rc C error code (`0` tests fallback to
 * `C_ABSTRACT_HTTP_ERR_CANCELED`).
 * @param msg Diagnostic error string.
 * @return Mock `Error (rc, msg)` block.
 */
value mock_ocaml_result_err(int rc, const char *msg);

/**
 * @brief Configures `caml_c_thread_register()` to return `rc` (`1` or `0`).
 * @param rc Desired return value.
 */
void mock_ocaml_set_thread_register_rc(int rc);

/**
 * @brief Queries currently active generational global root count.
 * @return Active root count (`0` when all callbacks are cleaned up).
 */
int mock_ocaml_active_roots(void);

/**
 * @brief Invokes `finalize`, `compare`, and `hash` on custom blocks `v1` and
 * `v2` to exercise `custom_operations` tables in C tests.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @param run_finalize Non-zero to invoke `ops->finalize(v1)`.
 * @return Comparison result `ops->compare(v1, v2)`.
 */
int mock_ocaml_exercise_custom_ops(value v1, value v2, int run_finalize);

/**
 * @brief Releases all mock heap blocks allocated since the previous reset.
 */
void mock_ocaml_reset_arena(void);

#ifdef __cplusplus
}
#endif

#endif /* CAH_MOCK_OCAML_RUNTIME_H */
