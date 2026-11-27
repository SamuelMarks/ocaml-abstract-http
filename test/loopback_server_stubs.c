/**
 * @file loopback_server_stubs.c
 * @brief OCaml 5.5 C stubs exposing `tests/c/mock_loopback_server.c` to the
 * OCaml integration test suite (`test/loopback_server.ml`).
 */
#define CAML_NAME_SPACE
#include <caml/alloc.h>
#include <caml/memory.h>
#include <caml/mlvalues.h>
#include <caml/threads.h>

#include "../tests/c/mock_loopback_server.c"

/**
 * @brief Starts a loopback server on `127.0.0.1:0` and returns `(rc, ptr)`.
 * @param v_unit OCaml unit argument.
 * @return `(rc, nativeint_ptr)`.
 */
CAMLprim value cah_test_loopback_start(value v_unit) {
  CAMLparam1(v_unit);
  CAMLlocal2(v_pair, v_ptr);
  struct CahLoopbackServer *srv = NULL;
  int rc = cah_loopback_server_start(&srv);
  v_ptr = caml_copy_nativeint((intnat)srv);
  v_pair = caml_alloc_small(2, 0);
  Field(v_pair, 0) = Val_int(rc);
  Field(v_pair, 1) = v_ptr;
  CAMLreturn(v_pair);
}

/**
 * @brief Queries the bound TCP port of `srv`.
 * @param v_ptr Boxed `nativeint` pointer to `struct CahLoopbackServer`.
 * @return Tagged integer port.
 */
CAMLprim value cah_test_loopback_port(value v_ptr) {
  const struct CahLoopbackServer *srv =
      (const struct CahLoopbackServer *)Nativeint_val(v_ptr);
  return Val_int(cah_loopback_server_port(srv));
}

/**
 * @brief Resets the `/flaky/<n>` attempt counter on `srv`.
 * @param v_ptr Boxed `nativeint` pointer to `struct CahLoopbackServer`.
 * @return `Val_unit`.
 */
CAMLprim value cah_test_loopback_reset_flaky(value v_ptr) {
  struct CahLoopbackServer *srv =
      (struct CahLoopbackServer *)Nativeint_val(v_ptr);
  cah_loopback_server_reset_flaky(srv);
  return Val_unit;
}

/**
 * @brief Stops and frees `srv` with the OCaml 5.5 runtime lock released.
 * @param v_ptr Boxed `nativeint` pointer to `struct CahLoopbackServer`.
 * @return `Val_unit`.
 */
CAMLprim value cah_test_loopback_stop(value v_ptr) {
  struct CahLoopbackServer *srv =
      (struct CahLoopbackServer *)Nativeint_val(v_ptr);
  caml_release_runtime_system();
  cah_loopback_server_stop(srv);
  caml_acquire_runtime_system();
  return Val_unit;
}
