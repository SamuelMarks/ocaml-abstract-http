/**
 * @file cah_ocaml_alloc.h
 * @brief Deterministic C89 heap allocation and OOM fault-injection primitives
 * for the OCaml 5.5 FFI runtime bridge.
 */
#ifndef CAH_OCAML_ALLOC_H
/** @brief Header guard for `cah_ocaml_alloc.h`. */
#define CAH_OCAML_ALLOC_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * @brief Allocates `size` uninitialized bytes on the C heap (with optional
 * countdown fault injection in test builds).
 * @param size Number of bytes to allocate (normalized to `>= 1`).
 * @return Heap pointer on success, or `NULL` on OOM / injected failure.
 */
void *cah_ocaml_malloc(size_t size);

/**
 * @brief Allocates a zero-initialized array of `count * size` bytes on the C
 * heap (with optional countdown fault injection in test builds).
 * @param count Number of elements (normalized to `>= 1`).
 * @param size Size of each element in bytes (normalized to `>= 1`).
 * @return Zeroed heap pointer on success, or `NULL` on OOM / injected failure.
 */
void *cah_ocaml_calloc(size_t count, size_t size);

/**
 * @brief Resizes an existing C heap allocation to `new_size` bytes (with
 * optional countdown fault injection in test builds).
 * @param ptr Existing heap pointer (may be `NULL`).
 * @param new_size Requested byte capacity (normalized to `>= 1`).
 * @return Resized heap pointer on success, or `NULL` on OOM / injected failure.
 */
void *cah_ocaml_realloc(void *ptr, size_t new_size);

/**
 * @brief Frees a C heap pointer previously allocated by `cah_ocaml_*` (no-op
 * when `ptr` is `NULL`).
 * @param ptr Heap pointer to release, or `NULL`.
 */
void cah_ocaml_free(void *ptr);

/**
 * @brief Convenience macro wrapping `cah_ocaml_malloc`.
 * @param sz Byte size to allocate.
 */
#define CAH_OCAML_MALLOC(sz) cah_ocaml_malloc(sz)

/**
 * @brief Convenience macro wrapping `cah_ocaml_calloc`.
 * @param n Element count.
 * @param sz Element byte size.
 */
#define CAH_OCAML_CALLOC(n, sz) cah_ocaml_calloc((n), (sz))

/**
 * @brief Convenience macro wrapping `cah_ocaml_realloc`.
 * @param p Existing heap pointer.
 * @param sz New byte capacity.
 */
#define CAH_OCAML_REALLOC(p, sz) cah_ocaml_realloc((p), (sz))

/**
 * @brief Convenience macro wrapping `cah_ocaml_free`.
 * @param p Heap pointer to free.
 */
#define CAH_OCAML_FREE(p) cah_ocaml_free(p)

#ifdef CAH_OCAML_TEST_FAULT_INJECT
/**
 * @brief Configures deterministic OOM countdown failure after `n` allocations
 * (`<= 0` disables fault injection; `1` fails the very next allocation).
 * @param n Countdown step (`<= 0` to disable, `>= 1` to arm).
 */
void cah_ocaml_test_set_fail_after(int n);

/**
 * @brief Queries the number of currently live un-freed C heap allocations
 * tracked by `cah_ocaml_*`.
 * @return Net live allocation count.
 */
int cah_ocaml_test_live_allocs(void);

/**
 * @brief Forces foreign-thread registration in `cah_ocaml_callbacks.c` to
 * simulate failure when `fail` is non-zero.
 * @param fail Non-zero to force failure, `0` for normal registration.
 */
void cah_ocaml_test_set_thread_reg_fail(int fail);

/**
 * @brief Queries whether foreign-thread registration fault injection is active.
 * @return Non-zero when forced failure is enabled, else `0`.
 */
int cah_ocaml_test_get_thread_reg_fail(void);

/**
 * @brief Resets all fault-injection countdowns, thread toggles, and
 * live-allocation counters.
 */
void cah_ocaml_test_reset_stats(void);
#endif

#ifdef __cplusplus
}
#endif

#endif /* CAH_OCAML_ALLOC_H */
