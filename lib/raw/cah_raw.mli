(** Zero-dependency OCaml 5.5 native FFI interface for cah. *)

(** C enumeration constants. *)
module C_abstract_http_error : sig
  (** Enumerator (C_ABSTRACT_HTTP_SUCCESS). *)
  val c_abstract_http_success : int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_INVAL). *)
  val c_abstract_http_err_inval : int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_NOMEM). *)
  val c_abstract_http_err_nomem : int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_IO). *)
  val c_abstract_http_err_io : int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_NOTSUP). *)
  val c_abstract_http_err_notsup : int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_TIMEOUT). *)
  val c_abstract_http_err_timeout : int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_SYSCALL). *)
  val c_abstract_http_err_syscall : int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_WS_FRAMING). *)
  val c_abstract_http_err_ws_framing : int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_WS_HANDSHAKE). *)
  val c_abstract_http_err_ws_handshake : int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_SSE_PARSE). *)
  val c_abstract_http_err_sse_parse : int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_SSE_OOM). *)
  val c_abstract_http_err_sse_oom : int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_WS_CLOSED). *)
  val c_abstract_http_err_ws_closed : int

  (** Queries host OS compile-time value of (C_ABSTRACT_HTTP_ERR_ACCES).
      @param () Unit argument.
      @return Exact host C enumerator integer value. *)
  val c_abstract_http_err_acces_const : unit -> int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_ACCES). *)
  val c_abstract_http_err_acces : int

  (** Queries host OS compile-time value of (C_ABSTRACT_HTTP_ERR_EXIST).
      @param () Unit argument.
      @return Exact host C enumerator integer value. *)
  val c_abstract_http_err_exist_const : unit -> int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_EXIST). *)
  val c_abstract_http_err_exist : int

  (** Queries host OS compile-time value of (C_ABSTRACT_HTTP_ERR_LOOP).
      @param () Unit argument.
      @return Exact host C enumerator integer value. *)
  val c_abstract_http_err_loop_const : unit -> int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_LOOP). *)
  val c_abstract_http_err_loop : int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_MSGSIZE). *)
  val c_abstract_http_err_msgsize : int

  (** Queries host OS compile-time value of (C_ABSTRACT_HTTP_ERR_CONNREFUSED).
      @param () Unit argument.
      @return Exact host C enumerator integer value. *)
  val c_abstract_http_err_connrefused_const : unit -> int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_CONNREFUSED). *)
  val c_abstract_http_err_connrefused : int

  (** Queries host OS compile-time value of (C_ABSTRACT_HTTP_ERR_HOSTUNREACH).
      @param () Unit argument.
      @return Exact host C enumerator integer value. *)
  val c_abstract_http_err_hostunreach_const : unit -> int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_HOSTUNREACH). *)
  val c_abstract_http_err_hostunreach : int

  (** Queries host OS compile-time value of (C_ABSTRACT_HTTP_ERR_CANCELED).
      @param () Unit argument.
      @return Exact host C enumerator integer value. *)
  val c_abstract_http_err_canceled_const : unit -> int

  (** Enumerator (C_ABSTRACT_HTTP_ERR_CANCELED). *)
  val c_abstract_http_err_canceled : int
end

(** Integer representation of (c_abstract_http_error). *)
type c_abstract_http_error = int

(** C enumeration constants. *)
module HttpMethod : sig
  (** Enumerator (HTTP_GET). *)
  val http_get : int

  (** Enumerator (HTTP_POST). *)
  val http_post : int

  (** Enumerator (HTTP_PUT). *)
  val http_put : int

  (** Enumerator (HTTP_DELETE). *)
  val http_delete : int

  (** Enumerator (HTTP_PATCH). *)
  val http_patch : int

  (** Enumerator (HTTP_HEAD). *)
  val http_head : int

  (** Enumerator (HTTP_OPTIONS). *)
  val http_options : int

  (** Enumerator (HTTP_TRACE). *)
  val http_trace : int

  (** Enumerator (HTTP_QUERY). *)
  val http_query : int

  (** Enumerator (HTTP_CONNECT). *)
  val http_connect : int
end

(** Integer representation of (HttpMethod). *)
type http_method = int

(** C enumeration constants. *)
module HttpRetryPolicy : sig
  (** Enumerator (HTTP_RETRY_NONE). *)
  val http_retry_none : int

  (** Enumerator (HTTP_RETRY_LINEAR). *)
  val http_retry_linear : int

  (** Enumerator (HTTP_RETRY_EXPONENTIAL). *)
  val http_retry_exponential : int
end

(** Integer representation of (HttpRetryPolicy). *)
type http_retry_policy = int

(** Foreign C struct binding. *)
type http_header = {
  key : string;  (** Struct member field. *)
  value : string;  (** < Header name (allocated) *)
}

(** Queries host C `sizeof(struct HttpHeader)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpHeader` in bytes. *)
val sizeof_http_header : unit -> int

(** Queries host C `offsetof(struct HttpHeader, key)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `key`. *)
val offsetof_http_header_key : unit -> int

(** Queries host C `offsetof(struct HttpHeader, value)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `value`. *)
val offsetof_http_header_value : unit -> int

(** Foreign C struct binding. *)
type http_headers = {
  headers : nativeint;  (** Struct member field. *)
  count : int;  (** < Dynamic array of headers *)
  capacity : int;  (** < Number of headers used *)
}

(** Queries host C `sizeof(struct HttpHeaders)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpHeaders` in bytes. *)
val sizeof_http_headers : unit -> int

(** Queries host C `offsetof(struct HttpHeaders, headers)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `headers`. *)
val offsetof_http_headers_headers : unit -> int

(** Queries host C `offsetof(struct HttpHeaders, count)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `count`. *)
val offsetof_http_headers_count : unit -> int

(** Queries host C `offsetof(struct HttpHeaders, capacity)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `capacity`. *)
val offsetof_http_headers_capacity : unit -> int

(** Foreign C struct binding. *)
type http_part = {
  name : string;  (** Struct member field. *)
  filename : string;  (** < Form field name *)
  content_type : string;  (** < Filename (optional, implies file upload) *)
  headers : int;  (** < Content-Type of the part (e.g. "application/json"),                          optional *)
  data : nativeint;  (** < Optional per-part headers *)
  data_len : int;  (** < Pointer to data buffer *)
}

(** Queries host C `sizeof(struct HttpPart)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpPart` in bytes. *)
val sizeof_http_part : unit -> int

(** Queries host C `offsetof(struct HttpPart, name)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `name`. *)
val offsetof_http_part_name : unit -> int

(** Queries host C `offsetof(struct HttpPart, filename)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `filename`. *)
val offsetof_http_part_filename : unit -> int

(** Queries host C `offsetof(struct HttpPart, content_type)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `content_type`. *)
val offsetof_http_part_content_type : unit -> int

(** Queries host C `offsetof(struct HttpPart, headers)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `headers`. *)
val offsetof_http_part_headers : unit -> int

(** Queries host C `offsetof(struct HttpPart, data)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `data`. *)
val offsetof_http_part_data : unit -> int

(** Queries host C `offsetof(struct HttpPart, data_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `data_len`. *)
val offsetof_http_part_data_len : unit -> int

(** Foreign C struct binding. *)
type http_parts = {
  parts : nativeint;  (** Struct member field. *)
  count : int;  (** < Dynamic array of parts *)
  capacity : int;  (** < Number of parts used *)
}

(** Queries host C `sizeof(struct HttpParts)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpParts` in bytes. *)
val sizeof_http_parts : unit -> int

(** Queries host C `offsetof(struct HttpParts, parts)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `parts`. *)
val offsetof_http_parts_parts : unit -> int

(** Queries host C `offsetof(struct HttpParts, count)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `count`. *)
val offsetof_http_parts_count : unit -> int

(** Queries host C `offsetof(struct HttpParts, capacity)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `capacity`. *)
val offsetof_http_parts_capacity : unit -> int

(** C typedef alias. *)
type http_on_chunk_fn = nativeint

(** C typedef alias. *)
type c_abstract_http_error_t = c_abstract_http_error

(** C typedef alias. *)
type http_read_chunk_fn = nativeint

(** C typedef alias. *)
type http_on_progress_fn = nativeint

(** Foreign C struct binding. *)
type http_request = {
  url : string;  (** Struct member field. *)
  method_ : int;  (** < Full destination URL *)
  headers : int;  (** < HTTP Verb *)
  body : nativeint;  (** < Request headers *)
  body_len : int;  (** < Raw body payload (mutually exclusive with parts generally,                  but flattened parts end up here) *)
  parts : int;  (** < Length of raw body *)
  on_chunk : nativeint;  (** < Multipart segments (if any) *)
  on_chunk_user_data : nativeint;  (** < Optional callback for streaming response bodies *)
  read_chunk : nativeint;  (** < User data passed to the on_chunk callback *)
  read_chunk_user_data : nativeint;  (** < Optional callback for streaming request bodies *)
  expected_body_len : int;  (** < User data for the read_chunk callback *)
  on_progress : nativeint;  (** < Expected total upload size (set to 0 for                                  unknown/chunked) *)
  on_progress_user_data : nativeint;  (** < Optional upload/download progress callback *)
  cancel_token : nativeint;  (** < User data passed to on_progress *)
  ws_ctx : nativeint;  (** < Optional cooperative cancellation flag                                        (non-zero aborts) *)
  sse_ctx : nativeint;  (** < Opaque WebSocket stream context *)
}

(** Queries host C `sizeof(struct HttpRequest)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpRequest` in bytes. *)
val sizeof_http_request : unit -> int

(** Queries host C `offsetof(struct HttpRequest, url)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `url`. *)
val offsetof_http_request_url : unit -> int

(** Queries host C `offsetof(struct HttpRequest, method)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `method`. *)
val offsetof_http_request_method_ : unit -> int

(** Queries host C `offsetof(struct HttpRequest, headers)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `headers`. *)
val offsetof_http_request_headers : unit -> int

(** Queries host C `offsetof(struct HttpRequest, body)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `body`. *)
val offsetof_http_request_body : unit -> int

(** Queries host C `offsetof(struct HttpRequest, body_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `body_len`. *)
val offsetof_http_request_body_len : unit -> int

(** Queries host C `offsetof(struct HttpRequest, parts)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `parts`. *)
val offsetof_http_request_parts : unit -> int

(** Queries host C `offsetof(struct HttpRequest, on_chunk)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `on_chunk`. *)
val offsetof_http_request_on_chunk : unit -> int

(** Queries host C `offsetof(struct HttpRequest, on_chunk_user_data)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `on_chunk_user_data`. *)
val offsetof_http_request_on_chunk_user_data : unit -> int

(** Queries host C `offsetof(struct HttpRequest, read_chunk)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `read_chunk`. *)
val offsetof_http_request_read_chunk : unit -> int

(** Queries host C `offsetof(struct HttpRequest, read_chunk_user_data)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `read_chunk_user_data`. *)
val offsetof_http_request_read_chunk_user_data : unit -> int

(** Queries host C `offsetof(struct HttpRequest, expected_body_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `expected_body_len`. *)
val offsetof_http_request_expected_body_len : unit -> int

(** Queries host C `offsetof(struct HttpRequest, on_progress)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `on_progress`. *)
val offsetof_http_request_on_progress : unit -> int

(** Queries host C `offsetof(struct HttpRequest, on_progress_user_data)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `on_progress_user_data`. *)
val offsetof_http_request_on_progress_user_data : unit -> int

(** Queries host C `offsetof(struct HttpRequest, cancel_token)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `cancel_token`. *)
val offsetof_http_request_cancel_token : unit -> int

(** Queries host C `offsetof(struct HttpRequest, ws_ctx)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `ws_ctx`. *)
val offsetof_http_request_ws_ctx : unit -> int

(** Queries host C `offsetof(struct HttpRequest, sse_ctx)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `sse_ctx`. *)
val offsetof_http_request_sse_ctx : unit -> int

(** Foreign C struct binding. *)
type http_response = {
  status_code : int32;  (** Struct member field. *)
  headers : int;  (** < HTTP Status Code (e.g. 200, 404) *)
  body : nativeint;  (** < Response Headers *)
  body_len : int;  (** < Response Body Payload *)
}

(** Queries host C `sizeof(struct HttpResponse)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpResponse` in bytes. *)
val sizeof_http_response : unit -> int

(** Queries host C `offsetof(struct HttpResponse, status_code)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `status_code`. *)
val offsetof_http_response_status_code : unit -> int

(** Queries host C `offsetof(struct HttpResponse, headers)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `headers`. *)
val offsetof_http_response_headers : unit -> int

(** Queries host C `offsetof(struct HttpResponse, body)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `body`. *)
val offsetof_http_response_body : unit -> int

(** Queries host C `offsetof(struct HttpResponse, body_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `body_len`. *)
val offsetof_http_response_body_len : unit -> int

(** Foreign C struct binding. *)
type http_cookie = {
  name : string;  (** Struct member field. *)
  value : string;  (** < Cookie name (allocated) *)
  domain : string;  (** < Cookie value (allocated) *)
  path : string;  (** < Domain attribute (allocated, optional) *)
  same_site : string;  (** < Path attribute (allocated, optional) *)
  expires : int;  (** < SameSite attribute (allocated, optional) *)
  secure : int32;  (** < Expiration timestamp (unix epoch), 0 if session cookie *)
  http_only : int32;  (** < Secure flag (1 = true, 0 = false) *)
}

(** Queries host C `sizeof(struct HttpCookie)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpCookie` in bytes. *)
val sizeof_http_cookie : unit -> int

(** Queries host C `offsetof(struct HttpCookie, name)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `name`. *)
val offsetof_http_cookie_name : unit -> int

(** Queries host C `offsetof(struct HttpCookie, value)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `value`. *)
val offsetof_http_cookie_value : unit -> int

(** Queries host C `offsetof(struct HttpCookie, domain)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `domain`. *)
val offsetof_http_cookie_domain : unit -> int

(** Queries host C `offsetof(struct HttpCookie, path)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `path`. *)
val offsetof_http_cookie_path : unit -> int

(** Queries host C `offsetof(struct HttpCookie, same_site)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `same_site`. *)
val offsetof_http_cookie_same_site : unit -> int

(** Queries host C `offsetof(struct HttpCookie, expires)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `expires`. *)
val offsetof_http_cookie_expires : unit -> int

(** Queries host C `offsetof(struct HttpCookie, secure)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `secure`. *)
val offsetof_http_cookie_secure : unit -> int

(** Queries host C `offsetof(struct HttpCookie, http_only)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `http_only`. *)
val offsetof_http_cookie_http_only : unit -> int

(** Foreign C struct binding. *)
type http_cookie_jar = {
  cookies : nativeint;  (** Struct member field. *)
  count : int;  (** < Dynamic array of cookies *)
  capacity : int;  (** < Number of cookies stored *)
}

(** Queries host C `sizeof(struct HttpCookieJar)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpCookieJar` in bytes. *)
val sizeof_http_cookie_jar : unit -> int

(** Queries host C `offsetof(struct HttpCookieJar, cookies)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `cookies`. *)
val offsetof_http_cookie_jar_cookies : unit -> int

(** Queries host C `offsetof(struct HttpCookieJar, count)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `count`. *)
val offsetof_http_cookie_jar_count : unit -> int

(** Queries host C `offsetof(struct HttpCookieJar, capacity)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `capacity`. *)
val offsetof_http_cookie_jar_capacity : unit -> int

(** C enumeration constants. *)
module ExecutionModality : sig
  (** Enumerator (MODALITY_SYNC). *)
  val modality_sync : int

  (** Enumerator (MODALITY_ASYNC). *)
  val modality_async : int

  (** Enumerator (MODALITY_THREAD_POOL). *)
  val modality_thread_pool : int

  (** Enumerator (MODALITY_MULTIPROCESS). *)
  val modality_multiprocess : int

  (** Enumerator (MODALITY_GREENTHREAD). *)
  val modality_greenthread : int

  (** Enumerator (MODALITY_MESSAGE_PASSING). *)
  val modality_message_passing : int
end

(** Integer representation of (ExecutionModality). *)
type execution_modality = int

(** Foreign C struct binding. *)
type modality_context = {
  modality : int;  (** Struct member field. *)
  internal_ctx : nativeint;  (** < The specific modality selected *)
}

(** Queries host C `sizeof(struct ModalityContext)` in bytes.
    @param () Unit argument.
    @return Size of `struct ModalityContext` in bytes. *)
val sizeof_modality_context : unit -> int

(** Queries host C `offsetof(struct ModalityContext, modality)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `modality`. *)
val offsetof_modality_context_modality : unit -> int

(** Queries host C `offsetof(struct ModalityContext, internal_ctx)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `internal_ctx`. *)
val offsetof_modality_context_internal_ctx : unit -> int

(** Foreign C struct binding. *)
type http_future = {
  is_ready : int32;  (** Struct member field. *)
  error_code : int32;  (** < 1 if completed, 0 otherwise *)
  response : nativeint;  (** < Error code if request failed *)
  internal_state : nativeint;  (** < The resulting response, if successful *)
}

(** Queries host C `sizeof(struct HttpFuture)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpFuture` in bytes. *)
val sizeof_http_future : unit -> int

(** Queries host C `offsetof(struct HttpFuture, is_ready)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `is_ready`. *)
val offsetof_http_future_is_ready : unit -> int

(** Queries host C `offsetof(struct HttpFuture, error_code)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `error_code`. *)
val offsetof_http_future_error_code : unit -> int

(** Queries host C `offsetof(struct HttpFuture, response)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `response`. *)
val offsetof_http_future_response : unit -> int

(** Queries host C `offsetof(struct HttpFuture, internal_state)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `internal_state`. *)
val offsetof_http_future_internal_state : unit -> int

(** Foreign C struct binding. *)
type http_multi_request = {
  requests : nativeint;  (** Struct member field. *)
  count : int;  (** < Array of pointers to requests *)
  capacity : int;  (** < Number of requests *)
}

(** Queries host C `sizeof(struct HttpMultiRequest)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpMultiRequest` in bytes. *)
val sizeof_http_multi_request : unit -> int

(** Queries host C `offsetof(struct HttpMultiRequest, requests)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `requests`. *)
val offsetof_http_multi_request_requests : unit -> int

(** Queries host C `offsetof(struct HttpMultiRequest, count)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `count`. *)
val offsetof_http_multi_request_count : unit -> int

(** Queries host C `offsetof(struct HttpMultiRequest, capacity)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `capacity`. *)
val offsetof_http_multi_request_capacity : unit -> int

(** C enumeration constants. *)
module HttpVersion : sig
  (** Enumerator (HTTP_VERSION_DEFAULT). *)
  val http_version_default : int

  (** Enumerator (HTTP_VERSION_1_0). *)
  val http_version_1_0 : int

  (** Enumerator (HTTP_VERSION_1_1). *)
  val http_version_1_1 : int

  (** Enumerator (HTTP_VERSION_2). *)
  val http_version_2 : int

  (** Enumerator (HTTP_VERSION_3). *)
  val http_version_3 : int

  (** Enumerator (HTTP_VERSION_ANY). *)
  val http_version_any : int
end

(** Integer representation of (HttpVersion). *)
type http_version = int

(** C enumeration constants. *)
module HttpTlsVersion : sig
  (** Enumerator (HTTP_TLS_VERSION_DEFAULT). *)
  val http_tls_version_default : int

  (** Enumerator (HTTP_TLS_VERSION_1_0). *)
  val http_tls_version_1_0 : int

  (** Enumerator (HTTP_TLS_VERSION_1_1). *)
  val http_tls_version_1_1 : int

  (** Enumerator (HTTP_TLS_VERSION_1_2). *)
  val http_tls_version_1_2 : int

  (** Enumerator (HTTP_TLS_VERSION_1_3). *)
  val http_tls_version_1_3 : int

  (** Enumerator (HTTP_TLS_VERSION_ANY). *)
  val http_tls_version_any : int
end

(** Integer representation of (HttpTlsVersion). *)
type http_tls_version = int

(** Foreign C struct binding. *)
type http_config = {
  timeout_ms : int;  (** Struct member field. *)
  connect_timeout_ms : int;  (** < General timeout in milliseconds *)
  read_timeout_ms : int;  (** < Connect timeout in milliseconds (0 to use                               timeout_ms) *)
  write_timeout_ms : int;  (** < Receive/Read timeout in milliseconds (0 to use                               timeout_ms) *)
  verify_peer : int32;  (** < Send/Write timeout in milliseconds (0 to use                               timeout_ms) *)
  verify_host : int32;  (** < 1 to verify SSL peer, 0 to ignore *)
  follow_redirects : int32;  (** < 1 to verify SSL host, 0 to ignore *)
  user_agent : string;  (** < 1 to automatically follow 3xx redirects, 0 to                               disable *)
  proxy_url : string;  (** < Custom User-Agent string *)
  proxy_username : string;  (** < Proxy URL (e.g. "http://10.0.0.1:8080") *)
  proxy_password : string;  (** < Proxy basic auth username (optional) *)
  retry_count : int32;  (** < Proxy basic auth password (optional) *)
  retry_policy : int;  (** < Max retries on failure (default 0) *)
  cookie_jar : nativeint;  (** < Backoff strategy *)
  modality : int;  (** < Optional shared cookie jar for                                         persistence across requests *)
  min_threads : int;  (** < Execution paradigm *)
  max_threads : int;  (** < Min threads for thread pool modality *)
  version_mask : int64;  (** < Max threads for thread pool modality *)
  tls_version_mask : int64;  (** < Preferred HTTP version(s) (bitmask of enum                                     HttpVersion) *)
  http3_fallback : int32;  (** < Allowed TLS version(s) (bitmask of enum                                     HttpTlsVersion) *)
  ca_path : string;  (** < 1 to fallback to HTTP/1.1/2 if HTTP/3 fails, 0                                otherwise *)
  ca_buffer : bytes;  (** < Optional PEM/DER CA bundle file path *)
  ca_buffer_len : int;  (** < Optional in-memory PEM/DER CA certificate *)
  client_cert_path : string;  (** < Byte length of ca_buffer *)
  client_key_path : string;  (** < Optional mTLS client certificate path *)
  cert_pin_sha256 : string;  (** < Optional mTLS client private key path *)
  keep_alive_enabled : int32;  (** < Optional SHA-256 SPKI pin (sha256//b64 or hex) *)
  keep_alive_idle_ms : int;  (** < 1 to enable HTTP/1.1 keep-alive connection                              pooling, 0 to close per request *)
  max_idle_conns : int;  (** < Max idle lifetime in ms for pooled connections                               (0 for backend default) *)
}

(** Queries host C `sizeof(struct HttpConfig)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpConfig` in bytes. *)
val sizeof_http_config : unit -> int

(** Queries host C `offsetof(struct HttpConfig, timeout_ms)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `timeout_ms`. *)
val offsetof_http_config_timeout_ms : unit -> int

(** Queries host C `offsetof(struct HttpConfig, connect_timeout_ms)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `connect_timeout_ms`. *)
val offsetof_http_config_connect_timeout_ms : unit -> int

(** Queries host C `offsetof(struct HttpConfig, read_timeout_ms)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `read_timeout_ms`. *)
val offsetof_http_config_read_timeout_ms : unit -> int

(** Queries host C `offsetof(struct HttpConfig, write_timeout_ms)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `write_timeout_ms`. *)
val offsetof_http_config_write_timeout_ms : unit -> int

(** Queries host C `offsetof(struct HttpConfig, verify_peer)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `verify_peer`. *)
val offsetof_http_config_verify_peer : unit -> int

(** Queries host C `offsetof(struct HttpConfig, verify_host)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `verify_host`. *)
val offsetof_http_config_verify_host : unit -> int

(** Queries host C `offsetof(struct HttpConfig, follow_redirects)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `follow_redirects`. *)
val offsetof_http_config_follow_redirects : unit -> int

(** Queries host C `offsetof(struct HttpConfig, user_agent)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `user_agent`. *)
val offsetof_http_config_user_agent : unit -> int

(** Queries host C `offsetof(struct HttpConfig, proxy_url)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `proxy_url`. *)
val offsetof_http_config_proxy_url : unit -> int

(** Queries host C `offsetof(struct HttpConfig, proxy_username)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `proxy_username`. *)
val offsetof_http_config_proxy_username : unit -> int

(** Queries host C `offsetof(struct HttpConfig, proxy_password)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `proxy_password`. *)
val offsetof_http_config_proxy_password : unit -> int

(** Queries host C `offsetof(struct HttpConfig, retry_count)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `retry_count`. *)
val offsetof_http_config_retry_count : unit -> int

(** Queries host C `offsetof(struct HttpConfig, retry_policy)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `retry_policy`. *)
val offsetof_http_config_retry_policy : unit -> int

(** Queries host C `offsetof(struct HttpConfig, cookie_jar)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `cookie_jar`. *)
val offsetof_http_config_cookie_jar : unit -> int

(** Queries host C `offsetof(struct HttpConfig, modality)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `modality`. *)
val offsetof_http_config_modality : unit -> int

(** Queries host C `offsetof(struct HttpConfig, min_threads)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `min_threads`. *)
val offsetof_http_config_min_threads : unit -> int

(** Queries host C `offsetof(struct HttpConfig, max_threads)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `max_threads`. *)
val offsetof_http_config_max_threads : unit -> int

(** Queries host C `offsetof(struct HttpConfig, version_mask)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `version_mask`. *)
val offsetof_http_config_version_mask : unit -> int

(** Queries host C `offsetof(struct HttpConfig, tls_version_mask)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `tls_version_mask`. *)
val offsetof_http_config_tls_version_mask : unit -> int

(** Queries host C `offsetof(struct HttpConfig, http3_fallback)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `http3_fallback`. *)
val offsetof_http_config_http3_fallback : unit -> int

(** Queries host C `offsetof(struct HttpConfig, ca_path)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `ca_path`. *)
val offsetof_http_config_ca_path : unit -> int

(** Queries host C `offsetof(struct HttpConfig, ca_buffer)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `ca_buffer`. *)
val offsetof_http_config_ca_buffer : unit -> int

(** Queries host C `offsetof(struct HttpConfig, ca_buffer_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `ca_buffer_len`. *)
val offsetof_http_config_ca_buffer_len : unit -> int

(** Queries host C `offsetof(struct HttpConfig, client_cert_path)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `client_cert_path`. *)
val offsetof_http_config_client_cert_path : unit -> int

(** Queries host C `offsetof(struct HttpConfig, client_key_path)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `client_key_path`. *)
val offsetof_http_config_client_key_path : unit -> int

(** Queries host C `offsetof(struct HttpConfig, cert_pin_sha256)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `cert_pin_sha256`. *)
val offsetof_http_config_cert_pin_sha256 : unit -> int

(** Queries host C `offsetof(struct HttpConfig, keep_alive_enabled)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `keep_alive_enabled`. *)
val offsetof_http_config_keep_alive_enabled : unit -> int

(** Queries host C `offsetof(struct HttpConfig, keep_alive_idle_ms)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `keep_alive_idle_ms`. *)
val offsetof_http_config_keep_alive_idle_ms : unit -> int

(** Queries host C `offsetof(struct HttpConfig, max_idle_conns)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `max_idle_conns`. *)
val offsetof_http_config_max_idle_conns : unit -> int

(**  Opaque structure representing the transport backend context. *)
type http_transport_context = external "cdd_ocaml_http_transport_context"

(** Wraps a raw C pointer address into opaque handle (http_transport_context).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val http_transport_context_of_ptr : nativeint -> http_transport_context

(** Extracts the raw C pointer address from opaque handle (http_transport_context).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val http_transport_context_to_ptr : http_transport_context -> nativeint

(** Checks whether opaque handle (http_transport_context) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val http_transport_context_is_valid : http_transport_context -> bool

(** C typedef alias. *)
type http_send_fn = nativeint

(**  Opaque structure representing the asynchronous event loop. *)
type modality_event_loop = external "cdd_ocaml_modality_event_loop"

(** Wraps a raw C pointer address into opaque handle (modality_event_loop).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val modality_event_loop_of_ptr : nativeint -> modality_event_loop

(** Extracts the raw C pointer address from opaque handle (modality_event_loop).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val modality_event_loop_to_ptr : modality_event_loop -> nativeint

(** Checks whether opaque handle (modality_event_loop) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val modality_event_loop_is_valid : modality_event_loop -> bool

(** C typedef alias. *)
type http_send_multi_fn = nativeint

(**  Opaque structure representing the thread pool. *)
type abstract_http_thread_pool = external "cdd_ocaml_abstract_http_thread_pool"

(** Wraps a raw C pointer address into opaque handle (abstract_http_thread_pool).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val abstract_http_thread_pool_of_ptr : nativeint -> abstract_http_thread_pool

(** Extracts the raw C pointer address from opaque handle (abstract_http_thread_pool).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val abstract_http_thread_pool_to_ptr : abstract_http_thread_pool -> nativeint

(** Checks whether opaque handle (abstract_http_thread_pool) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val abstract_http_thread_pool_is_valid : abstract_http_thread_pool -> bool

(**  Opaque structure representing the actor message bus. *)
type abstract_http_message_bus = external "cdd_ocaml_abstract_http_message_bus"

(** Wraps a raw C pointer address into opaque handle (abstract_http_message_bus).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val abstract_http_message_bus_of_ptr : nativeint -> abstract_http_message_bus

(** Extracts the raw C pointer address from opaque handle (abstract_http_message_bus).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val abstract_http_message_bus_to_ptr : abstract_http_message_bus -> nativeint

(** Checks whether opaque handle (abstract_http_message_bus) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val abstract_http_message_bus_is_valid : abstract_http_message_bus -> bool

(** Foreign C struct binding. *)
type http_client = {
  transport : http_transport_context;  (** Struct member field. *)
  send : nativeint;  (** < Backend-specific context (CURL , HINTERNET, etc.) *)
  send_multi : nativeint;  (** < Function pointer to execute requests *)
  base_url : string;  (** < Function pointer for multi/async requests *)
  config : int;  (** < Base URL for API calls *)
  loop : modality_event_loop;  (**  Runtime State *)
  thread_pool : abstract_http_thread_pool;  (** < Event loop for async mode *)
  message_bus : abstract_http_message_bus;  (** < Thread pool for multi-threaded mode *)
  use_multiprocess_ipc : int32;  (** < Message bus for actor message-passing mode *)
}

(** Queries host C `sizeof(struct HttpClient)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpClient` in bytes. *)
val sizeof_http_client : unit -> int

(** Queries host C `offsetof(struct HttpClient, transport)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `transport`. *)
val offsetof_http_client_transport : unit -> int

(** Queries host C `offsetof(struct HttpClient, send)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `send`. *)
val offsetof_http_client_send : unit -> int

(** Queries host C `offsetof(struct HttpClient, send_multi)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `send_multi`. *)
val offsetof_http_client_send_multi : unit -> int

(** Queries host C `offsetof(struct HttpClient, base_url)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `base_url`. *)
val offsetof_http_client_base_url : unit -> int

(** Queries host C `offsetof(struct HttpClient, config)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `config`. *)
val offsetof_http_client_config : unit -> int

(** Queries host C `offsetof(struct HttpClient, loop)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `loop`. *)
val offsetof_http_client_loop : unit -> int

(** Queries host C `offsetof(struct HttpClient, thread_pool)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `thread_pool`. *)
val offsetof_http_client_thread_pool : unit -> int

(** Queries host C `offsetof(struct HttpClient, message_bus)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `message_bus`. *)
val offsetof_http_client_message_bus : unit -> int

(** Queries host C `offsetof(struct HttpClient, use_multiprocess_ipc)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `use_multiprocess_ipc`. *)
val offsetof_http_client_use_multiprocess_ipc : unit -> int

(** C typedef alias. *)
type http_multi_progress_cb = nativeint

(**  64-bit signed integer for legacy MSVC *)
type abstract_http_int64_t = int64

(**  64-bit unsigned integer for legacy MSVC *)
type abstract_http_uint64_t = int64

(**  Duplicate a NUL-terminated string onto the heap.
    @param s Input parameter.
    @param out_s Input parameter.
    @return Operation result. *)
val c_abstract_http_strdup : string -> nativeint -> int

(**  Send a single HTTP request through the unified client middleware   pipeline.    Resolves relative URLs against `client->base_url`, flattens multipart parts,   injects matching cookies from `client->config.cookie_jar`, executes automatic   retries according to `client->config.retry_count` and   `client->config.retry_policy` (including `Retry-After` headers), and parses   response `Set-Cookie` headers back into `client->config.cookie_jar`.
    @param client Input parameter.
    @param req Input parameter.
    @param res Input parameter.
    @return Operation result. *)
val http_client_send : nativeint -> nativeint -> nativeint -> int

(**  Dispatch multiple requests concurrently based on the client's   modality.
    @param client Input parameter.
    @param requests Input parameter.
    @param num_requests Input parameter.
    @param futures Input parameter.
    @param progress_cb Input parameter.
    @param user_data Input parameter.
    @param fail_fast Input parameter.
    @return Operation result. *)
val http_client_send_multi : nativeint -> nativeint -> int -> nativeint -> nativeint -> nativeint -> int32 -> int

(**  Executes the http_headers_init operation.
    @param headers Input parameter.
    @return Operation result. *)
val http_headers_init : nativeint -> int

(**  Executes the http_headers_free operation.
    @param headers Input parameter.
    @return Operation result. *)
val http_headers_free : nativeint -> int

(**  Executes the http_headers_add operation.
    @param headers Input parameter.
    @param key Input parameter.
    @param value Input parameter.
    @return Operation result. *)
val http_headers_add : nativeint -> string -> string -> int

(**  Retrieves the value for a specific header key.
    @param headers Input parameter.
    @param key Input parameter.
    @param out Input parameter.
    @return Operation result. *)
val http_headers_get : nativeint -> string -> nativeint -> int

(**  Removes a header by key.
    @param headers Input parameter.
    @param key Input parameter.
    @return Operation result. *)
val http_headers_remove : nativeint -> string -> int

(**  Initialize a cookie jar.
    @param jar Input parameter.
    @return Operation result. *)
val http_cookie_jar_init : nativeint -> int

(**  Free resources held by a cookie jar.
    @param jar Input parameter.
    @return Operation result. *)
val http_cookie_jar_free : nativeint -> int

(**  Add or update a cookie in the jar.
    @param jar Input parameter.
    @param name Input parameter.
    @param value Input parameter.
    @return Operation result. *)
val http_cookie_jar_set : nativeint -> string -> string -> int

(**  Get a cookie value from the jar.
    @param jar Input parameter.
    @param name Input parameter.
    @param out Input parameter.
    @return Operation result. *)
val http_cookie_jar_get : nativeint -> string -> nativeint -> int

(**  Parse an RFC 6265 Set-Cookie header string into the cookie jar.    Extracts cookie name, value, Domain, Path, Expires, Max-Age, Secure,   HttpOnly, and SameSite attributes and inserts or updates the matching entry.
    @param jar Input parameter.
    @param set_cookie_header Input parameter.
    @return Operation result. *)
val http_cookie_jar_parse_set_cookie : nativeint -> string -> int

(**  Build an outgoing RFC 6265 Cookie header value for a request URL.    Filters stored cookies by Domain, Path, Secure scheme, and expiration time.   Sets ` out_cookie_header` to NULL with C_ABSTRACT_HTTP_SUCCESS when no   cookies match.
    @param jar Input parameter.
    @param request_url Input parameter.
    @param out_cookie_header Input parameter.
    @return Operation result. *)
val http_cookie_jar_build_header : nativeint -> string -> nativeint -> int

(**  Executes the http_config_init operation.
    @param config Input parameter.
    @return Operation result. *)
val http_config_init : nativeint -> int

(**  Executes the http_config_free operation.
    @param config Input parameter.
    @return Operation result. *)
val http_config_free : nativeint -> int

(**  Executes the http_client_init operation.
    @param client Input parameter.
    @return Operation result. *)
val http_client_init : nativeint -> int

(**  Executes the http_client_free operation.
    @param client Input parameter.
    @return Operation result. *)
val http_client_free : nativeint -> int

(**  Executes the http_request_init operation.
    @param req Input parameter.
    @return Operation result. *)
val http_request_init : nativeint -> int

(**  Executes the http_request_free operation.
    @param req Input parameter.
    @return Operation result. *)
val http_request_free : nativeint -> int

(**  Initialize a ModalityContext.
    @param ctx Input parameter.
    @return Operation result. *)
val http_modality_context_init : nativeint -> int

(**  Free a ModalityContext.
    @param ctx Input parameter.
    @return Operation result. *)
val http_modality_context_free : nativeint -> int

(**  Initialize a HttpFuture.
    @param future Input parameter.
    @return Operation result. *)
val http_future_init : nativeint -> int

(**  Free a HttpFuture.
    @param future Input parameter.
    @return Operation result. *)
val http_future_free : nativeint -> int

(**  Wait for a deferred HttpFuture to complete and return its status enum.
    @param future Input parameter.
    @return Operation result. *)
val http_future_await : nativeint -> int

(**  Mark an HttpFuture as cancelled and notify any waiting callers.
    @param future Input parameter.
    @return Operation result. *)
val http_future_cancel : nativeint -> int

(**  Initialize an HttpMultiRequest.
    @param multi Input parameter.
    @return Operation result. *)
val http_multi_request_init : nativeint -> int

(**  Free an HttpMultiRequest.
    @param multi Input parameter.
    @return Operation result. *)
val http_multi_request_free : nativeint -> int

(**  Add a request to a multi-request struct.
    @param multi Input parameter.
    @param req Input parameter.
    @return Operation result. *)
val http_multi_request_add : nativeint -> nativeint -> int

(**  Executes the http_request_set_auth_bearer operation.
    @param req Input parameter.
    @param token Input parameter.
    @return Operation result. *)
val http_request_set_auth_bearer : nativeint -> string -> int

(**  Set HTTP Basic Authorization header with a pre-encoded token.    The token must be the base64-encoded "username:password" string.
    @param req Input parameter.
    @param token Input parameter.
    @return Operation result. *)
val http_request_set_auth_basic : nativeint -> string -> int

(**  Set HTTP Basic Authorization header by encoding username and password.    Base64 encodes the "username:password" and applies the Authorization header.
    @param req Input parameter.
    @param username Input parameter.
    @param password Input parameter.
    @return Operation result. *)
val http_request_set_auth_basic_userpwd : nativeint -> string -> string -> int

(**  Construct an OAuth 2.0 Password Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param req Input parameter.
    @param token_endpoint_url Input parameter.
    @param username Input parameter.
    @param password Input parameter.
    @param client_id Input parameter.
    @param client_secret Input parameter.
    @param scope Input parameter.
    @return Operation result. *)
val http_request_init_oauth2_password_grant : nativeint -> string -> string -> string -> string -> string -> string -> int

(**  Construct an OAuth 2.0 Refresh Token Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param req Input parameter.
    @param token_endpoint_url Input parameter.
    @param refresh_token Input parameter.
    @param client_id Input parameter.
    @param client_secret Input parameter.
    @param scope Input parameter.
    @return Operation result. *)
val http_request_init_oauth2_refresh_token_grant : nativeint -> string -> string -> string -> string -> string -> int

(**  Construct an OAuth 2.0 Authorization Code Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param req Input parameter.
    @param token_endpoint_url Input parameter.
    @param code Input parameter.
    @param redirect_uri Input parameter.
    @param client_id Input parameter.
    @param client_secret Input parameter.
    @param code_verifier Input parameter.
    @return Operation result. *)
val http_request_init_oauth2_authorization_code_grant : nativeint -> string -> string -> string -> string -> string -> string -> int

(**  Construct an OAuth 2.0 Client Credentials Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param req Input parameter.
    @param token_endpoint_url Input parameter.
    @param client_id Input parameter.
    @param client_secret Input parameter.
    @param scope Input parameter.
    @return Operation result. *)
val http_request_init_oauth2_client_credentials_grant : nativeint -> string -> string -> string -> string -> int

(**  Construct an OAuth 2.0 JWT Bearer Grant Request (RFC 7523).    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param req Input parameter.
    @param token_endpoint_url Input parameter.
    @param assertion Input parameter.
    @param scope Input parameter.
    @return Operation result. *)
val http_request_init_oauth2_jwt_bearer_grant : nativeint -> string -> string -> string -> int

(**  Construct an OAuth 2.0 Device Authorization Request (RFC 8628).    Configures the provided HttpRequest object for a POST to the specified device   authorization endpoint.
    @param req Input parameter.
    @param device_endpoint_url Input parameter.
    @param client_id Input parameter.
    @param scope Input parameter.
    @return Operation result. *)
val http_request_init_oauth2_device_authorization_request : nativeint -> string -> string -> string -> int

(**  Construct an OAuth 2.0 Device Access Token Request (RFC 8628).    Configures the provided HttpRequest object for a POST to the token endpoint   to poll for a device code.
    @param req Input parameter.
    @param token_endpoint_url Input parameter.
    @param client_id Input parameter.
    @param device_code Input parameter.
    @return Operation result. *)
val http_request_init_oauth2_device_access_token_request : nativeint -> string -> string -> string -> int

(**  Construct an OAuth 2.0 Token Revocation Request (RFC 7009).    Configures the provided HttpRequest object for a POST to the token revocation   endpoint.
    @param req Input parameter.
    @param revocation_endpoint_url Input parameter.
    @param token Input parameter.
    @param token_type_hint Input parameter.
    @param client_id Input parameter.
    @param client_secret Input parameter.
    @return Operation result. *)
val http_request_init_oauth2_token_revocation : nativeint -> string -> string -> string -> string -> string -> int

(**  Construct an OAuth 2.0 Token Introspection Request (RFC 7662).    Configures the provided HttpRequest object for a POST to the token   introspection endpoint.
    @param req Input parameter.
    @param introspection_endpoint_url Input parameter.
    @param token Input parameter.
    @param token_type_hint Input parameter.
    @param client_id Input parameter.
    @param client_secret Input parameter.
    @return Operation result. *)
val http_request_init_oauth2_token_introspection : nativeint -> string -> string -> string -> string -> string -> int

(**  Construct an OAuth 2.0 Authorization Request URL.    Builds the URL to redirect the user's browser to for authorization.
    @param auth_endpoint Input parameter.
    @param client_id Input parameter.
    @param response_type Input parameter.
    @param redirect_uri Input parameter.
    @param scope Input parameter.
    @param state Input parameter.
    @param code_challenge Input parameter.
    @param code_challenge_method Input parameter.
    @param out_url Input parameter.
    @return Operation result. *)
val http_oauth2_build_authorization_url : string -> string -> string -> string -> string -> string -> string -> string -> nativeint -> int

(**  Synchronous localhost server intercept for OAuth 2.0 loopback flow.    Starts a minimal HTTP server on 127.0.0.1 at the specified port, accepts   exactly one incoming connection, parses the HTTP GET request line for   query parameters ('code', 'state', 'error', 'error_description'), and   responds with the provided HTML success/failure message.
    @param port Input parameter.
    @param html_response Input parameter.
    @param out_code Input parameter.
    @param out_state Input parameter.
    @param out_error Input parameter.
    @param out_error_desc Input parameter.
    @return Operation result. *)
val http_oauth2_localhost_intercept : int -> string -> nativeint -> nativeint -> nativeint -> nativeint -> int

(**  Executes the http_response_init operation.
    @param res Input parameter.
    @return Operation result. *)
val http_response_init : nativeint -> int

(**  Executes the http_response_free operation.
    @param res Input parameter.
    @return Operation result. *)
val http_response_free : nativeint -> int

(**  Saves an HTTP response to a file.
    @param res Input parameter.
    @param path Input parameter.
    @return Operation result. *)
val http_response_save_to_file : nativeint -> string -> int

(**  Initialize parts container.
    @param parts Input parameter.
    @return Operation result. *)
val http_parts_init : nativeint -> int

(**  Free parts container contents.
    @param parts Input parameter.
    @return Operation result. *)
val http_parts_free : nativeint -> int

(**  Add a part to the request.
    @param req Input parameter.
    @param name Input parameter.
    @param filename Input parameter.
    @param content_type Input parameter.
    @param data Input parameter.
    @param data_len Input parameter.
    @return Operation result. *)
val http_request_add_part : nativeint -> string -> string -> string -> nativeint -> int -> int

(**  Add a header to the most recently added multipart part.
    @param req Input parameter.
    @param key Input parameter.
    @param value Input parameter.
    @return Operation result. *)
val http_request_add_part_header_last : nativeint -> string -> string -> int

(**  Flatten parts into a single multipart/form-data body buffer.    Generates the boundary, headers, and payload for all parts, concatenates them   into `req->body`, and sets the `Content-Type` header on `req`.   Used by transport layers that lack native multipart support or for   consistency.
    @param req Input parameter.
    @return Operation result. *)
val http_request_flatten_parts : nativeint -> int

(** C enumeration constants. *)
module CmpModality : sig
  (** Enumerator (CMP_MODALITY_SYNC_SINGLE). *)
  val cmp_modality_sync_single : int

  (** Enumerator (CMP_MODALITY_SYNC_MULTI). *)
  val cmp_modality_sync_multi : int

  (** Enumerator (CMP_MODALITY_ASYNC_SINGLE). *)
  val cmp_modality_async_single : int

  (** Enumerator (CMP_MODALITY_ASYNC_MULTI). *)
  val cmp_modality_async_multi : int

  (** Enumerator (CMP_MODALITY_GREENTHREADS). *)
  val cmp_modality_greenthreads : int

  (** Enumerator (CMP_MODALITY_MULTIPROCESS_ACTOR). *)
  val cmp_modality_multiprocess_actor : int
end

(** Integer representation of (CmpModality). *)
type cmp_modality = int

(** Foreign C struct binding. *)
type cmp_app_config = {
  modality : int32;  (** Struct member field. *)
  min_threads : int;  (** < cast from cmp_modality_t *)
  max_threads : int;  (** < minimum threads for pools *)
}

(** Queries host C `sizeof(struct CmpAppConfig)` in bytes.
    @param () Unit argument.
    @return Size of `struct CmpAppConfig` in bytes. *)
val sizeof_cmp_app_config : unit -> int

(** Queries host C `offsetof(struct CmpAppConfig, modality)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `modality`. *)
val offsetof_cmp_app_config_modality : unit -> int

(** Queries host C `offsetof(struct CmpAppConfig, min_threads)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `min_threads`. *)
val offsetof_cmp_app_config_min_threads : unit -> int

(** Queries host C `offsetof(struct CmpAppConfig, max_threads)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `max_threads`. *)
val offsetof_cmp_app_config_max_threads : unit -> int

(** Foreign C struct binding. *)
type cmp_progress_binding = {
  ui_component : nativeint;  (** Struct member field. *)
  update_progress : nativeint;  (** < Pointer to UI component state *)
  cancel_requested : int32;  (** < Callback for updating progress *)
  framework_cb : nativeint;  (** < 1 if the user closed the UI view and wants to abort *)
  context : nativeint;  (** < Generic pointer referencing framework hook *)
}

(** Queries host C `sizeof(struct CmpProgressBinding)` in bytes.
    @param () Unit argument.
    @return Size of `struct CmpProgressBinding` in bytes. *)
val sizeof_cmp_progress_binding : unit -> int

(** Queries host C `offsetof(struct CmpProgressBinding, ui_component)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `ui_component`. *)
val offsetof_cmp_progress_binding_ui_component : unit -> int

(** Queries host C `offsetof(struct CmpProgressBinding, update_progress)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `update_progress`. *)
val offsetof_cmp_progress_binding_update_progress : unit -> int

(** Queries host C `offsetof(struct CmpProgressBinding, cancel_requested)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `cancel_requested`. *)
val offsetof_cmp_progress_binding_cancel_requested : unit -> int

(** Queries host C `offsetof(struct CmpProgressBinding, framework_cb)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `framework_cb`. *)
val offsetof_cmp_progress_binding_framework_cb : unit -> int

(** Queries host C `offsetof(struct CmpProgressBinding, context)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `context`. *)
val offsetof_cmp_progress_binding_context : unit -> int

(** C typedef alias. *)
type cmp_framework_ui_hook_fn = nativeint

(**  Converts a c-multiplatform modality to a c-abstract-http modality.
    @param cmp_mod Input parameter.
    @param out_mod Input parameter.
    @return Operation result. *)
val cmp_http_modality_adapter : int32 -> nativeint -> int

(**  Injects c-multiplatform configuration into the HTTP configuration.    Applies the framework's modality and thread pool limits to the HTTP layer.
    @param cmp_config Input parameter.
    @param http_config Input parameter.
    @return Operation result. *)
val cmp_http_inject_config : cmp_app_config -> nativeint -> int

(**  Default progress callback that hooks into the CmpProgressBinding.
    @param current_bytes Input parameter.
    @param total_bytes Input parameter.
    @param user_data Input parameter.
    @return Operation result. *)
val cmp_http_progress_adapter : int -> int -> nativeint -> int

(**  Bind a `CmpProgressBinding` (progress hook + cooperative cancellation   flag) onto an `HttpRequest`.    Configures `req->on_progress`, `req->on_progress_user_data`, and   `req->cancel_token` (`&binding->cancel_requested`). Passing `binding == NULL`   detaches any active CMP binding from `req`.
    @param req Input parameter.
    @param binding Input parameter.
    @return Operation result. *)
val cmp_http_bind_request : nativeint -> nativeint -> int

(** C enumeration constants. *)
module HttpLoopEvent : sig
  (** Enumerator (HTTP_LOOP_READ). *)
  val http_loop_read : int

  (** Enumerator (HTTP_LOOP_WRITE). *)
  val http_loop_write : int

  (** Enumerator (HTTP_LOOP_ERROR). *)
  val http_loop_error : int
end

(** Integer representation of (HttpLoopEvent). *)
type http_loop_event = int

(** C enumeration constants. *)
module HttpLoopBackend : sig
  (** Enumerator (HTTP_LOOP_BACKEND_AUTO). *)
  val http_loop_backend_auto : int

  (** Enumerator (HTTP_LOOP_BACKEND_SELECT). *)
  val http_loop_backend_select : int

  (** Enumerator (HTTP_LOOP_BACKEND_EPOLL). *)
  val http_loop_backend_epoll : int

  (** Enumerator (HTTP_LOOP_BACKEND_KQUEUE). *)
  val http_loop_backend_kqueue : int

  (** Enumerator (HTTP_LOOP_BACKEND_IOCP). *)
  val http_loop_backend_iocp : int
end

(** Integer representation of (HttpLoopBackend). *)
type http_loop_backend = int

(** C typedef alias. *)
type http_loop_cb = nativeint

(** C typedef alias. *)
type http_timer_cb = nativeint

(** Foreign C struct binding. *)
type http_loop_hooks = {
  external_context : nativeint;  (** Struct member field. *)
  add_fd : nativeint;  (**  Polling Hooks *)
  mod_fd : nativeint;  (** < Register file descriptor *)
  remove_fd : nativeint;  (** < Modify file descriptor events *)
  add_timer : nativeint;  (**  Timer Hooks *)
  cancel_timer : nativeint;  (** < Register a timer *)
  wakeup : nativeint;  (**  Wakeup Hook *)
}

(** Queries host C `sizeof(struct HttpLoopHooks)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpLoopHooks` in bytes. *)
val sizeof_http_loop_hooks : unit -> int

(** Queries host C `offsetof(struct HttpLoopHooks, external_context)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `external_context`. *)
val offsetof_http_loop_hooks_external_context : unit -> int

(** Queries host C `offsetof(struct HttpLoopHooks, add_fd)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `add_fd`. *)
val offsetof_http_loop_hooks_add_fd : unit -> int

(** Queries host C `offsetof(struct HttpLoopHooks, mod_fd)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `mod_fd`. *)
val offsetof_http_loop_hooks_mod_fd : unit -> int

(** Queries host C `offsetof(struct HttpLoopHooks, remove_fd)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `remove_fd`. *)
val offsetof_http_loop_hooks_remove_fd : unit -> int

(** Queries host C `offsetof(struct HttpLoopHooks, add_timer)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `add_timer`. *)
val offsetof_http_loop_hooks_add_timer : unit -> int

(** Queries host C `offsetof(struct HttpLoopHooks, cancel_timer)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `cancel_timer`. *)
val offsetof_http_loop_hooks_cancel_timer : unit -> int

(** Queries host C `offsetof(struct HttpLoopHooks, wakeup)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `wakeup`. *)
val offsetof_http_loop_hooks_wakeup : unit -> int

(**  Initialize an event loop context using the platform's optimal backend.
    @param loop Input parameter.
    @return Operation result. *)
val http_loop_init : nativeint -> int

(**  Initialize an event loop context with an explicit I/O backend.
    @param loop Input parameter.
    @param backend Input parameter.
    @return Operation result. *)
val http_loop_init_with_backend : nativeint -> int -> int

(**  Query the active I/O multiplexing backend of an event loop.
    @param loop Input parameter.
    @param out_backend Input parameter.
    @return Operation result. *)
val http_loop_get_backend : modality_event_loop -> nativeint -> int

(**  Initialize an event loop context that proxies to an external reactor.
    @param loop Input parameter.
    @param hooks Input parameter.
    @return Operation result. *)
val http_loop_init_external : nativeint -> nativeint -> int

(**  Free an event loop context.
    @param loop Input parameter.
    @return Operation result. *)
val http_loop_free : modality_event_loop -> int

(**  Run the event loop. Mimics Node's uv_run.   Blocks until no more active handles/timers exist or stop is called.
    @param loop Input parameter.
    @return Operation result. *)
val http_loop_run : modality_event_loop -> int

(**  Run a single iteration of the event loop.   Non-blocking by default. Useful for hooking into a framework's idle phase   (e.g. cmp_run_loop).
    @param loop Input parameter.
    @return Operation result. *)
val http_loop_tick : modality_event_loop -> int

(**  Stop the event loop from running further.
    @param loop Input parameter.
    @return Operation result. *)
val http_loop_stop : modality_event_loop -> int

(**  Register a file descriptor/socket for polling.
    @param loop Input parameter.
    @param fd Input parameter.
    @param events Input parameter.
    @param cb Input parameter.
    @param user_data Input parameter.
    @return Operation result. *)
val http_loop_add_fd : modality_event_loop -> int32 -> int32 -> nativeint -> nativeint -> int

(**  Modify the polled events for a file descriptor.
    @param loop Input parameter.
    @param fd Input parameter.
    @param events Input parameter.
    @return Operation result. *)
val http_loop_mod_fd : modality_event_loop -> int32 -> int32 -> int

(**  Remove a file descriptor from polling.
    @param loop Input parameter.
    @param fd Input parameter.
    @return Operation result. *)
val http_loop_remove_fd : modality_event_loop -> int32 -> int

(**  Register a timeout using the internal min-heap.
    @param loop Input parameter.
    @param timeout_ms Input parameter.
    @param cb Input parameter.
    @param user_data Input parameter.
    @param out_timer_id Input parameter.
    @return Operation result. *)
val http_loop_add_timer : modality_event_loop -> int -> nativeint -> nativeint -> nativeint -> int

(**  Cancel a timer.
    @param loop Input parameter.
    @param timer_id Input parameter.
    @return Operation result. *)
val http_loop_cancel_timer : modality_event_loop -> int32 -> int

(**  Signal the event loop to wake up from an external thread.   Used for connecting WinHTTP's asynchronous callbacks.
    @param loop Input parameter.
    @return Operation result. *)
val http_loop_wakeup : modality_event_loop -> int

(**  Retrieve the current monotonic/wall clock timestamp in milliseconds.
    @param out_ms Input parameter.
    @return Operation result. *)
val c_abstract_http_get_time_ms : nativeint -> int

(**  Unmocked implementation of `c_abstract_http_get_time_ms`.
    @param out_ms Input parameter.
    @return Operation result. *)
val real_c_abstract_http_get_time_ms : nativeint -> int

(**  Clear the stop_requested flag on an event loop for test reuse.
    @param loop Input parameter.
    @return Operation result. *)
val abstract_http_event_loop_test_unstop : modality_event_loop -> int

(** C typedef alias. *)
type abstract_http_thread_task_cb = nativeint

(** Foreign C struct binding. *)
type abstract_http_thread_pool_hooks = {
  external_context : nativeint;  (** Struct member field. *)
  push : nativeint;  (** < Context passed to hooks *)
}

(** Queries host C `sizeof(struct AbstractHttpThreadPoolHooks)` in bytes.
    @param () Unit argument.
    @return Size of `struct AbstractHttpThreadPoolHooks` in bytes. *)
val sizeof_abstract_http_thread_pool_hooks : unit -> int

(** Queries host C `offsetof(struct AbstractHttpThreadPoolHooks, external_context)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `external_context`. *)
val offsetof_abstract_http_thread_pool_hooks_external_context : unit -> int

(** Queries host C `offsetof(struct AbstractHttpThreadPoolHooks, push)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `push`. *)
val offsetof_abstract_http_thread_pool_hooks_push : unit -> int

(**  Opaque mutex type. *)
type abstract_http_mutex = external "cdd_ocaml_abstract_http_mutex"

(** Wraps a raw C pointer address into opaque handle (abstract_http_mutex).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val abstract_http_mutex_of_ptr : nativeint -> abstract_http_mutex

(** Extracts the raw C pointer address from opaque handle (abstract_http_mutex).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val abstract_http_mutex_to_ptr : abstract_http_mutex -> nativeint

(** Checks whether opaque handle (abstract_http_mutex) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val abstract_http_mutex_is_valid : abstract_http_mutex -> bool

(**  Opaque condition variable type. *)
type abstract_http_cond = external "cdd_ocaml_abstract_http_cond"

(** Wraps a raw C pointer address into opaque handle (abstract_http_cond).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val abstract_http_cond_of_ptr : nativeint -> abstract_http_cond

(** Extracts the raw C pointer address from opaque handle (abstract_http_cond).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val abstract_http_cond_to_ptr : abstract_http_cond -> nativeint

(** Checks whether opaque handle (abstract_http_cond) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val abstract_http_cond_is_valid : abstract_http_cond -> bool

(**  Initialize a mutex.
    @param mutex Input parameter.
    @return Operation result. *)
val abstract_http_mutex_init : nativeint -> int

(**  Lock a mutex.
    @param mutex Input parameter.
    @return Operation result. *)
val abstract_http_mutex_lock : abstract_http_mutex -> int

(**  Unlock a mutex.
    @param mutex Input parameter.
    @return Operation result. *)
val abstract_http_mutex_unlock : abstract_http_mutex -> int

(**  Free a mutex wrapper.
    @param mutex Input parameter.
    @return Operation result. *)
val abstract_http_mutex_free : abstract_http_mutex -> int

(**  Initialize a condition variable.
    @param cond Input parameter.
    @return Operation result. *)
val abstract_http_cond_init : nativeint -> int

(**  Wait on a condition variable.
    @param cond Input parameter.
    @param mutex Input parameter.
    @return Operation result. *)
val abstract_http_cond_wait : abstract_http_cond -> abstract_http_mutex -> int

(**  Signal a condition variable (wake one).
    @param cond Input parameter.
    @return Operation result. *)
val abstract_http_cond_signal : abstract_http_cond -> int

(**  Broadcast a condition variable (wake all).
    @param cond Input parameter.
    @return Operation result. *)
val abstract_http_cond_broadcast : abstract_http_cond -> int

(**  Free a condition variable.
    @param cond Input parameter.
    @return Operation result. *)
val abstract_http_cond_free : abstract_http_cond -> int

(**  Initialize a thread pool.
    @param pool Input parameter.
    @param num_threads Input parameter.
    @return Operation result. *)
val abstract_http_thread_pool_init : nativeint -> int -> int

(**  Initialize a thread pool that delegates tasks to an external worker   pool.
    @param pool Input parameter.
    @param hooks Input parameter.
    @return Operation result. *)
val abstract_http_thread_pool_init_external : nativeint -> nativeint -> int

(**  Push a task to the thread pool queue.
    @param pool Input parameter.
    @param cb Input parameter.
    @param arg Input parameter.
    @return Operation result. *)
val abstract_http_thread_pool_push : abstract_http_thread_pool -> nativeint -> nativeint -> int

(**  Destroy the thread pool, waiting for tasks to complete.
    @param pool Input parameter.
    @return Operation result. *)
val abstract_http_thread_pool_free : abstract_http_thread_pool -> int

(**  Opaque structure representing a Thread Local Storage key. *)
type abstract_http_tls_key = external "cdd_ocaml_abstract_http_tls_key"

(** Wraps a raw C pointer address into opaque handle (abstract_http_tls_key).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val abstract_http_tls_key_of_ptr : nativeint -> abstract_http_tls_key

(** Extracts the raw C pointer address from opaque handle (abstract_http_tls_key).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val abstract_http_tls_key_to_ptr : abstract_http_tls_key -> nativeint

(** Checks whether opaque handle (abstract_http_tls_key) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val abstract_http_tls_key_is_valid : abstract_http_tls_key -> bool

(**  Sets a thread-local value for the given key.
    @param key Input parameter.
    @param value Input parameter.
    @return Operation result. *)
val abstract_http_tls_set : abstract_http_tls_key -> nativeint -> int

(**  Gets the thread-local value for the given key.
    @param key Input parameter.
    @param out_value Input parameter.
    @return Operation result. *)
val abstract_http_tls_get : abstract_http_tls_key -> nativeint -> int

(**  Deletes a TLS key.
    @param key Input parameter.
    @return Operation result. *)
val abstract_http_tls_key_delete : abstract_http_tls_key -> int

(**  Opaque Coroutine state. *)
type abstract_http_coroutine = external "cdd_ocaml_abstract_http_coroutine"

(** Wraps a raw C pointer address into opaque handle (abstract_http_coroutine).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val abstract_http_coroutine_of_ptr : nativeint -> abstract_http_coroutine

(** Extracts the raw C pointer address from opaque handle (abstract_http_coroutine).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val abstract_http_coroutine_to_ptr : abstract_http_coroutine -> nativeint

(** Checks whether opaque handle (abstract_http_coroutine) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val abstract_http_coroutine_is_valid : abstract_http_coroutine -> bool

(** C typedef alias. *)
type abstract_http_coroutine_cb = nativeint

(** Foreign C struct binding. *)
type abstract_http_coroutine_hooks = {
  init : nativeint;  (** Struct member field. *)
  free : nativeint;  (** < Hook for coroutine initialization *)
  resume : nativeint;  (** < Hook for coroutine destruction *)
  yield : nativeint;  (** < Hook for resuming execution *)
  is_done : nativeint;  (** < Hook for yielding execution *)
}

(** Queries host C `sizeof(struct AbstractHttpCoroutineHooks)` in bytes.
    @param () Unit argument.
    @return Size of `struct AbstractHttpCoroutineHooks` in bytes. *)
val sizeof_abstract_http_coroutine_hooks : unit -> int

(** Queries host C `offsetof(struct AbstractHttpCoroutineHooks, init)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `init`. *)
val offsetof_abstract_http_coroutine_hooks_init : unit -> int

(** Queries host C `offsetof(struct AbstractHttpCoroutineHooks, free)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `free`. *)
val offsetof_abstract_http_coroutine_hooks_free : unit -> int

(** Queries host C `offsetof(struct AbstractHttpCoroutineHooks, resume)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `resume`. *)
val offsetof_abstract_http_coroutine_hooks_resume : unit -> int

(** Queries host C `offsetof(struct AbstractHttpCoroutineHooks, yield)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `yield`. *)
val offsetof_abstract_http_coroutine_hooks_yield : unit -> int

(** Queries host C `offsetof(struct AbstractHttpCoroutineHooks, is_done)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `is_done`. *)
val offsetof_abstract_http_coroutine_hooks_is_done : unit -> int

(**  Register external coroutine hooks.
    @param hooks Input parameter.
    @return Operation result. *)
val abstract_http_coroutine_set_hooks : nativeint -> int

(**  Initialize a new coroutine.
    @param co Input parameter.
    @param stack_size Input parameter.
    @param cb Input parameter.
    @param arg Input parameter.
    @return Operation result. *)
val abstract_http_coroutine_init : nativeint -> int -> nativeint -> nativeint -> int

(**  Free resources associated with a coroutine.   Must be called after the coroutine finishes.
    @param co Input parameter.
    @return Operation result. *)
val abstract_http_coroutine_free : abstract_http_coroutine -> int

(**  Transfer execution to the coroutine.   The caller will block until the coroutine calls   `abstract_http_coroutine_yield` or finishes.
    @param co Input parameter.
    @return Operation result. *)
val abstract_http_coroutine_resume : abstract_http_coroutine -> int

(**  Yield execution back to the resumer.   MUST be called from within the currently active coroutine.
    @param () Unit argument.
    @return Operation result. *)
val abstract_http_coroutine_yield : unit -> int

(**  Check if the coroutine has finished executing.
    @param co Input parameter.
    @param out_is_done Input parameter.
    @return Operation result. *)
val abstract_http_coroutine_is_done : abstract_http_coroutine -> nativeint -> int

(** C enumeration constants. *)
module AbstractHttpMessageType : sig
  (** Enumerator (ABSTRACT_HTTP_MSG_HTTP_SEND). *)
  val abstract_http_msg_http_send : int

  (** Enumerator (ABSTRACT_HTTP_MSG_HTTP_RESPONSE). *)
  val abstract_http_msg_http_response : int

  (** Enumerator (ABSTRACT_HTTP_MSG_SHUTDOWN). *)
  val abstract_http_msg_shutdown : int

  (** Enumerator (ABSTRACT_HTTP_MSG_CUSTOM). *)
  val abstract_http_msg_custom : int
end

(** Integer representation of (AbstractHttpMessageType). *)
type abstract_http_message_type = int

(**  Opaque Actor type. *)
type abstract_http_actor = external "cdd_ocaml_abstract_http_actor"

(** Wraps a raw C pointer address into opaque handle (abstract_http_actor).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val abstract_http_actor_of_ptr : nativeint -> abstract_http_actor

(** Extracts the raw C pointer address from opaque handle (abstract_http_actor).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val abstract_http_actor_to_ptr : abstract_http_actor -> nativeint

(** Checks whether opaque handle (abstract_http_actor) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val abstract_http_actor_is_valid : abstract_http_actor -> bool

(** Foreign C struct binding. *)
type abstract_http_message = {
  type_ : int32;  (** Struct member field. *)
  payload : nativeint;  (** < The message type from AbstractHttpMessageType or custom *)
  sender : abstract_http_actor;  (** < Owned by the sender until freed by the receiver *)
  receiver : abstract_http_actor;  (** < The actor that sent this message *)
}

(** Queries host C `sizeof(struct AbstractHttpMessage)` in bytes.
    @param () Unit argument.
    @return Size of `struct AbstractHttpMessage` in bytes. *)
val sizeof_abstract_http_message : unit -> int

(** Queries host C `offsetof(struct AbstractHttpMessage, type)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `type`. *)
val offsetof_abstract_http_message_type_ : unit -> int

(** Queries host C `offsetof(struct AbstractHttpMessage, payload)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `payload`. *)
val offsetof_abstract_http_message_payload : unit -> int

(** Queries host C `offsetof(struct AbstractHttpMessage, sender)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `sender`. *)
val offsetof_abstract_http_message_sender : unit -> int

(** Queries host C `offsetof(struct AbstractHttpMessage, receiver)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `receiver`. *)
val offsetof_abstract_http_message_receiver : unit -> int

(** C typedef alias. *)
type abstract_http_actor_handler_cb = nativeint

(** Foreign C struct binding. *)
type abstract_http_actor_hooks = {
  bus_init : nativeint;  (** Struct member field. *)
  bus_free : nativeint;  (** < Hook for bus initialization *)
  bus_process : nativeint;  (** < Hook for bus destruction *)
  actor_spawn : nativeint;  (** < Hook to process messages *)
  actor_send : nativeint;  (** < Hook for spawning actors *)
  actor_get_state : nativeint;  (** < Hook for sending messages *)
  actor_get_name : nativeint;  (** < Hook for retrieving state *)
}

(** Queries host C `sizeof(struct AbstractHttpActorHooks)` in bytes.
    @param () Unit argument.
    @return Size of `struct AbstractHttpActorHooks` in bytes. *)
val sizeof_abstract_http_actor_hooks : unit -> int

(** Queries host C `offsetof(struct AbstractHttpActorHooks, bus_init)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `bus_init`. *)
val offsetof_abstract_http_actor_hooks_bus_init : unit -> int

(** Queries host C `offsetof(struct AbstractHttpActorHooks, bus_free)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `bus_free`. *)
val offsetof_abstract_http_actor_hooks_bus_free : unit -> int

(** Queries host C `offsetof(struct AbstractHttpActorHooks, bus_process)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `bus_process`. *)
val offsetof_abstract_http_actor_hooks_bus_process : unit -> int

(** Queries host C `offsetof(struct AbstractHttpActorHooks, actor_spawn)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `actor_spawn`. *)
val offsetof_abstract_http_actor_hooks_actor_spawn : unit -> int

(** Queries host C `offsetof(struct AbstractHttpActorHooks, actor_send)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `actor_send`. *)
val offsetof_abstract_http_actor_hooks_actor_send : unit -> int

(** Queries host C `offsetof(struct AbstractHttpActorHooks, actor_get_state)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `actor_get_state`. *)
val offsetof_abstract_http_actor_hooks_actor_get_state : unit -> int

(** Queries host C `offsetof(struct AbstractHttpActorHooks, actor_get_name)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `actor_get_name`. *)
val offsetof_abstract_http_actor_hooks_actor_get_name : unit -> int

(**  Register external actor hooks.
    @param hooks Input parameter.
    @return Operation result. *)
val abstract_http_actor_set_hooks : nativeint -> int

(**  Initialize a new global message bus.
    @param bus Input parameter.
    @return Operation result. *)
val abstract_http_message_bus_init : nativeint -> int

(**  Free a message bus.
    @param bus Input parameter.
    @return Operation result. *)
val abstract_http_message_bus_free : abstract_http_message_bus -> int

(**  Process all pending messages in the bus queue (run the event loop).   Non-blocking if the queue is empty unless blocked explicitly by the   implementation.
    @param bus Input parameter.
    @param out_processed Input parameter.
    @return Operation result. *)
val abstract_http_message_bus_process : abstract_http_message_bus -> nativeint -> int

(**  Spawn a new Actor and register it to the bus.
    @param bus Input parameter.
    @param name Input parameter.
    @param handler Input parameter.
    @param state Input parameter.
    @param actor Input parameter.
    @return Operation result. *)
val abstract_http_actor_spawn : abstract_http_message_bus -> string -> nativeint -> nativeint -> nativeint -> int

(**  Send a message directly to a target Actor asynchronously.
    @param bus Input parameter.
    @param msg Input parameter.
    @return Operation result. *)
val abstract_http_actor_send : abstract_http_message_bus -> nativeint -> int

(**  Retrieve the state of an actor.
    @param actor Input parameter.
    @param state Input parameter.
    @return Operation result. *)
val abstract_http_actor_get_state : abstract_http_actor -> nativeint -> int

(**  Retrieve the name of an actor.
    @param actor Input parameter.
    @param name Input parameter.
    @return Operation result. *)
val abstract_http_actor_get_name : abstract_http_actor -> nativeint -> int

(** Foreign C struct binding. *)
type abstract_http_ipc_pipe = {
  read_handle : nativeint;  (** Struct member field. *)
  write_handle : nativeint;  (** < Platform-specific read handle (e.g. fd or HANDLE) *)
}

(** Queries host C `sizeof(struct AbstractHttpIpcPipe)` in bytes.
    @param () Unit argument.
    @return Size of `struct AbstractHttpIpcPipe` in bytes. *)
val sizeof_abstract_http_ipc_pipe : unit -> int

(** Queries host C `offsetof(struct AbstractHttpIpcPipe, read_handle)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `read_handle`. *)
val offsetof_abstract_http_ipc_pipe_read_handle : unit -> int

(** Queries host C `offsetof(struct AbstractHttpIpcPipe, write_handle)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `write_handle`. *)
val offsetof_abstract_http_ipc_pipe_write_handle : unit -> int

(**  Opaque process handle. *)
type abstract_http_process = external "cdd_ocaml_abstract_http_process"

(** Wraps a raw C pointer address into opaque handle (abstract_http_process).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val abstract_http_process_of_ptr : nativeint -> abstract_http_process

(** Extracts the raw C pointer address from opaque handle (abstract_http_process).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val abstract_http_process_to_ptr : abstract_http_process -> nativeint

(** Checks whether opaque handle (abstract_http_process) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val abstract_http_process_is_valid : abstract_http_process -> bool

(** Foreign C struct binding. *)
type abstract_http_process_hooks = {
  spawn : nativeint;  (**  Hook for spawning a process *)
  wait_and_free : nativeint;  (**  Hook for waiting and freeing a process *)
  ipc_write : nativeint;  (**  Hook for IPC write *)
  ipc_read : nativeint;  (**  Hook for IPC read *)
}

(** Queries host C `sizeof(struct AbstractHttpProcessHooks)` in bytes.
    @param () Unit argument.
    @return Size of `struct AbstractHttpProcessHooks` in bytes. *)
val sizeof_abstract_http_process_hooks : unit -> int

(** Queries host C `offsetof(struct AbstractHttpProcessHooks, spawn)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `spawn`. *)
val offsetof_abstract_http_process_hooks_spawn : unit -> int

(** Queries host C `offsetof(struct AbstractHttpProcessHooks, wait_and_free)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `wait_and_free`. *)
val offsetof_abstract_http_process_hooks_wait_and_free : unit -> int

(** Queries host C `offsetof(struct AbstractHttpProcessHooks, ipc_write)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `ipc_write`. *)
val offsetof_abstract_http_process_hooks_ipc_write : unit -> int

(** Queries host C `offsetof(struct AbstractHttpProcessHooks, ipc_read)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `ipc_read`. *)
val offsetof_abstract_http_process_hooks_ipc_read : unit -> int

(**  Register external process hooks.
    @param hooks Input parameter.
    @return Operation result. *)
val abstract_http_process_set_hooks : nativeint -> int

(**  Initialize an IPC pipe pair.
    @param ipc_pipe Input parameter.
    @return Operation result. *)
val abstract_http_ipc_pipe_init : nativeint -> int

(**  Close an IPC pipe.
    @param ipc_pipe Input parameter.
    @return Operation result. *)
val abstract_http_ipc_pipe_free : nativeint -> int

(**  Spawn a child process.   The child process will execute the current executable but with a specific   internal argument flag that routes it to the worker main.
    @param proc Input parameter.
    @param parent_to_child Input parameter.
    @param child_to_parent Input parameter.
    @return Operation result. *)
val abstract_http_process_spawn : nativeint -> nativeint -> nativeint -> int

(**  Wait for a process to exit and free its handle.
    @param proc Input parameter.
    @param exit_code Input parameter.
    @return Operation result. *)
val abstract_http_process_wait_and_free : abstract_http_process -> nativeint -> int

(**  Serialize an HttpRequest into a buffer.
    @param req Input parameter.
    @param out_buf Input parameter.
    @param out_len Input parameter.
    @return Operation result. *)
val abstract_http_ipc_serialize_request : nativeint -> nativeint -> nativeint -> int

(**  Deserialize a buffer into an HttpRequest.
    @param buf Input parameter.
    @param len Input parameter.
    @param req Input parameter.
    @return Operation result. *)
val abstract_http_ipc_deserialize_request : string -> int -> nativeint -> int

(**  Serialize an HttpResponse into a buffer.
    @param res Input parameter.
    @param out_buf Input parameter.
    @param out_len Input parameter.
    @return Operation result. *)
val abstract_http_ipc_serialize_response : nativeint -> nativeint -> nativeint -> int

(**  Deserialize a buffer into an HttpResponse.
    @param buf Input parameter.
    @param len Input parameter.
    @param res Input parameter.
    @return Operation result. *)
val abstract_http_ipc_deserialize_response : string -> int -> nativeint -> int

(**  Write data to an IPC pipe endpoint securely.
    @param handle Input parameter.
    @param data Input parameter.
    @param len Input parameter.
    @return Operation result. *)
val abstract_http_ipc_write : nativeint -> nativeint -> int -> int

(**  Read data from an IPC pipe endpoint securely.
    @param handle Input parameter.
    @param data Input parameter.
    @param len Input parameter.
    @return Operation result. *)
val abstract_http_ipc_read : nativeint -> nativeint -> int -> int

(**  Initialize the global transport layer.
    @param () Unit argument.
    @return Operation result. *)
val transport_global_init : unit -> int

(**  Clean up the global transport layer.
    @param () Unit argument.
    @return Operation result. *)
val transport_global_cleanup : unit -> int

(**  Initialize a new HTTP client transport.
    @param client Input parameter.
    @return Operation result. *)
val transport_factory_init_client : nativeint -> int

(**  Clean up an HTTP client transport.
    @param client Input parameter.
    @return Operation result. *)
val transport_factory_cleanup_client : nativeint -> int

(** Foreign C struct binding. *)
type http_raw_tls_hooks = {
  provider_data : nativeint;  (**  Opaque provider context passed to `open` *)
  open_ : nativeint;  (**  Allocate and attach a TLS session to connected `sock_fd` *)
  handshake : nativeint;  (**  Drive TLS client handshake (` out_want`: 0=done, 1=read, 2=write) *)
  read : nativeint;  (**  Read decrypted bytes (` out_want`: 0=ok/eof, 1=read, 2=write) *)
  write : nativeint;  (**  Write plaintext bytes (` out_want`: 0=ok, 1=read, 2=write) *)
  close : nativeint;  (**  Shut down and free a TLS session *)
}

(** Queries host C `sizeof(struct HttpRawTlsHooks)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpRawTlsHooks` in bytes. *)
val sizeof_http_raw_tls_hooks : unit -> int

(** Queries host C `offsetof(struct HttpRawTlsHooks, provider_data)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `provider_data`. *)
val offsetof_http_raw_tls_hooks_provider_data : unit -> int

(** Queries host C `offsetof(struct HttpRawTlsHooks, open)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `open`. *)
val offsetof_http_raw_tls_hooks_open_ : unit -> int

(** Queries host C `offsetof(struct HttpRawTlsHooks, handshake)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `handshake`. *)
val offsetof_http_raw_tls_hooks_handshake : unit -> int

(** Queries host C `offsetof(struct HttpRawTlsHooks, read)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `read`. *)
val offsetof_http_raw_tls_hooks_read : unit -> int

(** Queries host C `offsetof(struct HttpRawTlsHooks, write)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `write`. *)
val offsetof_http_raw_tls_hooks_write : unit -> int

(** Queries host C `offsetof(struct HttpRawTlsHooks, close)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `close`. *)
val offsetof_http_raw_tls_hooks_close : unit -> int

(**  Initialize the global raw socket environment.
    @param () Unit argument.
    @return Operation result. *)
val http_raw_global_init : unit -> int

(**  Cleanup the global raw socket environment.
    @param () Unit argument.
    @return Operation result. *)
val http_raw_global_cleanup : unit -> int

(**  Initialize a new raw socket transport context.
    @param ctx Input parameter.
    @return Operation result. *)
val http_raw_context_init : nativeint -> int

(**  Free a raw socket transport context.
    @param ctx Input parameter.
    @return Operation result. *)
val http_raw_context_free : http_transport_context -> int

(**  Apply configuration to a raw socket transport context.
    @param ctx Input parameter.
    @param config Input parameter.
    @return Operation result. *)
val http_raw_config_apply : http_transport_context -> nativeint -> int

(**  Register or clear custom TLS hooks on a raw socket transport context.
    @param ctx Input parameter.
    @param hooks Input parameter.
    @return Operation result. *)
val http_raw_set_tls_hooks : http_transport_context -> nativeint -> int

(**  Send an HTTP request synchronously using raw sockets.
    @param ctx Input parameter.
    @param req Input parameter.
    @param res Input parameter.
    @return Operation result. *)
val http_raw_send : http_transport_context -> nativeint -> nativeint -> int

(**  Send multiple HTTP requests asynchronously using raw sockets.
    @param ctx Input parameter.
    @param loop Input parameter.
    @param reqs Input parameter.
    @param future Input parameter.
    @return Operation result. *)
val http_raw_send_multi : http_transport_context -> modality_event_loop -> nativeint -> nativeint -> int

(** C enumeration constants. *)
module C_abstract_http_ws_opcode : sig
  (** Enumerator (C_ABSTRACT_HTTP_WS_OPCODE_CONTINUATION). *)
  val c_abstract_http_ws_opcode_continuation : int

  (** Enumerator (C_ABSTRACT_HTTP_WS_OPCODE_TEXT). *)
  val c_abstract_http_ws_opcode_text : int

  (** Enumerator (C_ABSTRACT_HTTP_WS_OPCODE_BINARY). *)
  val c_abstract_http_ws_opcode_binary : int

  (** Enumerator (C_ABSTRACT_HTTP_WS_OPCODE_CLOSE). *)
  val c_abstract_http_ws_opcode_close : int

  (** Enumerator (C_ABSTRACT_HTTP_WS_OPCODE_PING). *)
  val c_abstract_http_ws_opcode_ping : int

  (** Enumerator (C_ABSTRACT_HTTP_WS_OPCODE_PONG). *)
  val c_abstract_http_ws_opcode_pong : int
end

(** Integer representation of (c_abstract_http_ws_opcode). *)
type c_abstract_http_ws_opcode = int

(** C enumeration constants. *)
module C_abstract_http_ws_state : sig
  (** Enumerator (C_ABSTRACT_HTTP_WS_STATE_CONNECTING). *)
  val c_abstract_http_ws_state_connecting : int

  (** Enumerator (C_ABSTRACT_HTTP_WS_STATE_OPEN). *)
  val c_abstract_http_ws_state_open : int

  (** Enumerator (C_ABSTRACT_HTTP_WS_STATE_CLOSING). *)
  val c_abstract_http_ws_state_closing : int

  (** Enumerator (C_ABSTRACT_HTTP_WS_STATE_CLOSED). *)
  val c_abstract_http_ws_state_closed : int
end

(** Integer representation of (c_abstract_http_ws_state). *)
type c_abstract_http_ws_state = int

(** Foreign C struct binding. *)
type c_abstract_http_ws_event = {
  opcode : int;  (** Struct member field. *)
  payload : bytes;  (** < Frame opcode *)
  payload_len : int;  (** < Pointer to payload data *)
  is_fin : int32;  (** < Length of payload data *)
}

(** Queries host C `sizeof(struct c_abstract_http_ws_event)` in bytes.
    @param () Unit argument.
    @return Size of `struct c_abstract_http_ws_event` in bytes. *)
val sizeof_c_abstract_http_ws_event : unit -> int

(** Queries host C `offsetof(struct c_abstract_http_ws_event, opcode)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `opcode`. *)
val offsetof_c_abstract_http_ws_event_opcode : unit -> int

(** Queries host C `offsetof(struct c_abstract_http_ws_event, payload)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `payload`. *)
val offsetof_c_abstract_http_ws_event_payload : unit -> int

(** Queries host C `offsetof(struct c_abstract_http_ws_event, payload_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `payload_len`. *)
val offsetof_c_abstract_http_ws_event_payload_len : unit -> int

(** Queries host C `offsetof(struct c_abstract_http_ws_event, is_fin)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `is_fin`. *)
val offsetof_c_abstract_http_ws_event_is_fin : unit -> int

(** Foreign C struct binding. *)
type c_abstract_http_ws_config = {
  custom_headers : nativeint;  (** Struct member field. *)
  subprotocols : string;  (** < Null-terminated array of custom headers *)
  masking_preference : int32;  (** < Comma-separated list of subprotocols *)
}

(** Queries host C `sizeof(struct c_abstract_http_ws_config)` in bytes.
    @param () Unit argument.
    @return Size of `struct c_abstract_http_ws_config` in bytes. *)
val sizeof_c_abstract_http_ws_config : unit -> int

(** Queries host C `offsetof(struct c_abstract_http_ws_config, custom_headers)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `custom_headers`. *)
val offsetof_c_abstract_http_ws_config_custom_headers : unit -> int

(** Queries host C `offsetof(struct c_abstract_http_ws_config, subprotocols)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `subprotocols`. *)
val offsetof_c_abstract_http_ws_config_subprotocols : unit -> int

(** Queries host C `offsetof(struct c_abstract_http_ws_config, masking_preference)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `masking_preference`. *)
val offsetof_c_abstract_http_ws_config_masking_preference : unit -> int

(** C typedef alias. *)
type c_abstract_http_ws_on_message = nativeint

(** C typedef alias. *)
type c_abstract_http_ws_on_error = nativeint

(** C typedef alias. *)
type c_abstract_http_ws_on_close = nativeint

(**  Initialize a WebSocket request.
    @param req Input parameter.
    @param config Input parameter.
    @return Operation result. *)
val c_abstract_http_ws_init : nativeint -> nativeint -> int

(**  Run a blocking loop to read WebSocket frames for the given connection.
    @param client Input parameter.
    @param req Input parameter.
    @param on_msg Input parameter.
    @param on_err Input parameter.
    @param on_close Input parameter.
    @param user_data Input parameter.
    @param exit_flag Input parameter.
    @return Operation result. *)
val c_abstract_http_ws_sync_read_loop : nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> int

(**  Perform an HTTP/1.1 `101 Switching Protocols` WebSocket handshake,   detach persistent ownership of the upgraded non-blocking socket, and   register full-duplex frame read/write handlers on `client->loop`.
    @param client Input parameter.
    @param req Input parameter.
    @param on_msg Input parameter.
    @param on_err Input parameter.
    @param on_close Input parameter.
    @param user_data Input parameter.
    @return Operation result. *)
val c_abstract_http_ws_async_connect : nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> int

(**  Register a WebSocket connection with the underlying transport's   asynchronous event loop (or thread pool fallback).
    @param client Input parameter.
    @param req Input parameter.
    @param on_msg Input parameter.
    @param on_err Input parameter.
    @param on_close Input parameter.
    @param user_data Input parameter.
    @return Operation result. *)
val c_abstract_http_ws_async_register : nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> int

(**  Queue a WebSocket frame to be sent asynchronously or from a thread   pool.
    @param req Input parameter.
    @param opcode Input parameter.
    @param payload Input parameter.
    @param len Input parameter.
    @return Operation result. *)
val c_abstract_http_ws_send_async : nativeint -> int -> bytes -> int -> int

(**  Send a WebSocket frame.
    @param req Input parameter.
    @param opcode Input parameter.
    @param payload Input parameter.
    @param len Input parameter.
    @return Operation result. *)
val c_abstract_http_ws_send : nativeint -> int -> bytes -> int -> int

(**  Close a WebSocket connection.
    @param req Input parameter.
    @param status_code Input parameter.
    @return Operation result. *)
val c_abstract_http_ws_close : nativeint -> int32 -> int

(**  Register or clear custom TLS hooks on a WebSocket request for `wss://`   connections.    When (@)p hooks is NULL, `wss://` connections fall back to the library's   default TLS provider (`c_abstract_http_get_default_tls_hooks`).
    @param req Input parameter.
    @param hooks Input parameter.
    @return Operation result. *)
val c_abstract_http_ws_set_tls_hooks : nativeint -> nativeint -> int

(**  Free WebSocket stream resources attached to an HTTP request.
    @param req Input parameter.
    @return Operation result. *)
val c_abstract_http_ws_free : nativeint -> int

(** C enumeration constants. *)
module C_abstract_http_sse_state : sig
  (** Enumerator (C_ABSTRACT_HTTP_SSE_STATE_CONNECTING). *)
  val c_abstract_http_sse_state_connecting : int

  (** Enumerator (C_ABSTRACT_HTTP_SSE_STATE_CONNECTED). *)
  val c_abstract_http_sse_state_connected : int

  (** Enumerator (C_ABSTRACT_HTTP_SSE_STATE_RECONNECTING). *)
  val c_abstract_http_sse_state_reconnecting : int

  (** Enumerator (C_ABSTRACT_HTTP_SSE_STATE_CLOSED). *)
  val c_abstract_http_sse_state_closed : int
end

(** Integer representation of (c_abstract_http_sse_state). *)
type c_abstract_http_sse_state = int

(** Foreign C struct binding. *)
type c_abstract_http_sse_event = {
  id : string;  (** Struct member field. *)
  event : string;  (** < Event ID, or NULL if none *)
  data : string;  (** < Event type (e.g., "message") *)
  data_len : int;  (** < Event data payload *)
}

(** Queries host C `sizeof(struct c_abstract_http_sse_event)` in bytes.
    @param () Unit argument.
    @return Size of `struct c_abstract_http_sse_event` in bytes. *)
val sizeof_c_abstract_http_sse_event : unit -> int

(** Queries host C `offsetof(struct c_abstract_http_sse_event, id)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `id`. *)
val offsetof_c_abstract_http_sse_event_id : unit -> int

(** Queries host C `offsetof(struct c_abstract_http_sse_event, event)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `event`. *)
val offsetof_c_abstract_http_sse_event_event : unit -> int

(** Queries host C `offsetof(struct c_abstract_http_sse_event, data)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `data`. *)
val offsetof_c_abstract_http_sse_event_data : unit -> int

(** Queries host C `offsetof(struct c_abstract_http_sse_event, data_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `data_len`. *)
val offsetof_c_abstract_http_sse_event_data_len : unit -> int

(** Foreign C struct binding. *)
type c_abstract_http_sse_config = {
  last_event_id : string;  (** Struct member field. *)
  retry_timeout_ms : int32;  (** < Optional Last-Event-ID for resuming streams *)
}

(** Queries host C `sizeof(struct c_abstract_http_sse_config)` in bytes.
    @param () Unit argument.
    @return Size of `struct c_abstract_http_sse_config` in bytes. *)
val sizeof_c_abstract_http_sse_config : unit -> int

(** Queries host C `offsetof(struct c_abstract_http_sse_config, last_event_id)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `last_event_id`. *)
val offsetof_c_abstract_http_sse_config_last_event_id : unit -> int

(** Queries host C `offsetof(struct c_abstract_http_sse_config, retry_timeout_ms)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `retry_timeout_ms`. *)
val offsetof_c_abstract_http_sse_config_retry_timeout_ms : unit -> int

(** C typedef alias. *)
type c_abstract_http_sse_on_event = nativeint

(** C typedef alias. *)
type c_abstract_http_sse_on_error = nativeint

(** C typedef alias. *)
type c_abstract_http_sse_on_close = nativeint

(**  Initialize an SSE stream request.
    @param req Input parameter.
    @param config Input parameter.
    @return Operation result. *)
val c_abstract_http_sse_init : nativeint -> nativeint -> int

(**  Run a blocking loop to read SSE events for the given connection.
    @param client Input parameter.
    @param req Input parameter.
    @param on_evt Input parameter.
    @param on_err Input parameter.
    @param on_close Input parameter.
    @param user_data Input parameter.
    @param exit_flag Input parameter.
    @return Operation result. *)
val c_abstract_http_sse_sync_read_loop : nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> int

(**  Register an SSE connection with the underlying transport's   asynchronous event loop.
    @param client Input parameter.
    @param req Input parameter.
    @param on_evt Input parameter.
    @param on_err Input parameter.
    @param on_close Input parameter.
    @param user_data Input parameter.
    @return Operation result. *)
val c_abstract_http_sse_async_register : nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> int

(**  Clean up internal SSE resources attached to an HttpRequest.
    @param req Input parameter.
    @return Operation result. *)
val c_abstract_http_sse_free : nativeint -> int

(**  Initialize global Apple networking environment.
    @param () Unit argument.
    @return Operation result. *)
val http_apple_global_init : unit -> int

(**  Cleanup global Apple networking environment.
    @param () Unit argument.
    @return Operation result. *)
val http_apple_global_cleanup : unit -> int

(**  Create a new Apple-backed transport context.
    @param ctx Input parameter.
    @return Operation result. *)
val http_apple_context_init : nativeint -> int

(**  Free the transport context.
    @param ctx Input parameter.
    @return Operation result. *)
val http_apple_context_free : http_transport_context -> int

(**  Apply configuration settings to the Apple session.
    @param ctx Input parameter.
    @param config Input parameter.
    @return Operation result. *)
val http_apple_config_apply : http_transport_context -> nativeint -> int

(**  Select between the modern NSURLSession C-bridge and legacy CFStream.    When compiled with `MACOSX_DEPLOYMENT_TARGET >= 10.11`, deprecated   `CFReadStreamCreateForHTTPRequest` APIs are omitted at compile time and   attempting to disable `NSURLSession` returns `C_ABSTRACT_HTTP_ERR_NOTSUP`.
    @param ctx Input parameter.
    @param enabled Input parameter.
    @return Operation result. *)
val http_apple_set_use_nsurlsession : http_transport_context -> int32 -> int

(**  The send implementation for Apple.
    @param ctx Input parameter.
    @param req Input parameter.
    @param res Input parameter.
    @return Operation result. *)
val http_apple_send : http_transport_context -> nativeint -> nativeint -> int

(**  The send_multi implementation for Apple.   Matches `http_send_multi_fn` signature.
    @param ctx Input parameter.
    @param loop Input parameter.
    @param multi Input parameter.
    @param futures Input parameter.
    @return Operation result. *)
val http_apple_send_multi : http_transport_context -> modality_event_loop -> nativeint -> nativeint -> int

