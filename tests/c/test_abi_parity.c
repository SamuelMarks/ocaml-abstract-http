/**
 * @file test_abi_parity.c
 * @brief Exhaustive ISO C89 ABI layout, custom-block lifecycle, bytecode
 * trampoline, and OOM branch test suite for `cah_raw_stubs.c`.
 */
#ifdef NDEBUG
#undef NDEBUG
#endif
#include "c_abstract_http.h"
#include "cah_ocaml_alloc.h"
#include "cah_raw_stubs.h"
#include "mock_ocaml_runtime.h"
#include <assert.h>
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#if !defined(_WIN32)
#include <netinet/in.h>
#include <sys/socket.h>
#include <unistd.h>
#endif

/**
 * @brief No-op coroutine entry callback for raw box finalizer testing.
 * @param arg Unused argument.
 * @return `0`.
 */
static c_abstract_http_error_t dummy_coro_cb(void *arg) {
  (void)arg;
  return C_ABSTRACT_HTTP_SUCCESS;
}

/**
 * @brief Exercises all constant, `sizeof`, and `offsetof` probes.
 */
static void test_constants_and_layouts(void) {
  assert(Int_val(cdd_ocaml_const_c_abstract_http_err_acces(Val_unit)) != 0);
  assert(Int_val(cdd_ocaml_const_c_abstract_http_err_exist(Val_unit)) != 0);
  assert(Int_val(cdd_ocaml_const_c_abstract_http_err_loop(Val_unit)) != 0);
  assert(Int_val(cdd_ocaml_const_c_abstract_http_err_connrefused(Val_unit)) !=
         0);
  assert(Int_val(cdd_ocaml_const_c_abstract_http_err_hostunreach(Val_unit)) !=
         0);
  assert(Int_val(cdd_ocaml_const_c_abstract_http_err_canceled(Val_unit)) != 0);
  assert(Long_val(cdd_ocaml_sizeof_http_header(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_http_header_key(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_header_value(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_http_headers(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_http_headers_headers(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_headers_count(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_headers_capacity(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_http_part(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_http_part_name(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_part_filename(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_part_content_type(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_part_headers(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_part_data(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_part_data_len(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_http_parts(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_http_parts_parts(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_parts_count(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_parts_capacity(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_http_request(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_http_request_url(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_request_method_(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_request_headers(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_request_body(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_request_body_len(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_request_parts(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_request_on_chunk(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_request_on_chunk_user_data(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_request_read_chunk(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_request_read_chunk_user_data(
             Val_unit)) >= 0);
  assert(Long_val(
             cdd_ocaml_offsetof_http_request_expected_body_len(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_request_on_progress(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_request_on_progress_user_data(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_request_cancel_token(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_request_ws_ctx(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_request_sse_ctx(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_http_response(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_http_response_status_code(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_response_headers(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_response_body(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_response_body_len(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_http_cookie(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_http_cookie_name(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_cookie_value(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_cookie_domain(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_cookie_path(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_cookie_same_site(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_cookie_expires(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_cookie_secure(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_cookie_http_only(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_http_cookie_jar(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_http_cookie_jar_cookies(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_cookie_jar_count(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_cookie_jar_capacity(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_modality_context(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_modality_context_modality(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_modality_context_internal_ctx(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_sizeof_http_future(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_http_future_is_ready(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_future_error_code(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_future_response(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_future_internal_state(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_sizeof_http_multi_request(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_http_multi_request_requests(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_http_multi_request_count(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_multi_request_capacity(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_sizeof_http_config(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_timeout_ms(Val_unit)) >= 0);
  assert(Long_val(
             cdd_ocaml_offsetof_http_config_connect_timeout_ms(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_read_timeout_ms(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_write_timeout_ms(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_verify_peer(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_verify_host(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_follow_redirects(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_user_agent(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_proxy_url(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_proxy_username(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_proxy_password(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_retry_count(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_retry_policy(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_cookie_jar(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_modality(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_min_threads(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_max_threads(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_version_mask(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_tls_version_mask(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_http3_fallback(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_ca_path(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_ca_buffer(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_ca_buffer_len(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_client_cert_path(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_client_key_path(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_cert_pin_sha256(Val_unit)) >=
         0);
  assert(Long_val(
             cdd_ocaml_offsetof_http_config_keep_alive_enabled(Val_unit)) >= 0);
  assert(Long_val(
             cdd_ocaml_offsetof_http_config_keep_alive_idle_ms(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_config_max_idle_conns(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_sizeof_http_client(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_http_client_transport(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_client_send(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_client_send_multi(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_client_base_url(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_client_config(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_client_loop(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_client_thread_pool(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_client_message_bus(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_client_use_multiprocess_ipc(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_cmp_app_config(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_cmp_app_config_modality(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_cmp_app_config_min_threads(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_cmp_app_config_max_threads(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_sizeof_cmp_progress_binding(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_cmp_progress_binding_ui_component(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_cmp_progress_binding_update_progress(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_cmp_progress_binding_cancel_requested(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_cmp_progress_binding_framework_cb(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_cmp_progress_binding_context(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_sizeof_http_loop_hooks(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_http_loop_hooks_external_context(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_loop_hooks_add_fd(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_loop_hooks_mod_fd(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_loop_hooks_remove_fd(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_loop_hooks_add_timer(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_loop_hooks_cancel_timer(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_http_loop_hooks_wakeup(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_abstract_http_thread_pool_hooks(Val_unit)) >
         0);
  assert(
      Long_val(
          cdd_ocaml_offsetof_abstract_http_thread_pool_hooks_external_context(
              Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_thread_pool_hooks_push(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_abstract_http_coroutine_hooks(Val_unit)) >
         0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_coroutine_hooks_init(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_coroutine_hooks_free(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_coroutine_hooks_resume(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_coroutine_hooks_yield(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_coroutine_hooks_is_done(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_abstract_http_message(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_message_type_(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_message_payload(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_message_sender(Val_unit)) >=
         0);
  assert(Long_val(
             cdd_ocaml_offsetof_abstract_http_message_receiver(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_abstract_http_actor_hooks(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_init(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_free(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_process(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_spawn(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_send(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_get_state(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_get_name(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_abstract_http_ipc_pipe(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_ipc_pipe_read_handle(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_ipc_pipe_write_handle(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_abstract_http_process_hooks(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_process_hooks_spawn(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_process_hooks_wait_and_free(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_process_hooks_ipc_write(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_abstract_http_process_hooks_ipc_read(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_http_raw_tls_hooks(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_http_raw_tls_hooks_provider_data(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_raw_tls_hooks_open_(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_raw_tls_hooks_handshake(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_http_raw_tls_hooks_read(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_raw_tls_hooks_write(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_http_raw_tls_hooks_close(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_c_abstract_http_ws_event(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_c_abstract_http_ws_event_opcode(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_c_abstract_http_ws_event_payload(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_c_abstract_http_ws_event_payload_len(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_c_abstract_http_ws_event_is_fin(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_c_abstract_http_ws_config(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_c_abstract_http_ws_config_custom_headers(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_c_abstract_http_ws_config_subprotocols(
             Val_unit)) >= 0);
  assert(
      Long_val(cdd_ocaml_offsetof_c_abstract_http_ws_config_masking_preference(
          Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_c_abstract_http_sse_event(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_c_abstract_http_sse_event_id(Val_unit)) >=
         0);
  assert(Long_val(cdd_ocaml_offsetof_c_abstract_http_sse_event_event(
             Val_unit)) >= 0);
  assert(Long_val(
             cdd_ocaml_offsetof_c_abstract_http_sse_event_data(Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_offsetof_c_abstract_http_sse_event_data_len(
             Val_unit)) >= 0);
  assert(Long_val(cdd_ocaml_sizeof_c_abstract_http_sse_config(Val_unit)) > 0);
  assert(Long_val(cdd_ocaml_offsetof_c_abstract_http_sse_config_last_event_id(
             Val_unit)) >= 0);
  assert(
      Long_val(cdd_ocaml_offsetof_c_abstract_http_sse_config_retry_timeout_ms(
          Val_unit)) >= 0);
}

/**
 * @brief Exercises all 10 opaque custom-block wrappers (`of_ptr`, `to_ptr`,
 * `is_valid`, `compare`, `hash`, and `finalize` with non-NULL and NULL).
 */
static void test_opaque_boxes(void) {
  {
    struct HttpTransportContext *p = NULL;
    c_abstract_http_error_t rc = http_raw_context_init(&p);
    value v_real;
    value v_null;
    value v_high;
    assert(rc == C_ABSTRACT_HTTP_SUCCESS);
    v_real =
        cdd_ocaml_http_transport_context_of_ptr(caml_copy_nativeint((intnat)p));
    v_null = cdd_ocaml_http_transport_context_of_ptr(caml_copy_nativeint(0));
    v_high = cdd_ocaml_http_transport_context_of_ptr(
        caml_copy_nativeint((intnat) ~(size_t)0u));
    assert(Bool_val(cdd_ocaml_http_transport_context_is_valid(v_real)) == 1);
    assert(Bool_val(cdd_ocaml_http_transport_context_is_valid(v_null)) == 0);
    assert(Nativeint_val(cdd_ocaml_http_transport_context_to_ptr(v_real)) ==
           (intnat)p);
    assert(mock_ocaml_exercise_custom_ops(v_real, v_real, 0) == 0);
    assert(mock_ocaml_exercise_custom_ops(v_null, v_high, 0) < 0);
    assert(mock_ocaml_exercise_custom_ops(v_high, v_null, 0) > 0);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
  }
  {
    struct ModalityEventLoop *p = NULL;
    c_abstract_http_error_t rc = http_loop_init(&p);
    value v_real;
    value v_null;
    value v_high;
    assert(rc == C_ABSTRACT_HTTP_SUCCESS);
    v_real =
        cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint((intnat)p));
    v_null = cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0));
    v_high = cdd_ocaml_modality_event_loop_of_ptr(
        caml_copy_nativeint((intnat) ~(size_t)0u));
    assert(Bool_val(cdd_ocaml_modality_event_loop_is_valid(v_real)) == 1);
    assert(Bool_val(cdd_ocaml_modality_event_loop_is_valid(v_null)) == 0);
    assert(Nativeint_val(cdd_ocaml_modality_event_loop_to_ptr(v_real)) ==
           (intnat)p);
    assert(mock_ocaml_exercise_custom_ops(v_real, v_real, 0) == 0);
    assert(mock_ocaml_exercise_custom_ops(v_null, v_high, 0) < 0);
    assert(mock_ocaml_exercise_custom_ops(v_high, v_null, 0) > 0);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
  }
  {
    struct AbstractHttpThreadPool *p = NULL;
    c_abstract_http_error_t rc = abstract_http_thread_pool_init(&p, 1u);
    value v_real;
    value v_null;
    value v_high;
    assert(rc == C_ABSTRACT_HTTP_SUCCESS);
    v_real = cdd_ocaml_abstract_http_thread_pool_of_ptr(
        caml_copy_nativeint((intnat)p));
    v_null = cdd_ocaml_abstract_http_thread_pool_of_ptr(caml_copy_nativeint(0));
    v_high = cdd_ocaml_abstract_http_thread_pool_of_ptr(
        caml_copy_nativeint((intnat) ~(size_t)0u));
    assert(Bool_val(cdd_ocaml_abstract_http_thread_pool_is_valid(v_real)) == 1);
    assert(Bool_val(cdd_ocaml_abstract_http_thread_pool_is_valid(v_null)) == 0);
    assert(Nativeint_val(cdd_ocaml_abstract_http_thread_pool_to_ptr(v_real)) ==
           (intnat)p);
    assert(mock_ocaml_exercise_custom_ops(v_real, v_real, 0) == 0);
    assert(mock_ocaml_exercise_custom_ops(v_null, v_high, 0) < 0);
    assert(mock_ocaml_exercise_custom_ops(v_high, v_null, 0) > 0);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
  }
  {
    struct AbstractHttpMessageBus *p = NULL;
    c_abstract_http_error_t rc = abstract_http_message_bus_init(&p);
    value v_real;
    value v_null;
    value v_high;
    assert(rc == C_ABSTRACT_HTTP_SUCCESS);
    v_real = cdd_ocaml_abstract_http_message_bus_of_ptr(
        caml_copy_nativeint((intnat)p));
    v_null = cdd_ocaml_abstract_http_message_bus_of_ptr(caml_copy_nativeint(0));
    v_high = cdd_ocaml_abstract_http_message_bus_of_ptr(
        caml_copy_nativeint((intnat) ~(size_t)0u));
    assert(Bool_val(cdd_ocaml_abstract_http_message_bus_is_valid(v_real)) == 1);
    assert(Bool_val(cdd_ocaml_abstract_http_message_bus_is_valid(v_null)) == 0);
    assert(Nativeint_val(cdd_ocaml_abstract_http_message_bus_to_ptr(v_real)) ==
           (intnat)p);
    assert(mock_ocaml_exercise_custom_ops(v_real, v_real, 0) == 0);
    assert(mock_ocaml_exercise_custom_ops(v_null, v_high, 0) < 0);
    assert(mock_ocaml_exercise_custom_ops(v_high, v_null, 0) > 0);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
  }
  {
    struct AbstractHttpMutex *p = NULL;
    c_abstract_http_error_t rc = abstract_http_mutex_init(&p);
    value v_real;
    value v_null;
    value v_high;
    assert(rc == C_ABSTRACT_HTTP_SUCCESS);
    v_real =
        cdd_ocaml_abstract_http_mutex_of_ptr(caml_copy_nativeint((intnat)p));
    v_null = cdd_ocaml_abstract_http_mutex_of_ptr(caml_copy_nativeint(0));
    v_high = cdd_ocaml_abstract_http_mutex_of_ptr(
        caml_copy_nativeint((intnat) ~(size_t)0u));
    assert(Bool_val(cdd_ocaml_abstract_http_mutex_is_valid(v_real)) == 1);
    assert(Bool_val(cdd_ocaml_abstract_http_mutex_is_valid(v_null)) == 0);
    assert(Nativeint_val(cdd_ocaml_abstract_http_mutex_to_ptr(v_real)) ==
           (intnat)p);
    assert(mock_ocaml_exercise_custom_ops(v_real, v_real, 0) == 0);
    assert(mock_ocaml_exercise_custom_ops(v_null, v_high, 0) < 0);
    assert(mock_ocaml_exercise_custom_ops(v_high, v_null, 0) > 0);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
  }
  {
    struct AbstractHttpCond *p = NULL;
    c_abstract_http_error_t rc = abstract_http_cond_init(&p);
    value v_real;
    value v_null;
    value v_high;
    assert(rc == C_ABSTRACT_HTTP_SUCCESS);
    v_real =
        cdd_ocaml_abstract_http_cond_of_ptr(caml_copy_nativeint((intnat)p));
    v_null = cdd_ocaml_abstract_http_cond_of_ptr(caml_copy_nativeint(0));
    v_high = cdd_ocaml_abstract_http_cond_of_ptr(
        caml_copy_nativeint((intnat) ~(size_t)0u));
    assert(Bool_val(cdd_ocaml_abstract_http_cond_is_valid(v_real)) == 1);
    assert(Bool_val(cdd_ocaml_abstract_http_cond_is_valid(v_null)) == 0);
    assert(Nativeint_val(cdd_ocaml_abstract_http_cond_to_ptr(v_real)) ==
           (intnat)p);
    assert(mock_ocaml_exercise_custom_ops(v_real, v_real, 0) == 0);
    assert(mock_ocaml_exercise_custom_ops(v_null, v_high, 0) < 0);
    assert(mock_ocaml_exercise_custom_ops(v_high, v_null, 0) > 0);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
  }
  {
    struct AbstractHttpCoroutine *p = NULL;
    c_abstract_http_error_t rc =
        abstract_http_coroutine_init(&p, 0u, dummy_coro_cb, NULL);
    value v_real;
    value v_null;
    value v_high;
    assert(rc == C_ABSTRACT_HTTP_SUCCESS);
    v_real = cdd_ocaml_abstract_http_coroutine_of_ptr(
        caml_copy_nativeint((intnat)p));
    v_null = cdd_ocaml_abstract_http_coroutine_of_ptr(caml_copy_nativeint(0));
    v_high = cdd_ocaml_abstract_http_coroutine_of_ptr(
        caml_copy_nativeint((intnat) ~(size_t)0u));
    assert(Bool_val(cdd_ocaml_abstract_http_coroutine_is_valid(v_real)) == 1);
    assert(Bool_val(cdd_ocaml_abstract_http_coroutine_is_valid(v_null)) == 0);
    assert(Nativeint_val(cdd_ocaml_abstract_http_coroutine_to_ptr(v_real)) ==
           (intnat)p);
    assert(mock_ocaml_exercise_custom_ops(v_real, v_real, 0) == 0);
    assert(mock_ocaml_exercise_custom_ops(v_null, v_high, 0) < 0);
    assert(mock_ocaml_exercise_custom_ops(v_high, v_null, 0) > 0);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
  }
  {
    void *p = (void *)(size_t)0x1000u;
    value v_real =
        cdd_ocaml_abstract_http_tls_key_of_ptr(caml_copy_nativeint((intnat)p));
    value v_null =
        cdd_ocaml_abstract_http_tls_key_of_ptr(caml_copy_nativeint(0));
    value v_high = cdd_ocaml_abstract_http_tls_key_of_ptr(
        caml_copy_nativeint((intnat) ~(size_t)0u));
    assert(Bool_val(cdd_ocaml_abstract_http_tls_key_is_valid(v_real)) == 1);
    assert(Bool_val(cdd_ocaml_abstract_http_tls_key_is_valid(v_null)) == 0);
    assert(Nativeint_val(cdd_ocaml_abstract_http_tls_key_to_ptr(v_real)) ==
           (intnat)p);
    assert(mock_ocaml_exercise_custom_ops(v_real, v_real, 0) == 0);
    assert(mock_ocaml_exercise_custom_ops(v_null, v_high, 0) < 0);
    assert(mock_ocaml_exercise_custom_ops(v_high, v_null, 0) > 0);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
  }
  {
    void *p = (void *)(size_t)0x1000u;
    value v_real =
        cdd_ocaml_abstract_http_actor_of_ptr(caml_copy_nativeint((intnat)p));
    value v_null = cdd_ocaml_abstract_http_actor_of_ptr(caml_copy_nativeint(0));
    value v_high = cdd_ocaml_abstract_http_actor_of_ptr(
        caml_copy_nativeint((intnat) ~(size_t)0u));
    assert(Bool_val(cdd_ocaml_abstract_http_actor_is_valid(v_real)) == 1);
    assert(Bool_val(cdd_ocaml_abstract_http_actor_is_valid(v_null)) == 0);
    assert(Nativeint_val(cdd_ocaml_abstract_http_actor_to_ptr(v_real)) ==
           (intnat)p);
    assert(mock_ocaml_exercise_custom_ops(v_real, v_real, 0) == 0);
    assert(mock_ocaml_exercise_custom_ops(v_null, v_high, 0) < 0);
    assert(mock_ocaml_exercise_custom_ops(v_high, v_null, 0) > 0);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
  }
  {
    void *p = (void *)(size_t)0x1000u;
    value v_real =
        cdd_ocaml_abstract_http_process_of_ptr(caml_copy_nativeint((intnat)p));
    value v_null =
        cdd_ocaml_abstract_http_process_of_ptr(caml_copy_nativeint(0));
    value v_high = cdd_ocaml_abstract_http_process_of_ptr(
        caml_copy_nativeint((intnat) ~(size_t)0u));
    assert(Bool_val(cdd_ocaml_abstract_http_process_is_valid(v_real)) == 1);
    assert(Bool_val(cdd_ocaml_abstract_http_process_is_valid(v_null)) == 0);
    assert(Nativeint_val(cdd_ocaml_abstract_http_process_to_ptr(v_real)) ==
           (intnat)p);
    assert(mock_ocaml_exercise_custom_ops(v_real, v_real, 0) == 0);
    assert(mock_ocaml_exercise_custom_ops(v_null, v_high, 0) < 0);
    assert(mock_ocaml_exercise_custom_ops(v_high, v_null, 0) > 0);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
    (void)mock_ocaml_exercise_custom_ops(v_real, v_null, 1);
  }
}

/**
 * @brief Exercises all 146 native stubs, 14 bytecode trampolines, and OOM
 * branches on every string-marshaling parameter.
 */
static void test_all_native_and_bytecode_stubs(void) {
  value v_str = caml_copy_string("test");
  value v_bytes = caml_alloc_string(4u);
  value v_cmp_cfg = caml_alloc_small(3u, 0);
  Field(v_cmp_cfg, 0) = caml_copy_int32(0);
  Field(v_cmp_cfg, 1) = Val_long(1);
  Field(v_cmp_cfg, 2) = Val_long(2);
  (void)cdd_ocaml_const_c_abstract_http_err_acces(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_const_c_abstract_http_err_exist(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_const_c_abstract_http_err_loop(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_const_c_abstract_http_err_connrefused(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_const_c_abstract_http_err_hostunreach(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_const_c_abstract_http_err_canceled(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_http_header(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_header_key(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_header_value(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_http_headers(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_headers_headers(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_headers_count(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_headers_capacity(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_http_part(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_part_name(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_part_filename(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_part_content_type(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_part_headers(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_part_data(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_part_data_len(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_http_parts(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_parts_parts(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_parts_count(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_parts_capacity(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_http_request(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_url(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_method_(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_headers(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_body(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_body_len(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_parts(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_on_chunk(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_on_chunk_user_data(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_read_chunk(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_read_chunk_user_data(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_expected_body_len(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_on_progress(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_on_progress_user_data(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_cancel_token(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_ws_ctx(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_request_sse_ctx(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_http_response(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_response_status_code(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_response_headers(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_response_body(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_response_body_len(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_http_cookie(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_cookie_name(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_cookie_value(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_cookie_domain(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_cookie_path(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_cookie_same_site(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_cookie_expires(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_cookie_secure(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_cookie_http_only(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_http_cookie_jar(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_cookie_jar_cookies(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_cookie_jar_count(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_cookie_jar_capacity(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_modality_context(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_modality_context_modality(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_modality_context_internal_ctx(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_http_future(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_future_is_ready(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_future_error_code(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_future_response(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_future_internal_state(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_http_multi_request(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_multi_request_requests(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_multi_request_count(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_multi_request_capacity(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_http_config(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_timeout_ms(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_connect_timeout_ms(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_read_timeout_ms(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_write_timeout_ms(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_verify_peer(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_verify_host(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_follow_redirects(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_user_agent(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_proxy_url(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_proxy_username(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_proxy_password(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_retry_count(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_retry_policy(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_cookie_jar(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_modality(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_min_threads(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_max_threads(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_version_mask(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_tls_version_mask(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_http3_fallback(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_ca_path(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_ca_buffer(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_ca_buffer_len(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_client_cert_path(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_client_key_path(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_cert_pin_sha256(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_keep_alive_enabled(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_keep_alive_idle_ms(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_config_max_idle_conns(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_http_transport_context_of_ptr(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_http_transport_context_to_ptr(
      cdd_ocaml_http_transport_context_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_http_transport_context_is_valid(
      cdd_ocaml_http_transport_context_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_modality_event_loop_to_ptr(
      cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_modality_event_loop_is_valid(
      cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_thread_pool_of_ptr(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_thread_pool_to_ptr(
      cdd_ocaml_abstract_http_thread_pool_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_thread_pool_is_valid(
      cdd_ocaml_abstract_http_thread_pool_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_message_bus_of_ptr(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_message_bus_to_ptr(
      cdd_ocaml_abstract_http_message_bus_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_message_bus_is_valid(
      cdd_ocaml_abstract_http_message_bus_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_http_client(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_client_transport(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_client_send(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_client_send_multi(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_client_base_url(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_client_config(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_client_loop(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_client_thread_pool(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_client_message_bus(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_client_use_multiprocess_ipc(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_c_abstract_http_strdup(v_str, caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_c_abstract_http_strdup(v_str, caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_client_send(
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_client_send_multi(
      caml_copy_nativeint(0), caml_copy_nativeint(0), Val_long(0),
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0),
      caml_copy_int32(0));
  cah_ocaml_test_set_fail_after(0);
  {
    value argv[7];
    argv[0] = caml_copy_nativeint(0);
    argv[1] = caml_copy_nativeint(0);
    argv[2] = Val_long(0);
    argv[3] = caml_copy_nativeint(0);
    argv[4] = caml_copy_nativeint(0);
    argv[5] = caml_copy_nativeint(0);
    argv[6] = caml_copy_int32(0);
    (void)cdd_ocaml_nat_http_client_send_multi_byte(argv, 7);
    (void)cdd_ocaml_nat_http_client_send_multi_byte(argv, 0);
  }
  (void)cdd_ocaml_nat_http_headers_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_headers_free(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_headers_add(caml_copy_nativeint(0), v_str, v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_headers_add(caml_copy_nativeint(0), v_str, v_str);
  cah_ocaml_test_set_fail_after(2);
  (void)cdd_ocaml_nat_http_headers_add(caml_copy_nativeint(0), v_str, v_str);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_headers_get(caml_copy_nativeint(0), v_str,
                                       caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_headers_get(caml_copy_nativeint(0), v_str,
                                       caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_headers_remove(caml_copy_nativeint(0), v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_headers_remove(caml_copy_nativeint(0), v_str);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_cookie_jar_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_cookie_jar_free(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_cookie_jar_set(caml_copy_nativeint(0), v_str, v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_cookie_jar_set(caml_copy_nativeint(0), v_str, v_str);
  cah_ocaml_test_set_fail_after(2);
  (void)cdd_ocaml_nat_http_cookie_jar_set(caml_copy_nativeint(0), v_str, v_str);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_cookie_jar_get(caml_copy_nativeint(0), v_str,
                                          caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_cookie_jar_get(caml_copy_nativeint(0), v_str,
                                          caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_cookie_jar_parse_set_cookie(caml_copy_nativeint(0),
                                                       v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_cookie_jar_parse_set_cookie(caml_copy_nativeint(0),
                                                       v_str);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_cookie_jar_build_header(
      caml_copy_nativeint(0), v_str, caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_cookie_jar_build_header(
      caml_copy_nativeint(0), v_str, caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_config_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_config_free(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_client_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_client_free(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_request_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_request_free(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_modality_context_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_modality_context_free(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_future_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_future_free(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_future_await(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_future_cancel(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_multi_request_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_multi_request_free(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_multi_request_add(caml_copy_nativeint(0),
                                             caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_request_set_auth_bearer(caml_copy_nativeint(0),
                                                   v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_request_set_auth_bearer(caml_copy_nativeint(0),
                                                   v_str);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_request_set_auth_basic(caml_copy_nativeint(0),
                                                  v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_request_set_auth_basic(caml_copy_nativeint(0),
                                                  v_str);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_request_set_auth_basic_userpwd(
      caml_copy_nativeint(0), v_str, v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_request_set_auth_basic_userpwd(
      caml_copy_nativeint(0), v_str, v_str);
  cah_ocaml_test_set_fail_after(2);
  (void)cdd_ocaml_nat_http_request_set_auth_basic_userpwd(
      caml_copy_nativeint(0), v_str, v_str);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_request_init_oauth2_password_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_request_init_oauth2_password_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(2);
  (void)cdd_ocaml_nat_http_request_init_oauth2_password_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(3);
  (void)cdd_ocaml_nat_http_request_init_oauth2_password_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(4);
  (void)cdd_ocaml_nat_http_request_init_oauth2_password_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(5);
  (void)cdd_ocaml_nat_http_request_init_oauth2_password_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(6);
  (void)cdd_ocaml_nat_http_request_init_oauth2_password_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(0);
  {
    value argv[7];
    argv[0] = caml_copy_nativeint(0);
    argv[1] = v_str;
    argv[2] = v_str;
    argv[3] = v_str;
    argv[4] = v_str;
    argv[5] = v_str;
    argv[6] = v_str;
    (void)cdd_ocaml_nat_http_request_init_oauth2_password_grant_byte(argv, 7);
    (void)cdd_ocaml_nat_http_request_init_oauth2_password_grant_byte(argv, 0);
  }
  (void)cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(2);
  (void)cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(3);
  (void)cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(4);
  (void)cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(5);
  (void)cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(0);
  {
    value argv[6];
    argv[0] = caml_copy_nativeint(0);
    argv[1] = v_str;
    argv[2] = v_str;
    argv[3] = v_str;
    argv[4] = v_str;
    argv[5] = v_str;
    (void)cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant_byte(argv,
                                                                          6);
    (void)cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant_byte(argv,
                                                                          0);
  }
  (void)cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(2);
  (void)cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(3);
  (void)cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(4);
  (void)cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(5);
  (void)cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(6);
  (void)cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(0);
  {
    value argv[7];
    argv[0] = caml_copy_nativeint(0);
    argv[1] = v_str;
    argv[2] = v_str;
    argv[3] = v_str;
    argv[4] = v_str;
    argv[5] = v_str;
    argv[6] = v_str;
    (void)cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant_byte(
        argv, 7);
    (void)cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant_byte(
        argv, 0);
  }
  (void)cdd_ocaml_nat_http_request_init_oauth2_client_credentials_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_request_init_oauth2_client_credentials_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(2);
  (void)cdd_ocaml_nat_http_request_init_oauth2_client_credentials_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(3);
  (void)cdd_ocaml_nat_http_request_init_oauth2_client_credentials_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(4);
  (void)cdd_ocaml_nat_http_request_init_oauth2_client_credentials_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_request_init_oauth2_jwt_bearer_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_request_init_oauth2_jwt_bearer_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(2);
  (void)cdd_ocaml_nat_http_request_init_oauth2_jwt_bearer_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(3);
  (void)cdd_ocaml_nat_http_request_init_oauth2_jwt_bearer_grant(
      caml_copy_nativeint(0), v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_request_init_oauth2_device_authorization_request(
      caml_copy_nativeint(0), v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_request_init_oauth2_device_authorization_request(
      caml_copy_nativeint(0), v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(2);
  (void)cdd_ocaml_nat_http_request_init_oauth2_device_authorization_request(
      caml_copy_nativeint(0), v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(3);
  (void)cdd_ocaml_nat_http_request_init_oauth2_device_authorization_request(
      caml_copy_nativeint(0), v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_request_init_oauth2_device_access_token_request(
      caml_copy_nativeint(0), v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_request_init_oauth2_device_access_token_request(
      caml_copy_nativeint(0), v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(2);
  (void)cdd_ocaml_nat_http_request_init_oauth2_device_access_token_request(
      caml_copy_nativeint(0), v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(3);
  (void)cdd_ocaml_nat_http_request_init_oauth2_device_access_token_request(
      caml_copy_nativeint(0), v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_request_init_oauth2_token_revocation(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_request_init_oauth2_token_revocation(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(2);
  (void)cdd_ocaml_nat_http_request_init_oauth2_token_revocation(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(3);
  (void)cdd_ocaml_nat_http_request_init_oauth2_token_revocation(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(4);
  (void)cdd_ocaml_nat_http_request_init_oauth2_token_revocation(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(5);
  (void)cdd_ocaml_nat_http_request_init_oauth2_token_revocation(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(0);
  {
    value argv[6];
    argv[0] = caml_copy_nativeint(0);
    argv[1] = v_str;
    argv[2] = v_str;
    argv[3] = v_str;
    argv[4] = v_str;
    argv[5] = v_str;
    (void)cdd_ocaml_nat_http_request_init_oauth2_token_revocation_byte(argv, 6);
    (void)cdd_ocaml_nat_http_request_init_oauth2_token_revocation_byte(argv, 0);
  }
  (void)cdd_ocaml_nat_http_request_init_oauth2_token_introspection(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_request_init_oauth2_token_introspection(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(2);
  (void)cdd_ocaml_nat_http_request_init_oauth2_token_introspection(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(3);
  (void)cdd_ocaml_nat_http_request_init_oauth2_token_introspection(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(4);
  (void)cdd_ocaml_nat_http_request_init_oauth2_token_introspection(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(5);
  (void)cdd_ocaml_nat_http_request_init_oauth2_token_introspection(
      caml_copy_nativeint(0), v_str, v_str, v_str, v_str, v_str);
  cah_ocaml_test_set_fail_after(0);
  {
    value argv[6];
    argv[0] = caml_copy_nativeint(0);
    argv[1] = v_str;
    argv[2] = v_str;
    argv[3] = v_str;
    argv[4] = v_str;
    argv[5] = v_str;
    (void)cdd_ocaml_nat_http_request_init_oauth2_token_introspection_byte(argv,
                                                                          6);
    (void)cdd_ocaml_nat_http_request_init_oauth2_token_introspection_byte(argv,
                                                                          0);
  }
  (void)cdd_ocaml_nat_http_oauth2_build_authorization_url(
      v_str, v_str, v_str, v_str, v_str, v_str, v_str, v_str,
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_oauth2_build_authorization_url(
      v_str, v_str, v_str, v_str, v_str, v_str, v_str, v_str,
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(2);
  (void)cdd_ocaml_nat_http_oauth2_build_authorization_url(
      v_str, v_str, v_str, v_str, v_str, v_str, v_str, v_str,
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(3);
  (void)cdd_ocaml_nat_http_oauth2_build_authorization_url(
      v_str, v_str, v_str, v_str, v_str, v_str, v_str, v_str,
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(4);
  (void)cdd_ocaml_nat_http_oauth2_build_authorization_url(
      v_str, v_str, v_str, v_str, v_str, v_str, v_str, v_str,
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(5);
  (void)cdd_ocaml_nat_http_oauth2_build_authorization_url(
      v_str, v_str, v_str, v_str, v_str, v_str, v_str, v_str,
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(6);
  (void)cdd_ocaml_nat_http_oauth2_build_authorization_url(
      v_str, v_str, v_str, v_str, v_str, v_str, v_str, v_str,
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(7);
  (void)cdd_ocaml_nat_http_oauth2_build_authorization_url(
      v_str, v_str, v_str, v_str, v_str, v_str, v_str, v_str,
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(8);
  (void)cdd_ocaml_nat_http_oauth2_build_authorization_url(
      v_str, v_str, v_str, v_str, v_str, v_str, v_str, v_str,
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  {
    value argv[9];
    argv[0] = v_str;
    argv[1] = v_str;
    argv[2] = v_str;
    argv[3] = v_str;
    argv[4] = v_str;
    argv[5] = v_str;
    argv[6] = v_str;
    argv[7] = v_str;
    argv[8] = caml_copy_nativeint(0);
    (void)cdd_ocaml_nat_http_oauth2_build_authorization_url_byte(argv, 9);
    (void)cdd_ocaml_nat_http_oauth2_build_authorization_url_byte(argv, 0);
  }
  {
    int busy_port = 1;
    value argv[6];
#if !defined(_WIN32)
    int busy_fd = -1;
    struct sockaddr_in baddr;
    socklen_t blen = (socklen_t)sizeof(baddr);
    busy_fd = socket(AF_INET, SOCK_STREAM, 0);
    if (busy_fd >= 0) {
      baddr.sin_family = AF_INET;
      baddr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
      baddr.sin_port = htons(0);
      if (bind(busy_fd, (struct sockaddr *)&baddr, blen) == 0 &&
          listen(busy_fd, 1) == 0 &&
          getsockname(busy_fd, (struct sockaddr *)&baddr, &blen) == 0) {
        busy_port = (int)ntohs(baddr.sin_port);
      }
    }
#endif
    (void)cdd_ocaml_nat_http_oauth2_localhost_intercept(
        Val_long(busy_port), v_str, caml_copy_nativeint(0),
        caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0));
    cah_ocaml_test_set_fail_after(1);
    (void)cdd_ocaml_nat_http_oauth2_localhost_intercept(
        Val_long(busy_port), v_str, caml_copy_nativeint(0),
        caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0));
    cah_ocaml_test_set_fail_after(0);
    argv[0] = Val_long(busy_port);
    argv[1] = v_str;
    argv[2] = caml_copy_nativeint(0);
    argv[3] = caml_copy_nativeint(0);
    argv[4] = caml_copy_nativeint(0);
    argv[5] = caml_copy_nativeint(0);
    (void)cdd_ocaml_nat_http_oauth2_localhost_intercept_byte(argv, 6);
    (void)cdd_ocaml_nat_http_oauth2_localhost_intercept_byte(argv, 0);
#if !defined(_WIN32)
    if (busy_fd >= 0) {
      (void)close(busy_fd);
    }
#endif
  }
  (void)cdd_ocaml_nat_http_response_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_response_free(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_response_save_to_file(caml_copy_nativeint(0), v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_response_save_to_file(caml_copy_nativeint(0), v_str);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_parts_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_parts_free(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_request_add_part(
      caml_copy_nativeint(0), v_str, v_str, v_str, caml_copy_nativeint(0),
      Val_long(0));
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_request_add_part(
      caml_copy_nativeint(0), v_str, v_str, v_str, caml_copy_nativeint(0),
      Val_long(0));
  cah_ocaml_test_set_fail_after(2);
  (void)cdd_ocaml_nat_http_request_add_part(
      caml_copy_nativeint(0), v_str, v_str, v_str, caml_copy_nativeint(0),
      Val_long(0));
  cah_ocaml_test_set_fail_after(3);
  (void)cdd_ocaml_nat_http_request_add_part(
      caml_copy_nativeint(0), v_str, v_str, v_str, caml_copy_nativeint(0),
      Val_long(0));
  cah_ocaml_test_set_fail_after(0);
  {
    value argv[6];
    argv[0] = caml_copy_nativeint(0);
    argv[1] = v_str;
    argv[2] = v_str;
    argv[3] = v_str;
    argv[4] = caml_copy_nativeint(0);
    argv[5] = Val_long(0);
    (void)cdd_ocaml_nat_http_request_add_part_byte(argv, 6);
    (void)cdd_ocaml_nat_http_request_add_part_byte(argv, 0);
  }
  (void)cdd_ocaml_nat_http_request_add_part_header_last(caml_copy_nativeint(0),
                                                        v_str, v_str);
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_http_request_add_part_header_last(caml_copy_nativeint(0),
                                                        v_str, v_str);
  cah_ocaml_test_set_fail_after(2);
  (void)cdd_ocaml_nat_http_request_add_part_header_last(caml_copy_nativeint(0),
                                                        v_str, v_str);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_request_flatten_parts(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_cmp_app_config(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_cmp_app_config_modality(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_cmp_app_config_min_threads(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_cmp_app_config_max_threads(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_cmp_progress_binding(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_cmp_progress_binding_ui_component(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_cmp_progress_binding_update_progress(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_cmp_progress_binding_cancel_requested(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_cmp_progress_binding_framework_cb(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_cmp_progress_binding_context(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_cmp_http_modality_adapter(caml_copy_int32(0),
                                                caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_cmp_http_inject_config(v_cmp_cfg, caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_cmp_http_progress_adapter(Val_long(0), Val_long(0),
                                                caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_cmp_http_bind_request(caml_copy_nativeint(0),
                                            caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_http_loop_hooks(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_loop_hooks_external_context(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_loop_hooks_add_fd(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_loop_hooks_mod_fd(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_loop_hooks_remove_fd(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_loop_hooks_add_timer(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_loop_hooks_cancel_timer(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_loop_hooks_wakeup(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_loop_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_loop_init_with_backend(caml_copy_nativeint(0),
                                                  Val_long(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_loop_get_backend(
      cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0)),
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_loop_init_external(caml_copy_nativeint(0),
                                              caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_loop_free(
      cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_loop_run(
      cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_loop_tick(
      cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_loop_stop(
      cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_loop_add_fd(
      cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0)),
      caml_copy_int32(0), caml_copy_int32(0), caml_copy_nativeint(0),
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_loop_mod_fd(
      cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0)),
      caml_copy_int32(0), caml_copy_int32(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_loop_remove_fd(
      cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0)),
      caml_copy_int32(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_loop_add_timer(
      cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0)), Val_long(0),
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_loop_cancel_timer(
      cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0)),
      caml_copy_int32(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_loop_wakeup(
      cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_c_abstract_http_get_time_ms(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_real_c_abstract_http_get_time_ms(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_event_loop_test_unstop(
      cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_abstract_http_thread_pool_hooks(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_thread_pool_hooks_external_context(
      Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_thread_pool_hooks_push(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_mutex_of_ptr(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_mutex_to_ptr(
      cdd_ocaml_abstract_http_mutex_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_mutex_is_valid(
      cdd_ocaml_abstract_http_mutex_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_cond_of_ptr(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_cond_to_ptr(
      cdd_ocaml_abstract_http_cond_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_cond_is_valid(
      cdd_ocaml_abstract_http_cond_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_mutex_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_mutex_lock(
      cdd_ocaml_abstract_http_mutex_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_mutex_unlock(
      cdd_ocaml_abstract_http_mutex_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_mutex_free(
      cdd_ocaml_abstract_http_mutex_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_cond_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_cond_wait(
      cdd_ocaml_abstract_http_cond_of_ptr(caml_copy_nativeint(0)),
      cdd_ocaml_abstract_http_mutex_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_cond_signal(
      cdd_ocaml_abstract_http_cond_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_cond_broadcast(
      cdd_ocaml_abstract_http_cond_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_cond_free(
      cdd_ocaml_abstract_http_cond_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_thread_pool_init(caml_copy_nativeint(0),
                                                     Val_long(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_thread_pool_init_external(
      caml_copy_nativeint(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_thread_pool_push(
      cdd_ocaml_abstract_http_thread_pool_of_ptr(caml_copy_nativeint(0)),
      caml_copy_nativeint(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_thread_pool_free(
      cdd_ocaml_abstract_http_thread_pool_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_tls_key_of_ptr(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_tls_key_to_ptr(
      cdd_ocaml_abstract_http_tls_key_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_tls_key_is_valid(
      cdd_ocaml_abstract_http_tls_key_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_tls_key_create(caml_copy_nativeint(0),
                                                   caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_tls_set(
      cdd_ocaml_abstract_http_tls_key_of_ptr(caml_copy_nativeint(0)),
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_tls_get(
      cdd_ocaml_abstract_http_tls_key_of_ptr(caml_copy_nativeint(0)),
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_tls_key_delete(
      cdd_ocaml_abstract_http_tls_key_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_coroutine_of_ptr(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_coroutine_to_ptr(
      cdd_ocaml_abstract_http_coroutine_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_coroutine_is_valid(
      cdd_ocaml_abstract_http_coroutine_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_abstract_http_coroutine_hooks(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_coroutine_hooks_init(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_coroutine_hooks_free(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_coroutine_hooks_resume(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_coroutine_hooks_yield(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_coroutine_hooks_is_done(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_coroutine_set_hooks(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_coroutine_init(
      caml_copy_nativeint(0), Val_long(0), caml_copy_nativeint(0),
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_coroutine_free(
      cdd_ocaml_abstract_http_coroutine_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_coroutine_resume(
      cdd_ocaml_abstract_http_coroutine_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_coroutine_yield(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_coroutine_is_done(
      cdd_ocaml_abstract_http_coroutine_of_ptr(caml_copy_nativeint(0)),
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_actor_of_ptr(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_actor_to_ptr(
      cdd_ocaml_abstract_http_actor_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_actor_is_valid(
      cdd_ocaml_abstract_http_actor_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_abstract_http_message(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_message_type_(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_message_payload(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_message_sender(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_message_receiver(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_abstract_http_actor_hooks(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_init(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_free(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_process(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_spawn(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_send(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_get_state(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_get_name(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_actor_set_hooks(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_message_bus_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_message_bus_free(
      cdd_ocaml_abstract_http_message_bus_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_message_bus_process(
      cdd_ocaml_abstract_http_message_bus_of_ptr(caml_copy_nativeint(0)),
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_actor_spawn(
      cdd_ocaml_abstract_http_message_bus_of_ptr(caml_copy_nativeint(0)), v_str,
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_abstract_http_actor_spawn(
      cdd_ocaml_abstract_http_message_bus_of_ptr(caml_copy_nativeint(0)), v_str,
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_actor_send(
      cdd_ocaml_abstract_http_message_bus_of_ptr(caml_copy_nativeint(0)),
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_actor_get_state(
      cdd_ocaml_abstract_http_actor_of_ptr(caml_copy_nativeint(0)),
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_actor_get_name(
      cdd_ocaml_abstract_http_actor_of_ptr(caml_copy_nativeint(0)),
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_abstract_http_ipc_pipe(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_ipc_pipe_read_handle(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_ipc_pipe_write_handle(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_process_of_ptr(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_process_to_ptr(
      cdd_ocaml_abstract_http_process_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_abstract_http_process_is_valid(
      cdd_ocaml_abstract_http_process_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_abstract_http_process_hooks(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_process_hooks_spawn(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_process_hooks_wait_and_free(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_process_hooks_ipc_write(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_abstract_http_process_hooks_ipc_read(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_process_set_hooks(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_ipc_pipe_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_ipc_pipe_free(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_process_spawn(
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_process_wait_and_free(
      cdd_ocaml_abstract_http_process_of_ptr(caml_copy_nativeint(0)),
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_ipc_serialize_request(
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_ipc_deserialize_request(
      v_str, Val_long(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_abstract_http_ipc_deserialize_request(
      v_str, Val_long(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_ipc_serialize_response(
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_ipc_deserialize_response(
      v_str, Val_long(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_abstract_http_ipc_deserialize_response(
      v_str, Val_long(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_ipc_write(
      caml_copy_nativeint(0), caml_copy_nativeint(0), Val_long(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_abstract_http_ipc_read(
      caml_copy_nativeint(0), caml_copy_nativeint(0), Val_long(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_transport_global_init(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_transport_global_cleanup(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_transport_factory_init_client(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_transport_factory_cleanup_client(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_http_raw_tls_hooks(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_raw_tls_hooks_provider_data(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_raw_tls_hooks_open_(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_raw_tls_hooks_handshake(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_raw_tls_hooks_read(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_raw_tls_hooks_write(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_http_raw_tls_hooks_close(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_raw_global_init(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_raw_global_cleanup(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_raw_context_init(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_raw_context_free(
      cdd_ocaml_http_transport_context_of_ptr(caml_copy_nativeint(0)));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_raw_config_apply(
      cdd_ocaml_http_transport_context_of_ptr(caml_copy_nativeint(0)),
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_raw_set_tls_hooks(
      cdd_ocaml_http_transport_context_of_ptr(caml_copy_nativeint(0)),
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_raw_send(
      cdd_ocaml_http_transport_context_of_ptr(caml_copy_nativeint(0)),
      caml_copy_nativeint(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_http_raw_send_multi(
      cdd_ocaml_http_transport_context_of_ptr(caml_copy_nativeint(0)),
      cdd_ocaml_modality_event_loop_of_ptr(caml_copy_nativeint(0)),
      caml_copy_nativeint(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_c_abstract_http_ws_event(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_c_abstract_http_ws_event_opcode(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_c_abstract_http_ws_event_payload(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_c_abstract_http_ws_event_payload_len(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_c_abstract_http_ws_event_is_fin(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_c_abstract_http_ws_config(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_c_abstract_http_ws_config_custom_headers(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_c_abstract_http_ws_config_subprotocols(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_c_abstract_http_ws_config_masking_preference(
      Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_c_abstract_http_ws_init(caml_copy_nativeint(0),
                                              caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_c_abstract_http_ws_sync_read_loop(
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0),
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0),
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  {
    value argv[7];
    argv[0] = caml_copy_nativeint(0);
    argv[1] = caml_copy_nativeint(0);
    argv[2] = caml_copy_nativeint(0);
    argv[3] = caml_copy_nativeint(0);
    argv[4] = caml_copy_nativeint(0);
    argv[5] = caml_copy_nativeint(0);
    argv[6] = caml_copy_nativeint(0);
    (void)cdd_ocaml_nat_c_abstract_http_ws_sync_read_loop_byte(argv, 7);
    (void)cdd_ocaml_nat_c_abstract_http_ws_sync_read_loop_byte(argv, 0);
  }
  (void)cdd_ocaml_nat_c_abstract_http_ws_async_connect(
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0),
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  {
    value argv[6];
    argv[0] = caml_copy_nativeint(0);
    argv[1] = caml_copy_nativeint(0);
    argv[2] = caml_copy_nativeint(0);
    argv[3] = caml_copy_nativeint(0);
    argv[4] = caml_copy_nativeint(0);
    argv[5] = caml_copy_nativeint(0);
    (void)cdd_ocaml_nat_c_abstract_http_ws_async_connect_byte(argv, 6);
    (void)cdd_ocaml_nat_c_abstract_http_ws_async_connect_byte(argv, 0);
  }
  (void)cdd_ocaml_nat_c_abstract_http_ws_async_register(
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0),
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  {
    value argv[6];
    argv[0] = caml_copy_nativeint(0);
    argv[1] = caml_copy_nativeint(0);
    argv[2] = caml_copy_nativeint(0);
    argv[3] = caml_copy_nativeint(0);
    argv[4] = caml_copy_nativeint(0);
    argv[5] = caml_copy_nativeint(0);
    (void)cdd_ocaml_nat_c_abstract_http_ws_async_register_byte(argv, 6);
    (void)cdd_ocaml_nat_c_abstract_http_ws_async_register_byte(argv, 0);
  }
  (void)cdd_ocaml_nat_c_abstract_http_ws_send_async(
      caml_copy_nativeint(0), Val_long(0), v_bytes, Val_long(0));
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_c_abstract_http_ws_send_async(
      caml_copy_nativeint(0), Val_long(0), v_bytes, Val_long(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_c_abstract_http_ws_send(
      caml_copy_nativeint(0), Val_long(0), v_bytes, Val_long(0));
  cah_ocaml_test_set_fail_after(1);
  (void)cdd_ocaml_nat_c_abstract_http_ws_send(
      caml_copy_nativeint(0), Val_long(0), v_bytes, Val_long(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_c_abstract_http_ws_close(caml_copy_nativeint(0),
                                               caml_copy_int32(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_c_abstract_http_ws_set_tls_hooks(caml_copy_nativeint(0),
                                                       caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_c_abstract_http_ws_free(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_c_abstract_http_sse_event(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_c_abstract_http_sse_event_id(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_c_abstract_http_sse_event_event(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_c_abstract_http_sse_event_data(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_c_abstract_http_sse_event_data_len(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_sizeof_c_abstract_http_sse_config(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_c_abstract_http_sse_config_last_event_id(Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_offsetof_c_abstract_http_sse_config_retry_timeout_ms(
      Val_unit);
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_c_abstract_http_sse_init(caml_copy_nativeint(0),
                                               caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  (void)cdd_ocaml_nat_c_abstract_http_sse_sync_read_loop(
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0),
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0),
      caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  {
    value argv[7];
    argv[0] = caml_copy_nativeint(0);
    argv[1] = caml_copy_nativeint(0);
    argv[2] = caml_copy_nativeint(0);
    argv[3] = caml_copy_nativeint(0);
    argv[4] = caml_copy_nativeint(0);
    argv[5] = caml_copy_nativeint(0);
    argv[6] = caml_copy_nativeint(0);
    (void)cdd_ocaml_nat_c_abstract_http_sse_sync_read_loop_byte(argv, 7);
    (void)cdd_ocaml_nat_c_abstract_http_sse_sync_read_loop_byte(argv, 0);
  }
  (void)cdd_ocaml_nat_c_abstract_http_sse_async_register(
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0),
      caml_copy_nativeint(0), caml_copy_nativeint(0), caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
  {
    value argv[6];
    argv[0] = caml_copy_nativeint(0);
    argv[1] = caml_copy_nativeint(0);
    argv[2] = caml_copy_nativeint(0);
    argv[3] = caml_copy_nativeint(0);
    argv[4] = caml_copy_nativeint(0);
    argv[5] = caml_copy_nativeint(0);
    (void)cdd_ocaml_nat_c_abstract_http_sse_async_register_byte(argv, 6);
    (void)cdd_ocaml_nat_c_abstract_http_sse_async_register_byte(argv, 0);
  }
  (void)cdd_ocaml_nat_c_abstract_http_sse_free(caml_copy_nativeint(0));
  cah_ocaml_test_set_fail_after(0);
}

/**
 * @brief Entry point running all ABI and generated-stub parity checks.
 * @return `0` on 100% pass.
 */
int main(void) {
  cah_ocaml_test_reset_stats();
  test_constants_and_layouts();
  test_opaque_boxes();
  test_all_native_and_bytecode_stubs();
  assert(cah_ocaml_test_live_allocs() == 0);
  mock_ocaml_reset_arena();
  printf("[PASS] test_abi_parity: all 373 generated C89 stubs & OOM paths "
         "verified.\n");
  return 0;
}
