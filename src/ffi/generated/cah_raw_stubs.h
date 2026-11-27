/**
 * @file cah_raw_stubs.h
 * @brief Auto-generated OCaml 5.5 C89 stub declarations for cah.
 */
#ifndef CDD_OCAML_CAH_RAW_STUBS_H
/** @brief Header include guard. */
#define CDD_OCAML_CAH_RAW_STUBS_H

#if defined(CDD_OCAML_STUB_STANDALONE)
#include "mock_ocaml_runtime.h"
#else
#if !defined(__cplusplus) &&                                                   \
    (!defined(__STDC_VERSION__) || __STDC_VERSION__ < 199901L) &&              \
    !defined(inline)
#if defined(_MSC_VER)
/** @brief C89 inline shim. */
#define inline __inline
#elif defined(__GNUC__) || defined(__clang__)
/** @brief C89 inline shim. */
#define inline __inline__
#else
/** @brief C89 inline shim. */
#define inline
#endif
#endif
#ifndef CAML_NAME_SPACE
/** @brief Restrict OCaml headers to prefixed namespace. */
#define CAML_NAME_SPACE
#endif
#include <caml/mlvalues.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

/**
 * @brief Returns host compile-time value of `C_ABSTRACT_HTTP_ERR_ACCES`.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml integer.
 */
value cdd_ocaml_const_c_abstract_http_err_acces(value _unit);

/**
 * @brief Returns host compile-time value of `C_ABSTRACT_HTTP_ERR_EXIST`.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml integer.
 */
value cdd_ocaml_const_c_abstract_http_err_exist(value _unit);

/**
 * @brief Returns host compile-time value of `C_ABSTRACT_HTTP_ERR_LOOP`.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml integer.
 */
value cdd_ocaml_const_c_abstract_http_err_loop(value _unit);

/**
 * @brief Returns host compile-time value of `C_ABSTRACT_HTTP_ERR_CONNREFUSED`.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml integer.
 */
value cdd_ocaml_const_c_abstract_http_err_connrefused(value _unit);

/**
 * @brief Returns host compile-time value of `C_ABSTRACT_HTTP_ERR_HOSTUNREACH`.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml integer.
 */
value cdd_ocaml_const_c_abstract_http_err_hostunreach(value _unit);

/**
 * @brief Returns host compile-time value of `C_ABSTRACT_HTTP_ERR_CANCELED`.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml integer.
 */
value cdd_ocaml_const_c_abstract_http_err_canceled(value _unit);

/**
 * @brief Returns `sizeof(struct HttpHeader)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_http_header(value _unit);

/**
 * @brief Returns `offsetof(struct HttpHeader, key)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_header_key(value _unit);

/**
 * @brief Returns `offsetof(struct HttpHeader, value)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_header_value(value _unit);

/**
 * @brief Returns `sizeof(struct HttpHeaders)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_http_headers(value _unit);

/**
 * @brief Returns `offsetof(struct HttpHeaders, headers)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_headers_headers(value _unit);

/**
 * @brief Returns `offsetof(struct HttpHeaders, count)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_headers_count(value _unit);

/**
 * @brief Returns `offsetof(struct HttpHeaders, capacity)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_headers_capacity(value _unit);

/**
 * @brief Returns `sizeof(struct HttpPart)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_http_part(value _unit);

/**
 * @brief Returns `offsetof(struct HttpPart, name)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_part_name(value _unit);

/**
 * @brief Returns `offsetof(struct HttpPart, filename)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_part_filename(value _unit);

/**
 * @brief Returns `offsetof(struct HttpPart, content_type)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_part_content_type(value _unit);

/**
 * @brief Returns `offsetof(struct HttpPart, headers)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_part_headers(value _unit);

/**
 * @brief Returns `offsetof(struct HttpPart, data)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_part_data(value _unit);

/**
 * @brief Returns `offsetof(struct HttpPart, data_len)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_part_data_len(value _unit);

/**
 * @brief Returns `sizeof(struct HttpParts)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_http_parts(value _unit);

/**
 * @brief Returns `offsetof(struct HttpParts, parts)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_parts_parts(value _unit);

/**
 * @brief Returns `offsetof(struct HttpParts, count)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_parts_count(value _unit);

/**
 * @brief Returns `offsetof(struct HttpParts, capacity)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_parts_capacity(value _unit);

/**
 * @brief Returns `sizeof(struct HttpRequest)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_http_request(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, url)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_url(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, method)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_method_(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, headers)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_headers(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, body)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_body(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, body_len)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_body_len(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, parts)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_parts(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, on_chunk)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_on_chunk(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, on_chunk_user_data)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_on_chunk_user_data(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, read_chunk)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_read_chunk(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, read_chunk_user_data)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_read_chunk_user_data(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, expected_body_len)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_expected_body_len(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, on_progress)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_on_progress(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, on_progress_user_data)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_on_progress_user_data(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, cancel_token)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_cancel_token(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, ws_ctx)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_ws_ctx(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRequest, sse_ctx)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_request_sse_ctx(value _unit);

/**
 * @brief Returns `sizeof(struct HttpResponse)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_http_response(value _unit);

/**
 * @brief Returns `offsetof(struct HttpResponse, status_code)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_response_status_code(value _unit);

/**
 * @brief Returns `offsetof(struct HttpResponse, headers)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_response_headers(value _unit);

/**
 * @brief Returns `offsetof(struct HttpResponse, body)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_response_body(value _unit);

/**
 * @brief Returns `offsetof(struct HttpResponse, body_len)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_response_body_len(value _unit);

/**
 * @brief Returns `sizeof(struct HttpCookie)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_http_cookie(value _unit);

/**
 * @brief Returns `offsetof(struct HttpCookie, name)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_cookie_name(value _unit);

/**
 * @brief Returns `offsetof(struct HttpCookie, value)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_cookie_value(value _unit);

/**
 * @brief Returns `offsetof(struct HttpCookie, domain)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_cookie_domain(value _unit);

/**
 * @brief Returns `offsetof(struct HttpCookie, path)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_cookie_path(value _unit);

/**
 * @brief Returns `offsetof(struct HttpCookie, same_site)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_cookie_same_site(value _unit);

/**
 * @brief Returns `offsetof(struct HttpCookie, expires)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_cookie_expires(value _unit);

/**
 * @brief Returns `offsetof(struct HttpCookie, secure)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_cookie_secure(value _unit);

/**
 * @brief Returns `offsetof(struct HttpCookie, http_only)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_cookie_http_only(value _unit);

/**
 * @brief Returns `sizeof(struct HttpCookieJar)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_http_cookie_jar(value _unit);

/**
 * @brief Returns `offsetof(struct HttpCookieJar, cookies)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_cookie_jar_cookies(value _unit);

/**
 * @brief Returns `offsetof(struct HttpCookieJar, count)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_cookie_jar_count(value _unit);

/**
 * @brief Returns `offsetof(struct HttpCookieJar, capacity)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_cookie_jar_capacity(value _unit);

/**
 * @brief Returns `sizeof(struct ModalityContext)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_modality_context(value _unit);

/**
 * @brief Returns `offsetof(struct ModalityContext, modality)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_modality_context_modality(value _unit);

/**
 * @brief Returns `offsetof(struct ModalityContext, internal_ctx)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_modality_context_internal_ctx(value _unit);

/**
 * @brief Returns `sizeof(struct HttpFuture)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_http_future(value _unit);

/**
 * @brief Returns `offsetof(struct HttpFuture, is_ready)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_future_is_ready(value _unit);

/**
 * @brief Returns `offsetof(struct HttpFuture, error_code)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_future_error_code(value _unit);

/**
 * @brief Returns `offsetof(struct HttpFuture, response)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_future_response(value _unit);

/**
 * @brief Returns `offsetof(struct HttpFuture, internal_state)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_future_internal_state(value _unit);

/**
 * @brief Returns `sizeof(struct HttpMultiRequest)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_http_multi_request(value _unit);

/**
 * @brief Returns `offsetof(struct HttpMultiRequest, requests)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_multi_request_requests(value _unit);

/**
 * @brief Returns `offsetof(struct HttpMultiRequest, count)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_multi_request_count(value _unit);

/**
 * @brief Returns `offsetof(struct HttpMultiRequest, capacity)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_multi_request_capacity(value _unit);

/**
 * @brief Returns `sizeof(struct HttpConfig)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_http_config(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, timeout_ms)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_timeout_ms(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, connect_timeout_ms)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_connect_timeout_ms(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, read_timeout_ms)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_read_timeout_ms(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, write_timeout_ms)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_write_timeout_ms(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, verify_peer)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_verify_peer(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, verify_host)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_verify_host(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, follow_redirects)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_follow_redirects(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, user_agent)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_user_agent(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, proxy_url)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_proxy_url(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, proxy_username)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_proxy_username(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, proxy_password)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_proxy_password(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, retry_count)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_retry_count(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, retry_policy)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_retry_policy(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, cookie_jar)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_cookie_jar(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, modality)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_modality(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, min_threads)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_min_threads(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, max_threads)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_max_threads(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, version_mask)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_version_mask(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, tls_version_mask)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_tls_version_mask(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, http3_fallback)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_http3_fallback(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, ca_path)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_ca_path(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, ca_buffer)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_ca_buffer(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, ca_buffer_len)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_ca_buffer_len(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, client_cert_path)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_client_cert_path(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, client_key_path)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_client_key_path(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, cert_pin_sha256)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_cert_pin_sha256(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, keep_alive_enabled)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_keep_alive_enabled(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, keep_alive_idle_ms)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_keep_alive_idle_ms(value _unit);

/**
 * @brief Returns `offsetof(struct HttpConfig, max_idle_conns)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_config_max_idle_conns(value _unit);

/**
 * @brief Wraps a raw C pointer into boxed handle `http_transport_context`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_http_transport_context_of_ptr(value v);

/**
 * @brief Extracts the raw C pointer from boxed handle `http_transport_context`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_http_transport_context_to_ptr(value v);

/**
 * @brief Checks whether boxed handle `http_transport_context` wraps a live
 * pointer.
 * @param v OCaml custom block value.
 * @return Tagged OCaml boolean.
 */
value cdd_ocaml_http_transport_context_is_valid(value v);

/**
 * @brief Wraps a raw C pointer into boxed handle `modality_event_loop`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_modality_event_loop_of_ptr(value v);

/**
 * @brief Extracts the raw C pointer from boxed handle `modality_event_loop`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_modality_event_loop_to_ptr(value v);

/**
 * @brief Checks whether boxed handle `modality_event_loop` wraps a live
 * pointer.
 * @param v OCaml custom block value.
 * @return Tagged OCaml boolean.
 */
value cdd_ocaml_modality_event_loop_is_valid(value v);

/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_thread_pool`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_abstract_http_thread_pool_of_ptr(value v);

/**
 * @brief Extracts the raw C pointer from boxed handle
 * `abstract_http_thread_pool`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_abstract_http_thread_pool_to_ptr(value v);

/**
 * @brief Checks whether boxed handle `abstract_http_thread_pool` wraps a live
 * pointer.
 * @param v OCaml custom block value.
 * @return Tagged OCaml boolean.
 */
value cdd_ocaml_abstract_http_thread_pool_is_valid(value v);

/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_message_bus`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_abstract_http_message_bus_of_ptr(value v);

/**
 * @brief Extracts the raw C pointer from boxed handle
 * `abstract_http_message_bus`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_abstract_http_message_bus_to_ptr(value v);

/**
 * @brief Checks whether boxed handle `abstract_http_message_bus` wraps a live
 * pointer.
 * @param v OCaml custom block value.
 * @return Tagged OCaml boolean.
 */
value cdd_ocaml_abstract_http_message_bus_is_valid(value v);

/**
 * @brief Returns `sizeof(struct HttpClient)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_http_client(value _unit);

/**
 * @brief Returns `offsetof(struct HttpClient, transport)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_client_transport(value _unit);

/**
 * @brief Returns `offsetof(struct HttpClient, send)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_client_send(value _unit);

/**
 * @brief Returns `offsetof(struct HttpClient, send_multi)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_client_send_multi(value _unit);

/**
 * @brief Returns `offsetof(struct HttpClient, base_url)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_client_base_url(value _unit);

/**
 * @brief Returns `offsetof(struct HttpClient, config)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_client_config(value _unit);

/**
 * @brief Returns `offsetof(struct HttpClient, loop)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_client_loop(value _unit);

/**
 * @brief Returns `offsetof(struct HttpClient, thread_pool)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_client_thread_pool(value _unit);

/**
 * @brief Returns `offsetof(struct HttpClient, message_bus)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_client_message_bus(value _unit);

/**
 * @brief Returns `offsetof(struct HttpClient, use_multiprocess_ipc)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_client_use_multiprocess_ipc(value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_strdup`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_c_abstract_http_strdup(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_client_send`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_client_send(value _p0, value _p1, value _p2);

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
value cdd_ocaml_nat_http_client_send_multi(value _p0, value _p1, value _p2,
                                           value _p3, value _p4, value _p5,
                                           value _p6);

/**
 * @brief Bytecode trampoline (>5 arguments) for `http_client_send_multi`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (7).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_client_send_multi_byte(value *argv, int argn);

/**
 * @brief Native OCaml 5.5 C stub for `http_headers_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_headers_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_headers_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_headers_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_headers_add`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_headers_add(value _p0, value _p1, value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `http_headers_get`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_headers_get(value _p0, value _p1, value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `http_headers_remove`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_headers_remove(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_cookie_jar_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_cookie_jar_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_cookie_jar_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_cookie_jar_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_cookie_jar_set`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_cookie_jar_set(value _p0, value _p1, value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `http_cookie_jar_get`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_cookie_jar_get(value _p0, value _p1, value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `http_cookie_jar_parse_set_cookie`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_cookie_jar_parse_set_cookie(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_cookie_jar_build_header`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_cookie_jar_build_header(value _p0, value _p1,
                                                 value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `http_config_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_config_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_config_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_config_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_client_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_client_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_client_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_client_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_request_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_request_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_request_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_request_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_modality_context_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_modality_context_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_modality_context_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_modality_context_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_future_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_future_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_future_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_future_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_future_await`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_future_await(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_future_cancel`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_future_cancel(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_multi_request_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_multi_request_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_multi_request_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_multi_request_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_multi_request_add`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_multi_request_add(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_request_set_auth_bearer`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_request_set_auth_bearer(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_request_set_auth_basic`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_request_set_auth_basic(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_request_set_auth_basic_userpwd`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_request_set_auth_basic_userpwd(value _p0, value _p1,
                                                        value _p2);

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
value cdd_ocaml_nat_http_request_init_oauth2_password_grant(
    value _p0, value _p1, value _p2, value _p3, value _p4, value _p5,
    value _p6);

/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `http_request_init_oauth2_password_grant`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (7).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_request_init_oauth2_password_grant_byte(value *argv,
                                                                 int argn);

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
value cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant(
    value _p0, value _p1, value _p2, value _p3, value _p4, value _p5);

/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `http_request_init_oauth2_refresh_token_grant`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant_byte(
    value *argv, int argn);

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
value cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant(
    value _p0, value _p1, value _p2, value _p3, value _p4, value _p5,
    value _p6);

/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `http_request_init_oauth2_authorization_code_grant`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (7).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant_byte(
    value *argv, int argn);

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
value cdd_ocaml_nat_http_request_init_oauth2_client_credentials_grant(
    value _p0, value _p1, value _p2, value _p3, value _p4);

/**
 * @brief Native OCaml 5.5 C stub for
 * `http_request_init_oauth2_jwt_bearer_grant`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_request_init_oauth2_jwt_bearer_grant(value _p0,
                                                              value _p1,
                                                              value _p2,
                                                              value _p3);

/**
 * @brief Native OCaml 5.5 C stub for
 * `http_request_init_oauth2_device_authorization_request`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_request_init_oauth2_device_authorization_request(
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
value cdd_ocaml_nat_http_request_init_oauth2_device_access_token_request(
    value _p0, value _p1, value _p2, value _p3);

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
value cdd_ocaml_nat_http_request_init_oauth2_token_revocation(
    value _p0, value _p1, value _p2, value _p3, value _p4, value _p5);

/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `http_request_init_oauth2_token_revocation`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_request_init_oauth2_token_revocation_byte(value *argv,
                                                                   int argn);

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
value cdd_ocaml_nat_http_request_init_oauth2_token_introspection(
    value _p0, value _p1, value _p2, value _p3, value _p4, value _p5);

/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `http_request_init_oauth2_token_introspection`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_request_init_oauth2_token_introspection_byte(
    value *argv, int argn);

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
value cdd_ocaml_nat_http_oauth2_build_authorization_url(value _p0, value _p1,
                                                        value _p2, value _p3,
                                                        value _p4, value _p5,
                                                        value _p6, value _p7,
                                                        value _p8);

/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `http_oauth2_build_authorization_url`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (9).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_oauth2_build_authorization_url_byte(value *argv,
                                                             int argn);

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
value cdd_ocaml_nat_http_oauth2_localhost_intercept(value _p0, value _p1,
                                                    value _p2, value _p3,
                                                    value _p4, value _p5);

/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `http_oauth2_localhost_intercept`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_oauth2_localhost_intercept_byte(value *argv, int argn);

/**
 * @brief Native OCaml 5.5 C stub for `http_response_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_response_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_response_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_response_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_response_save_to_file`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_response_save_to_file(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_parts_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_parts_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_parts_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_parts_free(value _p0);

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
value cdd_ocaml_nat_http_request_add_part(value _p0, value _p1, value _p2,
                                          value _p3, value _p4, value _p5);

/**
 * @brief Bytecode trampoline (>5 arguments) for `http_request_add_part`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_request_add_part_byte(value *argv, int argn);

/**
 * @brief Native OCaml 5.5 C stub for `http_request_add_part_header_last`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_request_add_part_header_last(value _p0, value _p1,
                                                      value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `http_request_flatten_parts`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_request_flatten_parts(value _p0);

/**
 * @brief Returns `sizeof(struct CmpAppConfig)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_cmp_app_config(value _unit);

/**
 * @brief Returns `offsetof(struct CmpAppConfig, modality)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_cmp_app_config_modality(value _unit);

/**
 * @brief Returns `offsetof(struct CmpAppConfig, min_threads)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_cmp_app_config_min_threads(value _unit);

/**
 * @brief Returns `offsetof(struct CmpAppConfig, max_threads)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_cmp_app_config_max_threads(value _unit);

/**
 * @brief Returns `sizeof(struct CmpProgressBinding)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_cmp_progress_binding(value _unit);

/**
 * @brief Returns `offsetof(struct CmpProgressBinding, ui_component)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_cmp_progress_binding_ui_component(value _unit);

/**
 * @brief Returns `offsetof(struct CmpProgressBinding, update_progress)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_cmp_progress_binding_update_progress(value _unit);

/**
 * @brief Returns `offsetof(struct CmpProgressBinding, cancel_requested)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_cmp_progress_binding_cancel_requested(value _unit);

/**
 * @brief Returns `offsetof(struct CmpProgressBinding, framework_cb)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_cmp_progress_binding_framework_cb(value _unit);

/**
 * @brief Returns `offsetof(struct CmpProgressBinding, context)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_cmp_progress_binding_context(value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `cmp_http_modality_adapter`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_cmp_http_modality_adapter(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `cmp_http_inject_config`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_cmp_http_inject_config(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `cmp_http_progress_adapter`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_cmp_http_progress_adapter(value _p0, value _p1, value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `cmp_http_bind_request`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_cmp_http_bind_request(value _p0, value _p1);

/**
 * @brief Returns `sizeof(struct HttpLoopHooks)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_http_loop_hooks(value _unit);

/**
 * @brief Returns `offsetof(struct HttpLoopHooks, external_context)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_loop_hooks_external_context(value _unit);

/**
 * @brief Returns `offsetof(struct HttpLoopHooks, add_fd)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_loop_hooks_add_fd(value _unit);

/**
 * @brief Returns `offsetof(struct HttpLoopHooks, mod_fd)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_loop_hooks_mod_fd(value _unit);

/**
 * @brief Returns `offsetof(struct HttpLoopHooks, remove_fd)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_loop_hooks_remove_fd(value _unit);

/**
 * @brief Returns `offsetof(struct HttpLoopHooks, add_timer)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_loop_hooks_add_timer(value _unit);

/**
 * @brief Returns `offsetof(struct HttpLoopHooks, cancel_timer)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_loop_hooks_cancel_timer(value _unit);

/**
 * @brief Returns `offsetof(struct HttpLoopHooks, wakeup)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_loop_hooks_wakeup(value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `http_loop_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_loop_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_loop_init_with_backend`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_loop_init_with_backend(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_loop_get_backend`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_loop_get_backend(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_loop_init_external`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_loop_init_external(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_loop_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_loop_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_loop_run`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_loop_run(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_loop_tick`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_loop_tick(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_loop_stop`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_loop_stop(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_loop_add_fd`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_loop_add_fd(value _p0, value _p1, value _p2, value _p3,
                                     value _p4);

/**
 * @brief Native OCaml 5.5 C stub for `http_loop_mod_fd`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_loop_mod_fd(value _p0, value _p1, value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `http_loop_remove_fd`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_loop_remove_fd(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_loop_add_timer`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_loop_add_timer(value _p0, value _p1, value _p2,
                                        value _p3, value _p4);

/**
 * @brief Native OCaml 5.5 C stub for `http_loop_cancel_timer`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_loop_cancel_timer(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_loop_wakeup`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_loop_wakeup(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_get_time_ms`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_c_abstract_http_get_time_ms(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `real_c_abstract_http_get_time_ms`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_real_c_abstract_http_get_time_ms(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_event_loop_test_unstop`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_event_loop_test_unstop(value _p0);

/**
 * @brief Returns `sizeof(struct AbstractHttpThreadPoolHooks)` as an OCaml
 * integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_abstract_http_thread_pool_hooks(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpThreadPoolHooks,
 * external_context)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_thread_pool_hooks_external_context(
    value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpThreadPoolHooks, push)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_thread_pool_hooks_push(value _unit);

/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_mutex`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_abstract_http_mutex_of_ptr(value v);

/**
 * @brief Extracts the raw C pointer from boxed handle `abstract_http_mutex`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_abstract_http_mutex_to_ptr(value v);

/**
 * @brief Checks whether boxed handle `abstract_http_mutex` wraps a live
 * pointer.
 * @param v OCaml custom block value.
 * @return Tagged OCaml boolean.
 */
value cdd_ocaml_abstract_http_mutex_is_valid(value v);

/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_cond`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_abstract_http_cond_of_ptr(value v);

/**
 * @brief Extracts the raw C pointer from boxed handle `abstract_http_cond`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_abstract_http_cond_to_ptr(value v);

/**
 * @brief Checks whether boxed handle `abstract_http_cond` wraps a live pointer.
 * @param v OCaml custom block value.
 * @return Tagged OCaml boolean.
 */
value cdd_ocaml_abstract_http_cond_is_valid(value v);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_mutex_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_mutex_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_mutex_lock`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_mutex_lock(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_mutex_unlock`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_mutex_unlock(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_mutex_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_mutex_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_cond_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_cond_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_cond_wait`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_cond_wait(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_cond_signal`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_cond_signal(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_cond_broadcast`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_cond_broadcast(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_cond_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_cond_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_thread_pool_init`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_thread_pool_init(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_thread_pool_init_external`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_thread_pool_init_external(value _p0,
                                                            value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_thread_pool_push`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_thread_pool_push(value _p0, value _p1,
                                                   value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_thread_pool_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_thread_pool_free(value _p0);

/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_tls_key`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_abstract_http_tls_key_of_ptr(value v);

/**
 * @brief Extracts the raw C pointer from boxed handle `abstract_http_tls_key`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_abstract_http_tls_key_to_ptr(value v);

/**
 * @brief Checks whether boxed handle `abstract_http_tls_key` wraps a live
 * pointer.
 * @param v OCaml custom block value.
 * @return Tagged OCaml boolean.
 */
value cdd_ocaml_abstract_http_tls_key_is_valid(value v);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_tls_set`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_tls_set(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_tls_get`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_tls_get(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_tls_key_delete`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_tls_key_delete(value _p0);

/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_coroutine`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_abstract_http_coroutine_of_ptr(value v);

/**
 * @brief Extracts the raw C pointer from boxed handle
 * `abstract_http_coroutine`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_abstract_http_coroutine_to_ptr(value v);

/**
 * @brief Checks whether boxed handle `abstract_http_coroutine` wraps a live
 * pointer.
 * @param v OCaml custom block value.
 * @return Tagged OCaml boolean.
 */
value cdd_ocaml_abstract_http_coroutine_is_valid(value v);

/**
 * @brief Returns `sizeof(struct AbstractHttpCoroutineHooks)` as an OCaml
 * integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_abstract_http_coroutine_hooks(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpCoroutineHooks, init)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_coroutine_hooks_init(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpCoroutineHooks, free)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_coroutine_hooks_free(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpCoroutineHooks, resume)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_coroutine_hooks_resume(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpCoroutineHooks, yield)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_coroutine_hooks_yield(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpCoroutineHooks, is_done)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_coroutine_hooks_is_done(value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_coroutine_set_hooks`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_coroutine_set_hooks(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_coroutine_init`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_coroutine_init(value _p0, value _p1,
                                                 value _p2, value _p3);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_coroutine_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_coroutine_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_coroutine_resume`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_coroutine_resume(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_coroutine_yield`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_coroutine_yield(value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_coroutine_is_done`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_coroutine_is_done(value _p0, value _p1);

/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_actor`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_abstract_http_actor_of_ptr(value v);

/**
 * @brief Extracts the raw C pointer from boxed handle `abstract_http_actor`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_abstract_http_actor_to_ptr(value v);

/**
 * @brief Checks whether boxed handle `abstract_http_actor` wraps a live
 * pointer.
 * @param v OCaml custom block value.
 * @return Tagged OCaml boolean.
 */
value cdd_ocaml_abstract_http_actor_is_valid(value v);

/**
 * @brief Returns `sizeof(struct AbstractHttpMessage)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_abstract_http_message(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpMessage, type)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_message_type_(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpMessage, payload)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_message_payload(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpMessage, sender)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_message_sender(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpMessage, receiver)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_message_receiver(value _unit);

/**
 * @brief Returns `sizeof(struct AbstractHttpActorHooks)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_abstract_http_actor_hooks(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpActorHooks, bus_init)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_init(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpActorHooks, bus_free)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_free(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpActorHooks, bus_process)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_process(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpActorHooks, actor_spawn)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_spawn(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpActorHooks, actor_send)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_send(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpActorHooks, actor_get_state)` as
 * an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_get_state(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpActorHooks, actor_get_name)` as
 * an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_get_name(value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_actor_set_hooks`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_actor_set_hooks(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_message_bus_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_message_bus_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_message_bus_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_message_bus_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_message_bus_process`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_message_bus_process(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_actor_spawn`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_actor_spawn(value _p0, value _p1, value _p2,
                                              value _p3, value _p4);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_actor_send`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_actor_send(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_actor_get_state`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_actor_get_state(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_actor_get_name`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_actor_get_name(value _p0, value _p1);

/**
 * @brief Returns `sizeof(struct AbstractHttpIpcPipe)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_abstract_http_ipc_pipe(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpIpcPipe, read_handle)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_ipc_pipe_read_handle(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpIpcPipe, write_handle)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_ipc_pipe_write_handle(value _unit);

/**
 * @brief Wraps a raw C pointer into boxed handle `abstract_http_process`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_abstract_http_process_of_ptr(value v);

/**
 * @brief Extracts the raw C pointer from boxed handle `abstract_http_process`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_abstract_http_process_to_ptr(value v);

/**
 * @brief Checks whether boxed handle `abstract_http_process` wraps a live
 * pointer.
 * @param v OCaml custom block value.
 * @return Tagged OCaml boolean.
 */
value cdd_ocaml_abstract_http_process_is_valid(value v);

/**
 * @brief Returns `sizeof(struct AbstractHttpProcessHooks)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_abstract_http_process_hooks(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpProcessHooks, spawn)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_process_hooks_spawn(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpProcessHooks, wait_and_free)` as
 * an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_process_hooks_wait_and_free(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpProcessHooks, ipc_write)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_process_hooks_ipc_write(value _unit);

/**
 * @brief Returns `offsetof(struct AbstractHttpProcessHooks, ipc_read)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_abstract_http_process_hooks_ipc_read(value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_process_set_hooks`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_process_set_hooks(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_pipe_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_ipc_pipe_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_pipe_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_ipc_pipe_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_process_spawn`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_process_spawn(value _p0, value _p1,
                                                value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_process_wait_and_free`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_process_wait_and_free(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_serialize_request`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_ipc_serialize_request(value _p0, value _p1,
                                                        value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_deserialize_request`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_ipc_deserialize_request(value _p0, value _p1,
                                                          value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_serialize_response`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_ipc_serialize_response(value _p0, value _p1,
                                                         value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_deserialize_response`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_ipc_deserialize_response(value _p0, value _p1,
                                                           value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_write`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_ipc_write(value _p0, value _p1, value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `abstract_http_ipc_read`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_abstract_http_ipc_read(value _p0, value _p1, value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `transport_global_init`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_transport_global_init(value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `transport_global_cleanup`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_transport_global_cleanup(value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `transport_factory_init_client`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_transport_factory_init_client(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `transport_factory_cleanup_client`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_transport_factory_cleanup_client(value _p0);

/**
 * @brief Returns `sizeof(struct HttpRawTlsHooks)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_http_raw_tls_hooks(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRawTlsHooks, provider_data)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_raw_tls_hooks_provider_data(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRawTlsHooks, open)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_raw_tls_hooks_open_(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRawTlsHooks, handshake)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_raw_tls_hooks_handshake(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRawTlsHooks, read)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_raw_tls_hooks_read(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRawTlsHooks, write)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_raw_tls_hooks_write(value _unit);

/**
 * @brief Returns `offsetof(struct HttpRawTlsHooks, close)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_http_raw_tls_hooks_close(value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `http_raw_global_init`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_raw_global_init(value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `http_raw_global_cleanup`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_raw_global_cleanup(value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `http_raw_context_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_raw_context_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_raw_context_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_raw_context_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_raw_config_apply`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_raw_config_apply(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_raw_set_tls_hooks`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_raw_set_tls_hooks(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_raw_send`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_raw_send(value _p0, value _p1, value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `http_raw_send_multi`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_raw_send_multi(value _p0, value _p1, value _p2,
                                        value _p3);

/**
 * @brief Returns `sizeof(struct c_abstract_http_ws_event)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_c_abstract_http_ws_event(value _unit);

/**
 * @brief Returns `offsetof(struct c_abstract_http_ws_event, opcode)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_c_abstract_http_ws_event_opcode(value _unit);

/**
 * @brief Returns `offsetof(struct c_abstract_http_ws_event, payload)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_c_abstract_http_ws_event_payload(value _unit);

/**
 * @brief Returns `offsetof(struct c_abstract_http_ws_event, payload_len)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_c_abstract_http_ws_event_payload_len(value _unit);

/**
 * @brief Returns `offsetof(struct c_abstract_http_ws_event, is_fin)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_c_abstract_http_ws_event_is_fin(value _unit);

/**
 * @brief Returns `sizeof(struct c_abstract_http_ws_config)` as an OCaml
 * integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_c_abstract_http_ws_config(value _unit);

/**
 * @brief Returns `offsetof(struct c_abstract_http_ws_config, custom_headers)`
 * as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_c_abstract_http_ws_config_custom_headers(value _unit);

/**
 * @brief Returns `offsetof(struct c_abstract_http_ws_config, subprotocols)` as
 * an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_c_abstract_http_ws_config_subprotocols(value _unit);

/**
 * @brief Returns `offsetof(struct c_abstract_http_ws_config,
 * masking_preference)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_c_abstract_http_ws_config_masking_preference(
    value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_ws_init`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_c_abstract_http_ws_init(value _p0, value _p1);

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
value cdd_ocaml_nat_c_abstract_http_ws_sync_read_loop(value _p0, value _p1,
                                                      value _p2, value _p3,
                                                      value _p4, value _p5,
                                                      value _p6);

/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `c_abstract_http_ws_sync_read_loop`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (7).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_c_abstract_http_ws_sync_read_loop_byte(value *argv,
                                                           int argn);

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
value cdd_ocaml_nat_c_abstract_http_ws_async_connect(value _p0, value _p1,
                                                     value _p2, value _p3,
                                                     value _p4, value _p5);

/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `c_abstract_http_ws_async_connect`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_c_abstract_http_ws_async_connect_byte(value *argv,
                                                          int argn);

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
value cdd_ocaml_nat_c_abstract_http_ws_async_register(value _p0, value _p1,
                                                      value _p2, value _p3,
                                                      value _p4, value _p5);

/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `c_abstract_http_ws_async_register`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_c_abstract_http_ws_async_register_byte(value *argv,
                                                           int argn);

/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_ws_send_async`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_c_abstract_http_ws_send_async(value _p0, value _p1,
                                                  value _p2, value _p3);

/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_ws_send`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_c_abstract_http_ws_send(value _p0, value _p1, value _p2,
                                            value _p3);

/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_ws_close`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_c_abstract_http_ws_close(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_ws_set_tls_hooks`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_c_abstract_http_ws_set_tls_hooks(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_ws_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_c_abstract_http_ws_free(value _p0);

/**
 * @brief Returns `sizeof(struct c_abstract_http_sse_event)` as an OCaml
 * integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_c_abstract_http_sse_event(value _unit);

/**
 * @brief Returns `offsetof(struct c_abstract_http_sse_event, id)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_c_abstract_http_sse_event_id(value _unit);

/**
 * @brief Returns `offsetof(struct c_abstract_http_sse_event, event)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_c_abstract_http_sse_event_event(value _unit);

/**
 * @brief Returns `offsetof(struct c_abstract_http_sse_event, data)` as an OCaml
 * int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_c_abstract_http_sse_event_data(value _unit);

/**
 * @brief Returns `offsetof(struct c_abstract_http_sse_event, data_len)` as an
 * OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_c_abstract_http_sse_event_data_len(value _unit);

/**
 * @brief Returns `sizeof(struct c_abstract_http_sse_config)` as an OCaml
 * integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_c_abstract_http_sse_config(value _unit);

/**
 * @brief Returns `offsetof(struct c_abstract_http_sse_config, last_event_id)`
 * as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_c_abstract_http_sse_config_last_event_id(value _unit);

/**
 * @brief Returns `offsetof(struct c_abstract_http_sse_config,
 * retry_timeout_ms)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_c_abstract_http_sse_config_retry_timeout_ms(
    value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_sse_init`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_c_abstract_http_sse_init(value _p0, value _p1);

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
value cdd_ocaml_nat_c_abstract_http_sse_sync_read_loop(value _p0, value _p1,
                                                       value _p2, value _p3,
                                                       value _p4, value _p5,
                                                       value _p6);

/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `c_abstract_http_sse_sync_read_loop`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (7).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_c_abstract_http_sse_sync_read_loop_byte(value *argv,
                                                            int argn);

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
value cdd_ocaml_nat_c_abstract_http_sse_async_register(value _p0, value _p1,
                                                       value _p2, value _p3,
                                                       value _p4, value _p5);

/**
 * @brief Bytecode trampoline (>5 arguments) for
 * `c_abstract_http_sse_async_register`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_c_abstract_http_sse_async_register_byte(value *argv,
                                                            int argn);

/**
 * @brief Native OCaml 5.5 C stub for `c_abstract_http_sse_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_c_abstract_http_sse_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_apple_global_init`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_apple_global_init(value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `http_apple_global_cleanup`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_apple_global_cleanup(value _unit);

/**
 * @brief Native OCaml 5.5 C stub for `http_apple_context_init`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_apple_context_init(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_apple_context_free`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_apple_context_free(value _p0);

/**
 * @brief Native OCaml 5.5 C stub for `http_apple_config_apply`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_apple_config_apply(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_apple_set_use_nsurlsession`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_apple_set_use_nsurlsession(value _p0, value _p1);

/**
 * @brief Native OCaml 5.5 C stub for `http_apple_send`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_apple_send(value _p0, value _p1, value _p2);

/**
 * @brief Native OCaml 5.5 C stub for `http_apple_send_multi`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_http_apple_send_multi(value _p0, value _p1, value _p2,
                                          value _p3);

#ifdef __cplusplus
}
#endif

#endif /* CDD_OCAML_CAH_RAW_STUBS_H */
