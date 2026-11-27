/**
 * @file cah_ocaml_alloc.c
 * @brief Implementation of ISO C89 heap wrappers and deterministic OOM
 * fault-injection counters for 100% C89 branch coverage.
 */
#include "cah_ocaml_alloc.h"
#include <stdlib.h>

#ifdef CAH_OCAML_TEST_FAULT_INJECT
/** @brief Countdown until next injected OOM (`<= 0` means disabled). */
static int g_cah_fail_after = 0;
/** @brief Net count of live allocations for leak verification. */
static int g_cah_live_allocs = 0;
/** @brief Forced foreign-thread registration failure toggle. */
static int g_cah_thread_reg_fail = 0;

void cah_ocaml_test_set_fail_after(int n) { g_cah_fail_after = n; }

int cah_ocaml_test_live_allocs(void) { return g_cah_live_allocs; }

void cah_ocaml_test_set_thread_reg_fail(int fail) {
  g_cah_thread_reg_fail = fail;
}

int cah_ocaml_test_get_thread_reg_fail(void) { return g_cah_thread_reg_fail; }

void cah_ocaml_test_reset_stats(void) {
  g_cah_fail_after = 0;
  g_cah_live_allocs = 0;
  g_cah_thread_reg_fail = 0;
}

/**
 * @brief Checks and decrements the OOM fault-injection countdown.
 * @return `1` when the current allocation should fail with `NULL`, else `0`.
 */
static int cah_should_inject_oom(void) {
  if (g_cah_fail_after > 0) {
    g_cah_fail_after--;
    if (g_cah_fail_after == 0) {
      return 1;
    }
  }
  return 0;
}
#endif

void *cah_ocaml_malloc(size_t size) {
  size_t eff = size > 0u ? size : 1u;
#ifdef CAH_OCAML_TEST_FAULT_INJECT
  if (cah_should_inject_oom()) {
    return NULL;
  }
  g_cah_live_allocs++;
#endif
  return malloc(eff);
}

void *cah_ocaml_calloc(size_t count, size_t size) {
  size_t eff_n = count > 0u ? count : 1u;
  size_t eff_sz = size > 0u ? size : 1u;
#ifdef CAH_OCAML_TEST_FAULT_INJECT
  if (cah_should_inject_oom()) {
    return NULL;
  }
  g_cah_live_allocs++;
#endif
  return calloc(eff_n, eff_sz);
}

void *cah_ocaml_realloc(void *ptr, size_t new_size) {
  size_t eff = new_size > 0u ? new_size : 1u;
#ifdef CAH_OCAML_TEST_FAULT_INJECT
  if (cah_should_inject_oom()) {
    return NULL;
  }
  if (ptr == NULL) {
    g_cah_live_allocs++;
  }
#endif
  return realloc(ptr, eff);
}

void cah_ocaml_free(void *ptr) {
  if (ptr != NULL) {
#ifdef CAH_OCAML_TEST_FAULT_INJECT
    g_cah_live_allocs--;
#endif
    free(ptr);
  }
}
