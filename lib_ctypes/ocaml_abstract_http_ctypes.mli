(** Auto-generated OCaml Ctypes interface for c_abstract_http_bundle *)

open Ctypes

(** Opens the shared foreign library handle.
    @param () Unit trigger.
    @return Loaded dynamic library handle. *)
val _open_lib : unit -> Dl.library

(** Built-in FFI error struct tag. *)
type cdd_ffi_error_t

(** Ctypes descriptor for cdd_ffi_error_t. *)
val cdd_ffi_error_t : cdd_ffi_error_t structure typ

(** Error status code field. *)
val cdd_ffi_error_t_code : (int, cdd_ffi_error_t structure) field

(** Optional error message field. *)
val cdd_ffi_error_t_message : (string option, cdd_ffi_error_t structure) field

(** Foreign C declaration. *)
module C_abstract_http_error : sig
  (** Enumerator constant. *)
  val c_abstract_http_success : int

  (** Enumerator constant. *)
  val c_abstract_http_err_inval : int

  (** Enumerator constant. *)
  val c_abstract_http_err_nomem : int

  (** Enumerator constant. *)
  val c_abstract_http_err_io : int

  (** Enumerator constant. *)
  val c_abstract_http_err_notsup : int

  (** Enumerator constant. *)
  val c_abstract_http_err_timeout : int

  (** Enumerator constant. *)
  val c_abstract_http_err_syscall : int

  (** Enumerator constant. *)
  val c_abstract_http_err_ws_framing : int

  (** Enumerator constant. *)
  val c_abstract_http_err_ws_handshake : int

  (** Enumerator constant. *)
  val c_abstract_http_err_sse_parse : int

  (** Enumerator constant. *)
  val c_abstract_http_err_sse_oom : int

  (** Enumerator constant. *)
  val c_abstract_http_err_ws_closed : int

  (** Host compile-time constant probe for c_abstract_http_err_acces.
      @param () Unit argument.
      @return Host C enumerator value. *)
  val c_abstract_http_err_acces_const : unit -> int

  (** Enumerator constant. *)
  val c_abstract_http_err_acces : int

  (** Host compile-time constant probe for c_abstract_http_err_exist.
      @param () Unit argument.
      @return Host C enumerator value. *)
  val c_abstract_http_err_exist_const : unit -> int

  (** Enumerator constant. *)
  val c_abstract_http_err_exist : int

  (** Host compile-time constant probe for c_abstract_http_err_loop.
      @param () Unit argument.
      @return Host C enumerator value. *)
  val c_abstract_http_err_loop_const : unit -> int

  (** Enumerator constant. *)
  val c_abstract_http_err_loop : int

  (** Enumerator constant. *)
  val c_abstract_http_err_msgsize : int

  (** Host compile-time constant probe for c_abstract_http_err_connrefused.
      @param () Unit argument.
      @return Host C enumerator value. *)
  val c_abstract_http_err_connrefused_const : unit -> int

  (** Enumerator constant. *)
  val c_abstract_http_err_connrefused : int

  (** Host compile-time constant probe for c_abstract_http_err_hostunreach.
      @param () Unit argument.
      @return Host C enumerator value. *)
  val c_abstract_http_err_hostunreach_const : unit -> int

  (** Enumerator constant. *)
  val c_abstract_http_err_hostunreach : int

  (** Host compile-time constant probe for c_abstract_http_err_canceled.
      @param () Unit argument.
      @return Host C enumerator value. *)
  val c_abstract_http_err_canceled_const : unit -> int

  (** Enumerator constant. *)
  val c_abstract_http_err_canceled : int

  (** Polymorphic variant representation. *)
  type t = [
    | `C_ABSTRACT_HTTP_SUCCESS  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_INVAL  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_NOMEM  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_IO  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_NOTSUP  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_TIMEOUT  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_SYSCALL  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_WS_FRAMING  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_WS_HANDSHAKE  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_SSE_PARSE  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_SSE_OOM  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_WS_CLOSED  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_ACCES  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_EXIST  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_LOOP  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_MSGSIZE  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_CONNREFUSED  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_HOSTUNREACH  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_ERR_CANCELED  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type c_abstract_http_error = C_abstract_http_error.t

(** Ctypes view for c_abstract_http_error. *)
val c_abstract_http_error : c_abstract_http_error typ

(** Foreign C declaration. *)
module HttpMethod : sig
  (** Enumerator constant. *)
  val http_get : int

  (** Enumerator constant. *)
  val http_post : int

  (** Enumerator constant. *)
  val http_put : int

  (** Enumerator constant. *)
  val http_delete : int

  (** Enumerator constant. *)
  val http_patch : int

  (** Enumerator constant. *)
  val http_head : int

  (** Enumerator constant. *)
  val http_options : int

  (** Enumerator constant. *)
  val http_trace : int

  (** Enumerator constant. *)
  val http_query : int

  (** Enumerator constant. *)
  val http_connect : int

  (** Polymorphic variant representation. *)
  type t = [
    | `HTTP_GET  (** Enumerator tag. *)
    | `HTTP_POST  (** Enumerator tag. *)
    | `HTTP_PUT  (** Enumerator tag. *)
    | `HTTP_DELETE  (** Enumerator tag. *)
    | `HTTP_PATCH  (** Enumerator tag. *)
    | `HTTP_HEAD  (** Enumerator tag. *)
    | `HTTP_OPTIONS  (** Enumerator tag. *)
    | `HTTP_TRACE  (** Enumerator tag. *)
    | `HTTP_QUERY  (** Enumerator tag. *)
    | `HTTP_CONNECT  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type http_method = HttpMethod.t

(** Ctypes view for http_method. *)
val http_method : http_method typ

(** Foreign C declaration. *)
module HttpRetryPolicy : sig
  (** Enumerator constant. *)
  val http_retry_none : int

  (** Enumerator constant. *)
  val http_retry_linear : int

  (** Enumerator constant. *)
  val http_retry_exponential : int

  (** Polymorphic variant representation. *)
  type t = [
    | `HTTP_RETRY_NONE  (** Enumerator tag. *)
    | `HTTP_RETRY_LINEAR  (** Enumerator tag. *)
    | `HTTP_RETRY_EXPONENTIAL  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type http_retry_policy = HttpRetryPolicy.t

(** Ctypes view for http_retry_policy. *)
val http_retry_policy : http_retry_policy typ

(** Foreign C declaration. *)
type http_header

(** Ctypes structure descriptor for http_header. *)
val http_header : http_header structure typ

(** Struct field descriptor. *)
val http_header_key : (char ptr, http_header structure) field

(** < Header name (allocated) *)
val http_header_value : (char ptr, http_header structure) field

(** Foreign C declaration. *)
type http_headers

(** Ctypes structure descriptor for http_headers. *)
val http_headers : http_headers structure typ

(** Struct field descriptor. *)
val http_headers_headers : (http_header structure ptr, http_headers structure) field

(** < Dynamic array of headers *)
val http_headers_count : (Unsigned.size_t, http_headers structure) field

(** < Number of headers used *)
val http_headers_capacity : (Unsigned.size_t, http_headers structure) field

(** Foreign C declaration. *)
type http_part

(** Ctypes structure descriptor for http_part. *)
val http_part : http_part structure typ

(** Struct field descriptor. *)
val http_part_name : (char ptr, http_part structure) field

(** < Form field name *)
val http_part_filename : (char ptr, http_part structure) field

(** < Filename (optional, implies file upload) *)
val http_part_content_type : (char ptr, http_part structure) field

(** < Content-Type of the part (e.g. "application/json"),                          optional *)
val http_part_headers : (http_headers structure, http_part structure) field

(** < Optional per-part headers *)
val http_part_data : (unit ptr, http_part structure) field

(** < Pointer to data buffer *)
val http_part_data_len : (Unsigned.size_t, http_part structure) field

(** Foreign C declaration. *)
type http_parts

(** Ctypes structure descriptor for http_parts. *)
val http_parts : http_parts structure typ

(** Struct field descriptor. *)
val http_parts_parts : (http_part structure ptr, http_parts structure) field

(** < Dynamic array of parts *)
val http_parts_count : (Unsigned.size_t, http_parts structure) field

(** < Number of parts used *)
val http_parts_capacity : (Unsigned.size_t, http_parts structure) field

(** Foreign C declaration. *)
type http_on_chunk_fn = (unit ptr -> unit ptr -> Unsigned.size_t -> unit ptr)

(** Ctypes descriptor for http_on_chunk_fn. *)
val http_on_chunk_fn : http_on_chunk_fn typ

(** Foreign C declaration. *)
type c_abstract_http_error_t = c_abstract_http_error

(** Ctypes descriptor for c_abstract_http_error_t. *)
val c_abstract_http_error_t : c_abstract_http_error_t typ

(** Foreign C declaration. *)
type http_read_chunk_fn = (unit ptr -> unit ptr -> Unsigned.size_t -> Unsigned.size_t ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for http_read_chunk_fn. *)
val http_read_chunk_fn : http_read_chunk_fn typ

(** Foreign C declaration. *)
type http_on_progress_fn = (Unsigned.size_t -> Unsigned.size_t -> unit ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for http_on_progress_fn. *)
val http_on_progress_fn : http_on_progress_fn typ

(** Foreign C declaration. *)
type http_request

(** Ctypes structure descriptor for http_request. *)
val http_request : http_request structure typ

(** Struct field descriptor. *)
val http_request_url : (char ptr, http_request structure) field

(** < Full destination URL *)
val http_request_method_ : (http_method, http_request structure) field

(** < HTTP Verb *)
val http_request_headers : (http_headers structure, http_request structure) field

(** < Request headers *)
val http_request_body : (unit ptr, http_request structure) field

(** < Raw body payload (mutually exclusive with parts generally,                  but flattened parts end up here) *)
val http_request_body_len : (Unsigned.size_t, http_request structure) field

(** < Length of raw body *)
val http_request_parts : (http_parts structure, http_request structure) field

(** < Multipart segments (if any) *)
val http_request_on_chunk : (http_on_chunk_fn, http_request structure) field

(** < Optional callback for streaming response bodies *)
val http_request_on_chunk_user_data : (unit ptr, http_request structure) field

(** < User data passed to the on_chunk callback *)
val http_request_read_chunk : (http_read_chunk_fn, http_request structure) field

(** < Optional callback for streaming request bodies *)
val http_request_read_chunk_user_data : (unit ptr, http_request structure) field

(** < User data for the read_chunk callback *)
val http_request_expected_body_len : (Unsigned.size_t, http_request structure) field

(** < Expected total upload size (set to 0 for                                  unknown/chunked) *)
val http_request_on_progress : (http_on_progress_fn, http_request structure) field

(** < Optional upload/download progress callback *)
val http_request_on_progress_user_data : (unit ptr, http_request structure) field

(** < User data passed to on_progress *)
val http_request_cancel_token : (int32 ptr, http_request structure) field

(** < Optional cooperative cancellation flag                                        (non-zero aborts) *)
val http_request_ws_ctx : (unit ptr, http_request structure) field

(** < Opaque WebSocket stream context *)
val http_request_sse_ctx : (unit ptr, http_request structure) field

(** Foreign C declaration. *)
type http_response

(** Ctypes structure descriptor for http_response. *)
val http_response : http_response structure typ

(** Struct field descriptor. *)
val http_response_status_code : (int32, http_response structure) field

(** < HTTP Status Code (e.g. 200, 404) *)
val http_response_headers : (http_headers structure, http_response structure) field

(** < Response Headers *)
val http_response_body : (unit ptr, http_response structure) field

(** < Response Body Payload *)
val http_response_body_len : (Unsigned.size_t, http_response structure) field

(** Foreign C declaration. *)
type http_cookie

(** Ctypes structure descriptor for http_cookie. *)
val http_cookie : http_cookie structure typ

(** Struct field descriptor. *)
val http_cookie_name : (char ptr, http_cookie structure) field

(** < Cookie name (allocated) *)
val http_cookie_value : (char ptr, http_cookie structure) field

(** < Cookie value (allocated) *)
val http_cookie_domain : (char ptr, http_cookie structure) field

(** < Domain attribute (allocated, optional) *)
val http_cookie_path : (char ptr, http_cookie structure) field

(** < Path attribute (allocated, optional) *)
val http_cookie_same_site : (char ptr, http_cookie structure) field

(** < SameSite attribute (allocated, optional) *)
val http_cookie_expires : (unit ptr, http_cookie structure) field

(** < Expiration timestamp (unix epoch), 0 if session cookie *)
val http_cookie_secure : (int32, http_cookie structure) field

(** < Secure flag (1 = true, 0 = false) *)
val http_cookie_http_only : (int32, http_cookie structure) field

(** Foreign C declaration. *)
type http_cookie_jar

(** Ctypes structure descriptor for http_cookie_jar. *)
val http_cookie_jar : http_cookie_jar structure typ

(** Struct field descriptor. *)
val http_cookie_jar_cookies : (http_cookie structure ptr, http_cookie_jar structure) field

(** < Dynamic array of cookies *)
val http_cookie_jar_count : (Unsigned.size_t, http_cookie_jar structure) field

(** < Number of cookies stored *)
val http_cookie_jar_capacity : (Unsigned.size_t, http_cookie_jar structure) field

(** Foreign C declaration. *)
module ExecutionModality : sig
  (** Enumerator constant. *)
  val modality_sync : int

  (** Enumerator constant. *)
  val modality_async : int

  (** Enumerator constant. *)
  val modality_thread_pool : int

  (** Enumerator constant. *)
  val modality_multiprocess : int

  (** Enumerator constant. *)
  val modality_greenthread : int

  (** Enumerator constant. *)
  val modality_message_passing : int

  (** Polymorphic variant representation. *)
  type t = [
    | `MODALITY_SYNC  (** Enumerator tag. *)
    | `MODALITY_ASYNC  (** Enumerator tag. *)
    | `MODALITY_THREAD_POOL  (** Enumerator tag. *)
    | `MODALITY_MULTIPROCESS  (** Enumerator tag. *)
    | `MODALITY_GREENTHREAD  (** Enumerator tag. *)
    | `MODALITY_MESSAGE_PASSING  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type execution_modality = ExecutionModality.t

(** Ctypes view for execution_modality. *)
val execution_modality : execution_modality typ

(** Foreign C declaration. *)
type modality_context

(** Ctypes structure descriptor for modality_context. *)
val modality_context : modality_context structure typ

(** Struct field descriptor. *)
val modality_context_modality : (execution_modality, modality_context structure) field

(** < The specific modality selected *)
val modality_context_internal_ctx : (unit ptr, modality_context structure) field

(** Foreign C declaration. *)
type http_future

(** Ctypes structure descriptor for http_future. *)
val http_future : http_future structure typ

(** Struct field descriptor. *)
val http_future_is_ready : (int32, http_future structure) field

(** < 1 if completed, 0 otherwise *)
val http_future_error_code : (int32, http_future structure) field

(** < Error code if request failed *)
val http_future_response : (http_response structure ptr, http_future structure) field

(** < The resulting response, if successful *)
val http_future_internal_state : (unit ptr, http_future structure) field

(** Foreign C declaration. *)
type http_multi_request

(** Ctypes structure descriptor for http_multi_request. *)
val http_multi_request : http_multi_request structure typ

(** Struct field descriptor. *)
val http_multi_request_requests : (http_request structure ptr ptr, http_multi_request structure) field

(** < Array of pointers to requests *)
val http_multi_request_count : (Unsigned.size_t, http_multi_request structure) field

(** < Number of requests *)
val http_multi_request_capacity : (Unsigned.size_t, http_multi_request structure) field

(** Foreign C declaration. *)
module HttpVersion : sig
  (** Enumerator constant. *)
  val http_version_default : int

  (** Enumerator constant. *)
  val http_version_1_0 : int

  (** Enumerator constant. *)
  val http_version_1_1 : int

  (** Enumerator constant. *)
  val http_version_2 : int

  (** Enumerator constant. *)
  val http_version_3 : int

  (** Enumerator constant. *)
  val http_version_any : int

  (** Polymorphic variant representation. *)
  type t = [
    | `HTTP_VERSION_DEFAULT  (** Enumerator tag. *)
    | `HTTP_VERSION_1_0  (** Enumerator tag. *)
    | `HTTP_VERSION_1_1  (** Enumerator tag. *)
    | `HTTP_VERSION_2  (** Enumerator tag. *)
    | `HTTP_VERSION_3  (** Enumerator tag. *)
    | `HTTP_VERSION_ANY  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type http_version = HttpVersion.t

(** Ctypes view for http_version. *)
val http_version : http_version typ

(** Foreign C declaration. *)
module HttpTlsVersion : sig
  (** Enumerator constant. *)
  val http_tls_version_default : int

  (** Enumerator constant. *)
  val http_tls_version_1_0 : int

  (** Enumerator constant. *)
  val http_tls_version_1_1 : int

  (** Enumerator constant. *)
  val http_tls_version_1_2 : int

  (** Enumerator constant. *)
  val http_tls_version_1_3 : int

  (** Enumerator constant. *)
  val http_tls_version_any : int

  (** Polymorphic variant representation. *)
  type t = [
    | `HTTP_TLS_VERSION_DEFAULT  (** Enumerator tag. *)
    | `HTTP_TLS_VERSION_1_0  (** Enumerator tag. *)
    | `HTTP_TLS_VERSION_1_1  (** Enumerator tag. *)
    | `HTTP_TLS_VERSION_1_2  (** Enumerator tag. *)
    | `HTTP_TLS_VERSION_1_3  (** Enumerator tag. *)
    | `HTTP_TLS_VERSION_ANY  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type http_tls_version = HttpTlsVersion.t

(** Ctypes view for http_tls_version. *)
val http_tls_version : http_tls_version typ

(** Foreign C declaration. *)
type http_config

(** Ctypes structure descriptor for http_config. *)
val http_config : http_config structure typ

(** Struct field descriptor. *)
val http_config_timeout_ms : (unit ptr, http_config structure) field

(** < General timeout in milliseconds *)
val http_config_connect_timeout_ms : (unit ptr, http_config structure) field

(** < Connect timeout in milliseconds (0 to use                               timeout_ms) *)
val http_config_read_timeout_ms : (unit ptr, http_config structure) field

(** < Receive/Read timeout in milliseconds (0 to use                               timeout_ms) *)
val http_config_write_timeout_ms : (unit ptr, http_config structure) field

(** < Send/Write timeout in milliseconds (0 to use                               timeout_ms) *)
val http_config_verify_peer : (int32, http_config structure) field

(** < 1 to verify SSL peer, 0 to ignore *)
val http_config_verify_host : (int32, http_config structure) field

(** < 1 to verify SSL host, 0 to ignore *)
val http_config_follow_redirects : (int32, http_config structure) field

(** < 1 to automatically follow 3xx redirects, 0 to                               disable *)
val http_config_user_agent : (char ptr, http_config structure) field

(** < Custom User-Agent string *)
val http_config_proxy_url : (char ptr, http_config structure) field

(** < Proxy URL (e.g. "http://10.0.0.1:8080") *)
val http_config_proxy_username : (char ptr, http_config structure) field

(** < Proxy basic auth username (optional) *)
val http_config_proxy_password : (char ptr, http_config structure) field

(** < Proxy basic auth password (optional) *)
val http_config_retry_count : (int32, http_config structure) field

(** < Max retries on failure (default 0) *)
val http_config_retry_policy : (http_retry_policy, http_config structure) field

(** < Backoff strategy *)
val http_config_cookie_jar : (http_cookie_jar structure ptr, http_config structure) field

(** < Optional shared cookie jar for                                         persistence across requests *)
val http_config_modality : (execution_modality, http_config structure) field

(** < Execution paradigm *)
val http_config_min_threads : (Unsigned.size_t, http_config structure) field

(** < Min threads for thread pool modality *)
val http_config_max_threads : (Unsigned.size_t, http_config structure) field

(** < Max threads for thread pool modality *)
val http_config_version_mask : (Unsigned.uint32, http_config structure) field

(** < Preferred HTTP version(s) (bitmask of enum                                     HttpVersion) *)
val http_config_tls_version_mask : (Unsigned.uint32, http_config structure) field

(** < Allowed TLS version(s) (bitmask of enum                                     HttpTlsVersion) *)
val http_config_http3_fallback : (int32, http_config structure) field

(** < 1 to fallback to HTTP/1.1/2 if HTTP/3 fails, 0                                otherwise *)
val http_config_ca_path : (char ptr, http_config structure) field

(** < Optional PEM/DER CA bundle file path *)
val http_config_ca_buffer : (Unsigned.uint8 ptr, http_config structure) field

(** < Optional in-memory PEM/DER CA certificate *)
val http_config_ca_buffer_len : (Unsigned.size_t, http_config structure) field

(** < Byte length of ca_buffer *)
val http_config_client_cert_path : (char ptr, http_config structure) field

(** < Optional mTLS client certificate path *)
val http_config_client_key_path : (char ptr, http_config structure) field

(** < Optional mTLS client private key path *)
val http_config_cert_pin_sha256 : (char ptr, http_config structure) field

(** < Optional SHA-256 SPKI pin (sha256//b64 or hex) *)
val http_config_keep_alive_enabled : (int32, http_config structure) field

(** < 1 to enable HTTP/1.1 keep-alive connection                              pooling, 0 to close per request *)
val http_config_keep_alive_idle_ms : (unit ptr, http_config structure) field

(** < Max idle lifetime in ms for pooled connections                               (0 for backend default) *)
val http_config_max_idle_conns : (Unsigned.size_t, http_config structure) field

(**  Opaque structure representing the transport backend context. *)
type http_transport_context

(** Ctypes structure descriptor for http_transport_context. *)
val http_transport_context : http_transport_context structure typ

(** Foreign C declaration. *)
type http_send_fn = (http_transport_context structure ptr -> http_request structure ptr -> http_response structure ptr ptr -> unit ptr)

(** Ctypes descriptor for http_send_fn. *)
val http_send_fn : http_send_fn typ

(**  Opaque structure representing the asynchronous event loop. *)
type modality_event_loop

(** Ctypes structure descriptor for modality_event_loop. *)
val modality_event_loop : modality_event_loop structure typ

(** Foreign C declaration. *)
type http_send_multi_fn = (http_transport_context structure ptr -> modality_event_loop structure ptr -> http_multi_request structure ptr -> http_future structure ptr ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for http_send_multi_fn. *)
val http_send_multi_fn : http_send_multi_fn typ

(**  Opaque structure representing the thread pool. *)
type abstract_http_thread_pool

(** Ctypes structure descriptor for abstract_http_thread_pool. *)
val abstract_http_thread_pool : abstract_http_thread_pool structure typ

(**  Opaque structure representing the actor message bus. *)
type abstract_http_message_bus

(** Ctypes structure descriptor for abstract_http_message_bus. *)
val abstract_http_message_bus : abstract_http_message_bus structure typ

(** Foreign C declaration. *)
type http_client

(** Ctypes structure descriptor for http_client. *)
val http_client : http_client structure typ

(** Struct field descriptor. *)
val http_client_transport : (http_transport_context structure ptr, http_client structure) field

(** < Backend-specific context (CURL , HINTERNET, etc.) *)
val http_client_f_send : (http_send_fn, http_client structure) field

(** < Function pointer to execute requests *)
val http_client_f_send_multi : (http_send_multi_fn, http_client structure) field

(** < Function pointer for multi/async requests *)
val http_client_base_url : (char ptr, http_client structure) field

(** < Base URL for API calls *)
val http_client_config : (http_config structure, http_client structure) field

(**  Runtime State *)
val http_client_loop : (modality_event_loop structure ptr, http_client structure) field

(** < Event loop for async mode *)
val http_client_thread_pool : (abstract_http_thread_pool structure ptr, http_client structure) field

(** < Thread pool for multi-threaded mode *)
val http_client_message_bus : (abstract_http_message_bus structure ptr, http_client structure) field

(** < Message bus for actor message-passing mode *)
val http_client_use_multiprocess_ipc : (int32, http_client structure) field

(** Foreign C declaration. *)
type http_multi_progress_cb = (Unsigned.size_t -> Unsigned.size_t -> unit ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for http_multi_progress_cb. *)
val http_multi_progress_cb : http_multi_progress_cb typ

(** Foreign C declaration. *)
val inline : int

(** Foreign C declaration. *)
val _bool : int

(** Foreign C declaration. *)
val __forceinline : int

(** Foreign C declaration. *)
val enotsup : int

(** Foreign C declaration. *)
val enosys : int

(** Foreign C declaration. *)
val ecanceled : int

(** Foreign C declaration. *)
val eloop : int

(** Foreign C declaration. *)
val econnrefused : int

(** Foreign C declaration. *)
val ehostunreach : int

(** Foreign C declaration. *)
val c_abstract_http_num_format : string

(** Foreign C declaration. *)
val abstract_http_int64_fmt : string

(** Foreign C declaration. *)
val num_long_fmt : string

(**  64-bit signed integer for legacy MSVC *)
type abstract_http_int64_t = int64

(** Ctypes descriptor for abstract_http_int64_t. *)
val abstract_http_int64_t : abstract_http_int64_t typ

(**  64-bit unsigned integer for legacy MSVC *)
type abstract_http_uint64_t = Unsigned.uint64

(** Ctypes descriptor for abstract_http_uint64_t. *)
val abstract_http_uint64_t : abstract_http_uint64_t typ

(**  Duplicate a NUL-terminated string onto the heap.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val c_abstract_http_strdup : string -> (c_abstract_http_error_t * char ptr)

(**  Send a single HTTP request through the unified client middleware   pipeline.    Resolves relative URLs against `client->base_url`, flattens multipart parts,   injects matching cookies from `client->config.cookie_jar`, executes automatic   retries according to `client->config.retry_count` and   `client->config.retry_policy` (including `Retry-After` headers), and parses   response `Set-Cookie` headers back into `client->config.cookie_jar`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val http_client_send : http_client structure ptr -> http_request structure -> (c_abstract_http_error_t * http_request structure * http_response structure ptr)

(**  Dispatch multiple requests concurrently based on the client's   modality.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @param _arg_6 Input argument.
    @return Wrapped call result. *)
val http_client_send_multi : http_client structure ptr -> http_request structure ptr ptr -> Unsigned.size_t -> http_multi_progress_cb -> unit ptr -> int32 -> (c_abstract_http_error_t * http_future structure ptr)

(**  Executes the http_headers_init operation.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_headers_init : http_headers structure ptr -> c_abstract_http_error_t

(**  Executes the http_headers_free operation.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_headers_free : http_headers structure ptr -> c_abstract_http_error_t

(**  Executes the http_headers_add operation.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Foreign call result. *)
val http_headers_add : http_headers structure ptr -> string -> string -> c_abstract_http_error_t

(**  Retrieves the value for a specific header key.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Foreign call result. *)
val http_headers_get : http_headers structure ptr -> string -> char ptr ptr -> c_abstract_http_error_t

(**  Removes a header by key.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val http_headers_remove : http_headers structure ptr -> string -> c_abstract_http_error_t

(**  Initialize a cookie jar.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_cookie_jar_init : http_cookie_jar structure ptr -> c_abstract_http_error_t

(**  Free resources held by a cookie jar.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_cookie_jar_free : http_cookie_jar structure ptr -> c_abstract_http_error_t

(**  Add or update a cookie in the jar.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Foreign call result. *)
val http_cookie_jar_set : http_cookie_jar structure ptr -> string -> string -> c_abstract_http_error_t

(**  Get a cookie value from the jar.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Foreign call result. *)
val http_cookie_jar_get : http_cookie_jar structure ptr -> string -> char ptr ptr -> c_abstract_http_error_t

(**  Parse an RFC 6265 Set-Cookie header string into the cookie jar.    Extracts cookie name, value, Domain, Path, Expires, Max-Age, Secure,   HttpOnly, and SameSite attributes and inserts or updates the matching entry.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val http_cookie_jar_parse_set_cookie : http_cookie_jar structure -> string -> (c_abstract_http_error_t * http_cookie_jar structure)

(**  Build an outgoing RFC 6265 Cookie header value for a request URL.    Filters stored cookies by Domain, Path, Secure scheme, and expiration time.   Sets ` out_cookie_header` to NULL with C_ABSTRACT_HTTP_SUCCESS when no   cookies match.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val http_cookie_jar_build_header : http_cookie_jar structure ptr -> string -> (c_abstract_http_error_t * char ptr)

(**  Executes the http_config_init operation.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_config_init : http_config structure ptr -> c_abstract_http_error_t

(**  Executes the http_config_free operation.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_config_free : http_config structure ptr -> c_abstract_http_error_t

(**  Executes the http_client_init operation.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_client_init : http_client structure ptr -> c_abstract_http_error_t

(**  Executes the http_client_free operation.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_client_free : http_client structure ptr -> c_abstract_http_error_t

(**  Executes the http_request_init operation.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_request_init : http_request structure ptr -> c_abstract_http_error_t

(**  Executes the http_request_free operation.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_request_free : http_request structure ptr -> c_abstract_http_error_t

(**  Initialize a ModalityContext.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_modality_context_init : modality_context structure ptr -> c_abstract_http_error_t

(**  Free a ModalityContext.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_modality_context_free : modality_context structure ptr -> c_abstract_http_error_t

(**  Initialize a HttpFuture.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_future_init : http_future structure ptr -> c_abstract_http_error_t

(**  Free a HttpFuture.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_future_free : http_future structure ptr -> c_abstract_http_error_t

(**  Wait for a deferred HttpFuture to complete and return its status enum.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val http_future_await : http_future structure -> (c_abstract_http_error_t * http_future structure)

(**  Mark an HttpFuture as cancelled and notify any waiting callers.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val http_future_cancel : http_future structure -> (c_abstract_http_error_t * http_future structure)

(**  Initialize an HttpMultiRequest.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_multi_request_init : http_multi_request structure ptr -> c_abstract_http_error_t

(**  Free an HttpMultiRequest.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_multi_request_free : http_multi_request structure ptr -> c_abstract_http_error_t

(**  Add a request to a multi-request struct.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val http_multi_request_add : http_multi_request structure ptr -> http_request structure ptr -> c_abstract_http_error_t

(**  Executes the http_request_set_auth_bearer operation.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val http_request_set_auth_bearer : http_request structure ptr -> string -> c_abstract_http_error_t

(**  Set HTTP Basic Authorization header with a pre-encoded token.    The token must be the base64-encoded "username:password" string.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val http_request_set_auth_basic : http_request structure -> string -> (c_abstract_http_error_t * http_request structure)

(**  Set HTTP Basic Authorization header by encoding username and password.    Base64 encodes the "username:password" and applies the Authorization header.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val http_request_set_auth_basic_userpwd : http_request structure -> string -> string -> (c_abstract_http_error_t * http_request structure)

(**  Construct an OAuth 2.0 Password Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @param _arg_6 Input argument.
    @return Wrapped call result. *)
val http_request_init_oauth2_password_grant : http_request structure -> string -> string -> string -> string -> string -> string -> (c_abstract_http_error_t * http_request structure)

(**  Construct an OAuth 2.0 Refresh Token Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Wrapped call result. *)
val http_request_init_oauth2_refresh_token_grant : http_request structure -> string -> string -> string -> string -> string -> (c_abstract_http_error_t * http_request structure)

(**  Construct an OAuth 2.0 Authorization Code Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @param _arg_6 Input argument.
    @return Wrapped call result. *)
val http_request_init_oauth2_authorization_code_grant : http_request structure -> string -> string -> string -> string -> string -> string -> (c_abstract_http_error_t * http_request structure)

(**  Construct an OAuth 2.0 Client Credentials Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @return Wrapped call result. *)
val http_request_init_oauth2_client_credentials_grant : http_request structure -> string -> string -> string -> string -> (c_abstract_http_error_t * http_request structure)

(**  Construct an OAuth 2.0 JWT Bearer Grant Request (RFC 7523).    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
val http_request_init_oauth2_jwt_bearer_grant : http_request structure -> string -> string -> string -> (c_abstract_http_error_t * http_request structure)

(**  Construct an OAuth 2.0 Device Authorization Request (RFC 8628).    Configures the provided HttpRequest object for a POST to the specified device   authorization endpoint.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
val http_request_init_oauth2_device_authorization_request : http_request structure -> string -> string -> string -> (c_abstract_http_error_t * http_request structure)

(**  Construct an OAuth 2.0 Device Access Token Request (RFC 8628).    Configures the provided HttpRequest object for a POST to the token endpoint   to poll for a device code.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
val http_request_init_oauth2_device_access_token_request : http_request structure -> string -> string -> string -> (c_abstract_http_error_t * http_request structure)

(**  Construct an OAuth 2.0 Token Revocation Request (RFC 7009).    Configures the provided HttpRequest object for a POST to the token revocation   endpoint.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Wrapped call result. *)
val http_request_init_oauth2_token_revocation : http_request structure -> string -> string -> string -> string -> string -> (c_abstract_http_error_t * http_request structure)

(**  Construct an OAuth 2.0 Token Introspection Request (RFC 7662).    Configures the provided HttpRequest object for a POST to the token   introspection endpoint.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Wrapped call result. *)
val http_request_init_oauth2_token_introspection : http_request structure -> string -> string -> string -> string -> string -> (c_abstract_http_error_t * http_request structure)

(**  Construct an OAuth 2.0 Authorization Request URL.    Builds the URL to redirect the user's browser to for authorization.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @param _arg_6 Input argument.
    @param _arg_7 Input argument.
    @return Wrapped call result. *)
val http_oauth2_build_authorization_url : string -> string -> string -> string -> string -> string -> string -> string -> (c_abstract_http_error_t * char ptr)

(**  Synchronous localhost server intercept for OAuth 2.0 loopback flow.    Starts a minimal HTTP server on 127.0.0.1 at the specified port, accepts   exactly one incoming connection, parses the HTTP GET request line for   query parameters ('code', 'state', 'error', 'error_description'), and   responds with the provided HTML success/failure message.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val http_oauth2_localhost_intercept : Unsigned.uint16 -> string -> (c_abstract_http_error_t * char ptr * char ptr * char ptr * char ptr)

(**  Executes the http_response_init operation.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_response_init : http_response structure ptr -> c_abstract_http_error_t

(**  Executes the http_response_free operation.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_response_free : http_response structure ptr -> c_abstract_http_error_t

(**  Saves an HTTP response to a file.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val http_response_save_to_file : http_response structure ptr -> string -> c_abstract_http_error_t

(**  Initialize parts container.
    @param () Unit argument.
    @return Wrapped call result. *)
val http_parts_init : unit -> (c_abstract_http_error_t * http_parts structure)

(**  Free parts container contents.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_parts_free : http_parts structure ptr -> c_abstract_http_error_t

(**  Add a part to the request.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Wrapped call result. *)
val http_request_add_part : http_request structure -> string -> string -> string -> unit ptr -> Unsigned.size_t -> (c_abstract_http_error_t * http_request structure)

(**  Add a header to the most recently added multipart part.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val http_request_add_part_header_last : http_request structure -> string -> string -> (c_abstract_http_error_t * http_request structure)

(**  Flatten parts into a single multipart/form-data body buffer.    Generates the boundary, headers, and payload for all parts, concatenates them   into `req->body`, and sets the `Content-Type` header on `req`.   Used by transport layers that lack native multipart support or for   consistency.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val http_request_flatten_parts : http_request structure -> (c_abstract_http_error_t * http_request structure)

(** Foreign C declaration. *)
module CmpModality : sig
  (** Enumerator constant. *)
  val cmp_modality_sync_single : int

  (** Enumerator constant. *)
  val cmp_modality_sync_multi : int

  (** Enumerator constant. *)
  val cmp_modality_async_single : int

  (** Enumerator constant. *)
  val cmp_modality_async_multi : int

  (** Enumerator constant. *)
  val cmp_modality_greenthreads : int

  (** Enumerator constant. *)
  val cmp_modality_multiprocess_actor : int

  (** Polymorphic variant representation. *)
  type t = [
    | `CMP_MODALITY_SYNC_SINGLE  (** Enumerator tag. *)
    | `CMP_MODALITY_SYNC_MULTI  (** Enumerator tag. *)
    | `CMP_MODALITY_ASYNC_SINGLE  (** Enumerator tag. *)
    | `CMP_MODALITY_ASYNC_MULTI  (** Enumerator tag. *)
    | `CMP_MODALITY_GREENTHREADS  (** Enumerator tag. *)
    | `CMP_MODALITY_MULTIPROCESS_ACTOR  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type cmp_modality = CmpModality.t

(** Ctypes view for cmp_modality. *)
val cmp_modality : cmp_modality typ

(** Foreign C declaration. *)
type cmp_app_config

(** Ctypes structure descriptor for cmp_app_config. *)
val cmp_app_config : cmp_app_config structure typ

(** Struct field descriptor. *)
val cmp_app_config_modality : (int32, cmp_app_config structure) field

(** < cast from cmp_modality_t *)
val cmp_app_config_min_threads : (Unsigned.size_t, cmp_app_config structure) field

(** < minimum threads for pools *)
val cmp_app_config_max_threads : (Unsigned.size_t, cmp_app_config structure) field

(** Foreign C declaration. *)
type cmp_progress_binding

(** Ctypes structure descriptor for cmp_progress_binding. *)
val cmp_progress_binding : cmp_progress_binding structure typ

(** Struct field descriptor. *)
val cmp_progress_binding_ui_component : (unit ptr, cmp_progress_binding structure) field

(** < Pointer to UI component state *)
val cmp_progress_binding_update_progress : ((unit ptr -> float -> c_abstract_http_error_t), cmp_progress_binding structure) field

(** < Callback for updating progress *)
val cmp_progress_binding_cancel_requested : (int32, cmp_progress_binding structure) field

(** < 1 if the user closed the UI view and wants to abort *)
val cmp_progress_binding_framework_cb : (unit ptr, cmp_progress_binding structure) field

(** < Generic pointer referencing framework hook *)
val cmp_progress_binding_context : (unit ptr, cmp_progress_binding structure) field

(** Foreign C declaration. *)
type cmp_framework_ui_hook_fn = (unit ptr -> unit ptr -> float -> c_abstract_http_error_t)

(** Ctypes descriptor for cmp_framework_ui_hook_fn. *)
val cmp_framework_ui_hook_fn : cmp_framework_ui_hook_fn typ

(**  Converts a c-multiplatform modality to a c-abstract-http modality.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val cmp_http_modality_adapter : int32 -> (c_abstract_http_error_t * execution_modality)

(**  Injects c-multiplatform configuration into the HTTP configuration.    Applies the framework's modality and thread pool limits to the HTTP layer.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val cmp_http_inject_config : cmp_app_config structure ptr -> http_config structure ptr -> c_abstract_http_error_t

(**  Default progress callback that hooks into the CmpProgressBinding.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Foreign call result. *)
val cmp_http_progress_adapter : Unsigned.size_t -> Unsigned.size_t -> unit ptr -> c_abstract_http_error_t

(**  Bind a `CmpProgressBinding` (progress hook + cooperative cancellation   flag) onto an `HttpRequest`.    Configures `req->on_progress`, `req->on_progress_user_data`, and   `req->cancel_token` (`&binding->cancel_requested`). Passing `binding == NULL`   detaches any active CMP binding from `req`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val cmp_http_bind_request : http_request structure ptr -> cmp_progress_binding structure ptr -> c_abstract_http_error_t

(** Foreign C declaration. *)
module HttpLoopEvent : sig
  (** Enumerator constant. *)
  val http_loop_read : int

  (** Enumerator constant. *)
  val http_loop_write : int

  (** Enumerator constant. *)
  val http_loop_error : int

  (** Polymorphic variant representation. *)
  type t = [
    | `HTTP_LOOP_READ  (** Enumerator tag. *)
    | `HTTP_LOOP_WRITE  (** Enumerator tag. *)
    | `HTTP_LOOP_ERROR  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type http_loop_event = HttpLoopEvent.t

(** Ctypes view for http_loop_event. *)
val http_loop_event : http_loop_event typ

(** Foreign C declaration. *)
module HttpLoopBackend : sig
  (** Enumerator constant. *)
  val http_loop_backend_auto : int

  (** Enumerator constant. *)
  val http_loop_backend_select : int

  (** Enumerator constant. *)
  val http_loop_backend_epoll : int

  (** Enumerator constant. *)
  val http_loop_backend_kqueue : int

  (** Enumerator constant. *)
  val http_loop_backend_iocp : int

  (** Polymorphic variant representation. *)
  type t = [
    | `HTTP_LOOP_BACKEND_AUTO  (** Enumerator tag. *)
    | `HTTP_LOOP_BACKEND_SELECT  (** Enumerator tag. *)
    | `HTTP_LOOP_BACKEND_EPOLL  (** Enumerator tag. *)
    | `HTTP_LOOP_BACKEND_KQUEUE  (** Enumerator tag. *)
    | `HTTP_LOOP_BACKEND_IOCP  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type http_loop_backend = HttpLoopBackend.t

(** Ctypes view for http_loop_backend. *)
val http_loop_backend : http_loop_backend typ

(** Foreign C declaration. *)
type http_loop_cb = (modality_event_loop structure ptr -> int32 -> int32 -> unit ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for http_loop_cb. *)
val http_loop_cb : http_loop_cb typ

(** Foreign C declaration. *)
type http_timer_cb = (modality_event_loop structure ptr -> int32 -> unit ptr -> unit ptr)

(** Ctypes descriptor for http_timer_cb. *)
val http_timer_cb : http_timer_cb typ

(** Foreign C declaration. *)
type http_loop_hooks

(** Ctypes structure descriptor for http_loop_hooks. *)
val http_loop_hooks : http_loop_hooks structure typ

(** Struct field descriptor. *)
val http_loop_hooks_external_context : (unit ptr, http_loop_hooks structure) field

(**  Polling Hooks *)
val http_loop_hooks_add_fd : ((unit ptr -> int32 -> int32 -> http_loop_cb -> unit ptr -> c_abstract_http_error_t), http_loop_hooks structure) field

(** < Register file descriptor *)
val http_loop_hooks_mod_fd : ((unit ptr -> int32 -> int32 -> c_abstract_http_error_t), http_loop_hooks structure) field

(** < Modify file descriptor events *)
val http_loop_hooks_remove_fd : ((unit ptr -> int32 -> c_abstract_http_error_t), http_loop_hooks structure) field

(**  Timer Hooks *)
val http_loop_hooks_add_timer : ((unit ptr -> unit ptr -> http_timer_cb -> unit ptr -> int32 ptr -> c_abstract_http_error_t), http_loop_hooks structure) field

(** < Register a timer *)
val http_loop_hooks_cancel_timer : ((unit ptr -> int32 -> c_abstract_http_error_t), http_loop_hooks structure) field

(**  Wakeup Hook *)
val http_loop_hooks_wakeup : ((unit ptr -> c_abstract_http_error_t), http_loop_hooks structure) field

(**  Initialize an event loop context using the platform's optimal backend.
    @param () Unit argument.
    @return Wrapped call result. *)
val http_loop_init : unit -> (c_abstract_http_error_t * modality_event_loop structure ptr)

(**  Initialize an event loop context with an explicit I/O backend.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val http_loop_init_with_backend : http_loop_backend -> (c_abstract_http_error_t * modality_event_loop structure ptr)

(**  Query the active I/O multiplexing backend of an event loop.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val http_loop_get_backend : modality_event_loop structure ptr -> (c_abstract_http_error_t * http_loop_backend)

(**  Initialize an event loop context that proxies to an external reactor.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val http_loop_init_external : http_loop_hooks structure ptr -> (c_abstract_http_error_t * modality_event_loop structure ptr)

(**  Free an event loop context.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_loop_free : modality_event_loop structure ptr -> c_abstract_http_error_t

(**  Run the event loop. Mimics Node's uv_run.   Blocks until no more active handles/timers exist or stop is called.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_loop_run : modality_event_loop structure ptr -> c_abstract_http_error_t

(**  Run a single iteration of the event loop.   Non-blocking by default. Useful for hooking into a framework's idle phase   (e.g. cmp_run_loop).
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_loop_tick : modality_event_loop structure ptr -> c_abstract_http_error_t

(**  Stop the event loop from running further.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_loop_stop : modality_event_loop structure ptr -> c_abstract_http_error_t

(**  Register a file descriptor/socket for polling.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @return Foreign call result. *)
val http_loop_add_fd : modality_event_loop structure ptr -> int32 -> int32 -> http_loop_cb -> unit ptr -> c_abstract_http_error_t

(**  Modify the polled events for a file descriptor.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Foreign call result. *)
val http_loop_mod_fd : modality_event_loop structure ptr -> int32 -> int32 -> c_abstract_http_error_t

(**  Remove a file descriptor from polling.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val http_loop_remove_fd : modality_event_loop structure ptr -> int32 -> c_abstract_http_error_t

(**  Register a timeout using the internal min-heap.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
val http_loop_add_timer : modality_event_loop structure ptr -> unit ptr -> http_timer_cb -> unit ptr -> (c_abstract_http_error_t * int32)

(**  Cancel a timer.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val http_loop_cancel_timer : modality_event_loop structure ptr -> int32 -> c_abstract_http_error_t

(**  Signal the event loop to wake up from an external thread.   Used for connecting WinHTTP's asynchronous callbacks.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_loop_wakeup : modality_event_loop structure ptr -> c_abstract_http_error_t

(**  Retrieve the current monotonic/wall clock timestamp in milliseconds.
    @param () Unit argument.
    @return Wrapped call result. *)
val c_abstract_http_get_time_ms : unit -> (c_abstract_http_error_t * int64)

(**  Unmocked implementation of `c_abstract_http_get_time_ms`.
    @param () Unit argument.
    @return Wrapped call result. *)
val real_c_abstract_http_get_time_ms : unit -> (c_abstract_http_error_t * int64)

(**  Clear the stop_requested flag on an event loop for test reuse.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_event_loop_test_unstop : modality_event_loop structure ptr -> c_abstract_http_error_t

(** Foreign C declaration. *)
type abstract_http_thread_task_cb = (unit ptr -> unit ptr)

(** Ctypes descriptor for abstract_http_thread_task_cb. *)
val abstract_http_thread_task_cb : abstract_http_thread_task_cb typ

(** Foreign C declaration. *)
type abstract_http_thread_pool_hooks

(** Ctypes structure descriptor for abstract_http_thread_pool_hooks. *)
val abstract_http_thread_pool_hooks : abstract_http_thread_pool_hooks structure typ

(** Struct field descriptor. *)
val abstract_http_thread_pool_hooks_external_context : (unit ptr, abstract_http_thread_pool_hooks structure) field

(** < Context passed to hooks *)
val abstract_http_thread_pool_hooks_push : ((unit ptr -> abstract_http_thread_task_cb -> unit ptr -> c_abstract_http_error_t), abstract_http_thread_pool_hooks structure) field

(**  Opaque mutex type. *)
type abstract_http_mutex

(** Ctypes structure descriptor for abstract_http_mutex. *)
val abstract_http_mutex : abstract_http_mutex structure typ

(**  Opaque condition variable type. *)
type abstract_http_cond

(** Ctypes structure descriptor for abstract_http_cond. *)
val abstract_http_cond : abstract_http_cond structure typ

(**  Initialize a mutex.
    @param () Unit argument.
    @return Wrapped call result. *)
val abstract_http_mutex_init : unit -> (c_abstract_http_error_t * abstract_http_mutex structure ptr)

(**  Lock a mutex.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_mutex_lock : abstract_http_mutex structure ptr -> c_abstract_http_error_t

(**  Unlock a mutex.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_mutex_unlock : abstract_http_mutex structure ptr -> c_abstract_http_error_t

(**  Free a mutex wrapper.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_mutex_free : abstract_http_mutex structure ptr -> c_abstract_http_error_t

(**  Initialize a condition variable.
    @param () Unit argument.
    @return Wrapped call result. *)
val abstract_http_cond_init : unit -> (c_abstract_http_error_t * abstract_http_cond structure ptr)

(**  Wait on a condition variable.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val abstract_http_cond_wait : abstract_http_cond structure ptr -> abstract_http_mutex structure ptr -> c_abstract_http_error_t

(**  Signal a condition variable (wake one).
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_cond_signal : abstract_http_cond structure ptr -> c_abstract_http_error_t

(**  Broadcast a condition variable (wake all).
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_cond_broadcast : abstract_http_cond structure ptr -> c_abstract_http_error_t

(**  Free a condition variable.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_cond_free : abstract_http_cond structure ptr -> c_abstract_http_error_t

(**  Initialize a thread pool.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val abstract_http_thread_pool_init : Unsigned.size_t -> (c_abstract_http_error_t * abstract_http_thread_pool structure ptr)

(**  Initialize a thread pool that delegates tasks to an external worker   pool.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val abstract_http_thread_pool_init_external : abstract_http_thread_pool_hooks structure ptr -> (c_abstract_http_error_t * abstract_http_thread_pool structure ptr)

(**  Push a task to the thread pool queue.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Foreign call result. *)
val abstract_http_thread_pool_push : abstract_http_thread_pool structure ptr -> abstract_http_thread_task_cb -> unit ptr -> c_abstract_http_error_t

(**  Destroy the thread pool, waiting for tasks to complete.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_thread_pool_free : abstract_http_thread_pool structure ptr -> c_abstract_http_error_t

(**  Opaque structure representing a Thread Local Storage key. *)
type abstract_http_tls_key

(** Ctypes structure descriptor for abstract_http_tls_key. *)
val abstract_http_tls_key : abstract_http_tls_key structure typ

(**  Sets a thread-local value for the given key.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val abstract_http_tls_set : abstract_http_tls_key structure ptr -> unit ptr -> c_abstract_http_error_t

(**  Gets the thread-local value for the given key.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val abstract_http_tls_get : abstract_http_tls_key structure ptr -> (c_abstract_http_error_t * unit ptr)

(**  Deletes a TLS key.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_tls_key_delete : abstract_http_tls_key structure ptr -> c_abstract_http_error_t

(**  Opaque Coroutine state. *)
type abstract_http_coroutine

(** Ctypes structure descriptor for abstract_http_coroutine. *)
val abstract_http_coroutine : abstract_http_coroutine structure typ

(** Foreign C declaration. *)
type abstract_http_coroutine_cb = (unit ptr -> unit ptr)

(** Ctypes descriptor for abstract_http_coroutine_cb. *)
val abstract_http_coroutine_cb : abstract_http_coroutine_cb typ

(** Foreign C declaration. *)
type abstract_http_coroutine_hooks

(** Ctypes structure descriptor for abstract_http_coroutine_hooks. *)
val abstract_http_coroutine_hooks : abstract_http_coroutine_hooks structure typ

(** Struct field descriptor. *)
val abstract_http_coroutine_hooks_init : ((abstract_http_coroutine structure ptr ptr -> Unsigned.size_t -> abstract_http_coroutine_cb -> unit ptr -> c_abstract_http_error_t), abstract_http_coroutine_hooks structure) field

(** < Hook for coroutine initialization *)
val abstract_http_coroutine_hooks_free : ((abstract_http_coroutine structure ptr -> c_abstract_http_error_t), abstract_http_coroutine_hooks structure) field

(** < Hook for coroutine destruction *)
val abstract_http_coroutine_hooks_resume : ((abstract_http_coroutine structure ptr -> c_abstract_http_error_t), abstract_http_coroutine_hooks structure) field

(** < Hook for resuming execution *)
val abstract_http_coroutine_hooks_yield : ((unit -> c_abstract_http_error_t), abstract_http_coroutine_hooks structure) field

(** < Hook for yielding execution *)
val abstract_http_coroutine_hooks_is_done : ((abstract_http_coroutine structure ptr -> int32 ptr -> c_abstract_http_error_t), abstract_http_coroutine_hooks structure) field

(**  Register external coroutine hooks.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_coroutine_set_hooks : abstract_http_coroutine_hooks structure ptr -> c_abstract_http_error_t

(**  Initialize a new coroutine.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
val abstract_http_coroutine_init : Unsigned.size_t -> abstract_http_coroutine_cb -> unit ptr -> (c_abstract_http_error_t * abstract_http_coroutine structure ptr)

(**  Free resources associated with a coroutine.   Must be called after the coroutine finishes.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_coroutine_free : abstract_http_coroutine structure ptr -> c_abstract_http_error_t

(**  Transfer execution to the coroutine.   The caller will block until the coroutine calls   `abstract_http_coroutine_yield` or finishes.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_coroutine_resume : abstract_http_coroutine structure ptr -> c_abstract_http_error_t

(**  Yield execution back to the resumer.   MUST be called from within the currently active coroutine.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_coroutine_yield : unit -> c_abstract_http_error_t

(**  Check if the coroutine has finished executing.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val abstract_http_coroutine_is_done : abstract_http_coroutine structure ptr -> (c_abstract_http_error_t * int32)

(** Foreign C declaration. *)
module AbstractHttpMessageType : sig
  (** Enumerator constant. *)
  val abstract_http_msg_http_send : int

  (** Enumerator constant. *)
  val abstract_http_msg_http_response : int

  (** Enumerator constant. *)
  val abstract_http_msg_shutdown : int

  (** Enumerator constant. *)
  val abstract_http_msg_custom : int

  (** Polymorphic variant representation. *)
  type t = [
    | `ABSTRACT_HTTP_MSG_HTTP_SEND  (** Enumerator tag. *)
    | `ABSTRACT_HTTP_MSG_HTTP_RESPONSE  (** Enumerator tag. *)
    | `ABSTRACT_HTTP_MSG_SHUTDOWN  (** Enumerator tag. *)
    | `ABSTRACT_HTTP_MSG_CUSTOM  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type abstract_http_message_type = AbstractHttpMessageType.t

(** Ctypes view for abstract_http_message_type. *)
val abstract_http_message_type : abstract_http_message_type typ

(**  Opaque Actor type. *)
type abstract_http_actor

(** Ctypes structure descriptor for abstract_http_actor. *)
val abstract_http_actor : abstract_http_actor structure typ

(** Foreign C declaration. *)
type abstract_http_message

(** Ctypes structure descriptor for abstract_http_message. *)
val abstract_http_message : abstract_http_message structure typ

(** Struct field descriptor. *)
val abstract_http_message_type_ : (int32, abstract_http_message structure) field

(** < The message type from AbstractHttpMessageType or custom *)
val abstract_http_message_payload : (unit ptr, abstract_http_message structure) field

(** < Owned by the sender until freed by the receiver *)
val abstract_http_message_sender : (abstract_http_actor structure ptr, abstract_http_message structure) field

(** < The actor that sent this message *)
val abstract_http_message_receiver : (abstract_http_actor structure ptr, abstract_http_message structure) field

(** Foreign C declaration. *)
type abstract_http_actor_handler_cb = (abstract_http_actor structure ptr -> abstract_http_message structure ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for abstract_http_actor_handler_cb. *)
val abstract_http_actor_handler_cb : abstract_http_actor_handler_cb typ

(** Foreign C declaration. *)
type abstract_http_actor_hooks

(** Ctypes structure descriptor for abstract_http_actor_hooks. *)
val abstract_http_actor_hooks : abstract_http_actor_hooks structure typ

(** Struct field descriptor. *)
val abstract_http_actor_hooks_bus_init : ((abstract_http_message_bus structure ptr ptr -> c_abstract_http_error_t), abstract_http_actor_hooks structure) field

(** < Hook for bus initialization *)
val abstract_http_actor_hooks_bus_free : ((abstract_http_message_bus structure ptr -> c_abstract_http_error_t), abstract_http_actor_hooks structure) field

(** < Hook for bus destruction *)
val abstract_http_actor_hooks_bus_process : ((abstract_http_message_bus structure ptr -> int32 ptr -> c_abstract_http_error_t), abstract_http_actor_hooks structure) field

(** < Hook to process messages *)
val abstract_http_actor_hooks_actor_spawn : ((abstract_http_message_bus structure ptr -> string -> abstract_http_actor_handler_cb -> unit ptr -> abstract_http_actor structure ptr ptr -> c_abstract_http_error_t), abstract_http_actor_hooks structure) field

(** < Hook for spawning actors *)
val abstract_http_actor_hooks_actor_send : ((abstract_http_message_bus structure ptr -> abstract_http_message structure ptr -> c_abstract_http_error_t), abstract_http_actor_hooks structure) field

(** < Hook for sending messages *)
val abstract_http_actor_hooks_actor_get_state : ((abstract_http_actor structure ptr -> unit ptr ptr -> c_abstract_http_error_t), abstract_http_actor_hooks structure) field

(** < Hook for retrieving state *)
val abstract_http_actor_hooks_actor_get_name : ((abstract_http_actor structure ptr -> char ptr ptr -> c_abstract_http_error_t), abstract_http_actor_hooks structure) field

(**  Register external actor hooks.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_actor_set_hooks : abstract_http_actor_hooks structure ptr -> c_abstract_http_error_t

(**  Initialize a new global message bus.
    @param () Unit argument.
    @return Wrapped call result. *)
val abstract_http_message_bus_init : unit -> (c_abstract_http_error_t * abstract_http_message_bus structure ptr)

(**  Free a message bus.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_message_bus_free : abstract_http_message_bus structure ptr -> c_abstract_http_error_t

(**  Process all pending messages in the bus queue (run the event loop).   Non-blocking if the queue is empty unless blocked explicitly by the   implementation.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val abstract_http_message_bus_process : abstract_http_message_bus structure ptr -> (c_abstract_http_error_t * int32)

(**  Spawn a new Actor and register it to the bus.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
val abstract_http_actor_spawn : abstract_http_message_bus structure ptr -> string -> abstract_http_actor_handler_cb -> unit ptr -> (c_abstract_http_error_t * abstract_http_actor structure ptr)

(**  Send a message directly to a target Actor asynchronously.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val abstract_http_actor_send : abstract_http_message_bus structure ptr -> abstract_http_message structure ptr -> c_abstract_http_error_t

(**  Retrieve the state of an actor.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val abstract_http_actor_get_state : abstract_http_actor structure ptr -> (c_abstract_http_error_t * unit ptr)

(**  Retrieve the name of an actor.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val abstract_http_actor_get_name : abstract_http_actor structure ptr -> (c_abstract_http_error_t * char ptr)

(** Foreign C declaration. *)
type abstract_http_ipc_pipe

(** Ctypes structure descriptor for abstract_http_ipc_pipe. *)
val abstract_http_ipc_pipe : abstract_http_ipc_pipe structure typ

(** Struct field descriptor. *)
val abstract_http_ipc_pipe_read_handle : (unit ptr, abstract_http_ipc_pipe structure) field

(** < Platform-specific read handle (e.g. fd or HANDLE) *)
val abstract_http_ipc_pipe_write_handle : (unit ptr, abstract_http_ipc_pipe structure) field

(**  Opaque process handle. *)
type abstract_http_process

(** Ctypes structure descriptor for abstract_http_process. *)
val abstract_http_process : abstract_http_process structure typ

(** Foreign C declaration. *)
type abstract_http_process_hooks

(** Ctypes structure descriptor for abstract_http_process_hooks. *)
val abstract_http_process_hooks : abstract_http_process_hooks structure typ

(**  Hook for spawning a process *)
val abstract_http_process_hooks_spawn : ((abstract_http_process structure ptr ptr -> abstract_http_ipc_pipe structure ptr -> abstract_http_ipc_pipe structure ptr -> unit ptr), abstract_http_process_hooks structure) field

(**  Hook for waiting and freeing a process *)
val abstract_http_process_hooks_wait_and_free : ((abstract_http_process structure ptr -> int32 ptr -> unit ptr), abstract_http_process_hooks structure) field

(**  Hook for IPC write *)
val abstract_http_process_hooks_ipc_write : ((unit ptr -> unit ptr -> Unsigned.size_t -> c_abstract_http_error_t), abstract_http_process_hooks structure) field

(**  Hook for IPC read *)
val abstract_http_process_hooks_ipc_read : ((unit ptr -> unit ptr -> Unsigned.size_t -> c_abstract_http_error_t), abstract_http_process_hooks structure) field

(**  Register external process hooks.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_process_set_hooks : abstract_http_process_hooks structure ptr -> c_abstract_http_error_t

(**  Initialize an IPC pipe pair.
    @param () Unit argument.
    @return Wrapped call result. *)
val abstract_http_ipc_pipe_init : unit -> (c_abstract_http_error_t * abstract_http_ipc_pipe structure)

(**  Close an IPC pipe.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val abstract_http_ipc_pipe_free : abstract_http_ipc_pipe structure ptr -> c_abstract_http_error_t

(**  Spawn a child process.   The child process will execute the current executable but with a specific   internal argument flag that routes it to the worker main.
    @param () Unit argument.
    @return Wrapped call result. *)
val abstract_http_process_spawn : unit -> (c_abstract_http_error_t * abstract_http_process structure ptr * abstract_http_ipc_pipe structure * abstract_http_ipc_pipe structure)

(**  Wait for a process to exit and free its handle.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val abstract_http_process_wait_and_free : abstract_http_process structure ptr -> (c_abstract_http_error_t * int32)

(**  Serialize an HttpRequest into a buffer.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val abstract_http_ipc_serialize_request : http_request structure ptr -> (c_abstract_http_error_t * char ptr * Unsigned.size_t)

(**  Deserialize a buffer into an HttpRequest.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val abstract_http_ipc_deserialize_request : string -> Unsigned.size_t -> (c_abstract_http_error_t * http_request structure)

(**  Serialize an HttpResponse into a buffer.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val abstract_http_ipc_serialize_response : http_response structure ptr -> (c_abstract_http_error_t * char ptr * Unsigned.size_t)

(**  Deserialize a buffer into an HttpResponse.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val abstract_http_ipc_deserialize_response : string -> Unsigned.size_t -> (c_abstract_http_error_t * http_response structure)

(**  Write data to an IPC pipe endpoint securely.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Foreign call result. *)
val abstract_http_ipc_write : unit ptr -> unit ptr -> Unsigned.size_t -> c_abstract_http_error_t

(**  Read data from an IPC pipe endpoint securely.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Foreign call result. *)
val abstract_http_ipc_read : unit ptr -> unit ptr -> Unsigned.size_t -> c_abstract_http_error_t

(**  Initialize the global transport layer.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val transport_global_init : unit -> c_abstract_http_error_t

(**  Clean up the global transport layer.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val transport_global_cleanup : unit -> c_abstract_http_error_t

(**  Initialize a new HTTP client transport.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val transport_factory_init_client : http_client structure -> (c_abstract_http_error_t * http_client structure)

(**  Clean up an HTTP client transport.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val transport_factory_cleanup_client : http_client structure ptr -> c_abstract_http_error_t

(** Foreign C declaration. *)
type http_raw_tls_hooks

(** Ctypes structure descriptor for http_raw_tls_hooks. *)
val http_raw_tls_hooks : http_raw_tls_hooks structure typ

(**  Opaque provider context passed to `open` *)
val http_raw_tls_hooks_provider_data : (unit ptr, http_raw_tls_hooks structure) field

(**  Allocate and attach a TLS session to connected `sock_fd` *)
val http_raw_tls_hooks_open_ : ((unit ptr -> int32 -> string -> http_config structure ptr -> unit ptr ptr -> c_abstract_http_error_t), http_raw_tls_hooks structure) field

(**  Drive TLS client handshake (` out_want`: 0=done, 1=read, 2=write) *)
val http_raw_tls_hooks_handshake : ((unit ptr -> int32 ptr -> c_abstract_http_error_t), http_raw_tls_hooks structure) field

(**  Read decrypted bytes (` out_want`: 0=ok/eof, 1=read, 2=write) *)
val http_raw_tls_hooks_read : ((unit ptr -> unit ptr -> Unsigned.size_t -> Unsigned.size_t ptr -> int32 ptr -> c_abstract_http_error_t), http_raw_tls_hooks structure) field

(**  Write plaintext bytes (` out_want`: 0=ok, 1=read, 2=write) *)
val http_raw_tls_hooks_write : ((unit ptr -> unit ptr -> Unsigned.size_t -> Unsigned.size_t ptr -> int32 ptr -> c_abstract_http_error_t), http_raw_tls_hooks structure) field

(**  Shut down and free a TLS session *)
val http_raw_tls_hooks_close : ((unit ptr -> c_abstract_http_error_t), http_raw_tls_hooks structure) field

(**  Initialize the global raw socket environment.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_raw_global_init : unit -> c_abstract_http_error_t

(**  Cleanup the global raw socket environment.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_raw_global_cleanup : unit -> c_abstract_http_error_t

(**  Initialize a new raw socket transport context.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_raw_context_init : http_transport_context structure ptr ptr -> c_abstract_http_error_t

(**  Free a raw socket transport context.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_raw_context_free : http_transport_context structure ptr -> c_abstract_http_error_t

(**  Apply configuration to a raw socket transport context.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val http_raw_config_apply : http_transport_context structure ptr -> http_config structure ptr -> c_abstract_http_error_t

(**  Register or clear custom TLS hooks on a raw socket transport context.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val http_raw_set_tls_hooks : http_transport_context structure ptr -> http_raw_tls_hooks structure ptr -> c_abstract_http_error_t

(**  Send an HTTP request synchronously using raw sockets.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Foreign call result. *)
val http_raw_send : http_transport_context structure ptr -> http_request structure ptr -> http_response structure ptr ptr -> c_abstract_http_error_t

(**  Send multiple HTTP requests asynchronously using raw sockets.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Foreign call result. *)
val http_raw_send_multi : http_transport_context structure ptr -> modality_event_loop structure ptr -> http_multi_request structure ptr -> http_future structure ptr ptr -> c_abstract_http_error_t

(** Foreign C declaration. *)
module C_abstract_http_ws_opcode : sig
  (** Enumerator constant. *)
  val c_abstract_http_ws_opcode_continuation : int

  (** Enumerator constant. *)
  val c_abstract_http_ws_opcode_text : int

  (** Enumerator constant. *)
  val c_abstract_http_ws_opcode_binary : int

  (** Enumerator constant. *)
  val c_abstract_http_ws_opcode_close : int

  (** Enumerator constant. *)
  val c_abstract_http_ws_opcode_ping : int

  (** Enumerator constant. *)
  val c_abstract_http_ws_opcode_pong : int

  (** Polymorphic variant representation. *)
  type t = [
    | `C_ABSTRACT_HTTP_WS_OPCODE_CONTINUATION  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_WS_OPCODE_TEXT  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_WS_OPCODE_BINARY  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_WS_OPCODE_CLOSE  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_WS_OPCODE_PING  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_WS_OPCODE_PONG  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type c_abstract_http_ws_opcode = C_abstract_http_ws_opcode.t

(** Ctypes view for c_abstract_http_ws_opcode. *)
val c_abstract_http_ws_opcode : c_abstract_http_ws_opcode typ

(** Foreign C declaration. *)
module C_abstract_http_ws_state : sig
  (** Enumerator constant. *)
  val c_abstract_http_ws_state_connecting : int

  (** Enumerator constant. *)
  val c_abstract_http_ws_state_open : int

  (** Enumerator constant. *)
  val c_abstract_http_ws_state_closing : int

  (** Enumerator constant. *)
  val c_abstract_http_ws_state_closed : int

  (** Polymorphic variant representation. *)
  type t = [
    | `C_ABSTRACT_HTTP_WS_STATE_CONNECTING  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_WS_STATE_OPEN  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_WS_STATE_CLOSING  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_WS_STATE_CLOSED  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type c_abstract_http_ws_state = C_abstract_http_ws_state.t

(** Ctypes view for c_abstract_http_ws_state. *)
val c_abstract_http_ws_state : c_abstract_http_ws_state typ

(** Foreign C declaration. *)
type c_abstract_http_ws_event

(** Ctypes structure descriptor for c_abstract_http_ws_event. *)
val c_abstract_http_ws_event : c_abstract_http_ws_event structure typ

(** Struct field descriptor. *)
val c_abstract_http_ws_event_opcode : (c_abstract_http_ws_opcode, c_abstract_http_ws_event structure) field

(** < Frame opcode *)
val c_abstract_http_ws_event_payload : (string, c_abstract_http_ws_event structure) field

(** < Pointer to payload data *)
val c_abstract_http_ws_event_payload_len : (Unsigned.size_t, c_abstract_http_ws_event structure) field

(** < Length of payload data *)
val c_abstract_http_ws_event_is_fin : (int32, c_abstract_http_ws_event structure) field

(** Foreign C declaration. *)
type c_abstract_http_ws_config

(** Ctypes structure descriptor for c_abstract_http_ws_config. *)
val c_abstract_http_ws_config : c_abstract_http_ws_config structure typ

(** Struct field descriptor. *)
val c_abstract_http_ws_config_custom_headers : (char ptr ptr, c_abstract_http_ws_config structure) field

(** < Null-terminated array of custom headers *)
val c_abstract_http_ws_config_subprotocols : (string, c_abstract_http_ws_config structure) field

(** < Comma-separated list of subprotocols *)
val c_abstract_http_ws_config_masking_preference : (int32, c_abstract_http_ws_config structure) field

(** Foreign C declaration. *)
type c_abstract_http_ws_on_message = (c_abstract_http_ws_event structure ptr -> unit ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for c_abstract_http_ws_on_message. *)
val c_abstract_http_ws_on_message : c_abstract_http_ws_on_message typ

(** Foreign C declaration. *)
type c_abstract_http_ws_on_error = (int32 -> unit ptr -> unit ptr)

(** Ctypes descriptor for c_abstract_http_ws_on_error. *)
val c_abstract_http_ws_on_error : c_abstract_http_ws_on_error typ

(** Foreign C declaration. *)
type c_abstract_http_ws_on_close = (int32 -> unit ptr -> unit ptr)

(** Ctypes descriptor for c_abstract_http_ws_on_close. *)
val c_abstract_http_ws_on_close : c_abstract_http_ws_on_close typ

(**  Initialize a WebSocket request.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val c_abstract_http_ws_init : http_request structure ptr -> c_abstract_http_ws_config structure ptr -> c_abstract_http_error_t

(**  Run a blocking loop to read WebSocket frames for the given connection.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @param _arg_6 Input argument.
    @return Foreign call result. *)
val c_abstract_http_ws_sync_read_loop : http_client structure ptr -> http_request structure ptr -> c_abstract_http_ws_on_message -> c_abstract_http_ws_on_error -> c_abstract_http_ws_on_close -> unit ptr -> int32 ptr -> c_abstract_http_error_t

(**  Perform an HTTP/1.1 `101 Switching Protocols` WebSocket handshake,   detach persistent ownership of the upgraded non-blocking socket, and   register full-duplex frame read/write handlers on `client->loop`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Foreign call result. *)
val c_abstract_http_ws_async_connect : http_client structure ptr -> http_request structure ptr -> c_abstract_http_ws_on_message -> c_abstract_http_ws_on_error -> c_abstract_http_ws_on_close -> unit ptr -> c_abstract_http_error_t

(**  Register a WebSocket connection with the underlying transport's   asynchronous event loop (or thread pool fallback).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Foreign call result. *)
val c_abstract_http_ws_async_register : http_client structure ptr -> http_request structure ptr -> c_abstract_http_ws_on_message -> c_abstract_http_ws_on_error -> c_abstract_http_ws_on_close -> unit ptr -> c_abstract_http_error_t

(**  Queue a WebSocket frame to be sent asynchronously or from a thread   pool.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Foreign call result. *)
val c_abstract_http_ws_send_async : http_request structure ptr -> c_abstract_http_ws_opcode -> string -> Unsigned.size_t -> c_abstract_http_error_t

(**  Send a WebSocket frame.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Foreign call result. *)
val c_abstract_http_ws_send : http_request structure ptr -> c_abstract_http_ws_opcode -> string -> Unsigned.size_t -> c_abstract_http_error_t

(**  Close a WebSocket connection.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val c_abstract_http_ws_close : http_request structure ptr -> int32 -> c_abstract_http_error_t

(**  Register or clear custom TLS hooks on a WebSocket request for `wss://`   connections.    When (@)p hooks is NULL, `wss://` connections fall back to the library's   default TLS provider (`c_abstract_http_get_default_tls_hooks`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val c_abstract_http_ws_set_tls_hooks : http_request structure ptr -> http_raw_tls_hooks structure ptr -> c_abstract_http_error_t

(**  Free WebSocket stream resources attached to an HTTP request.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val c_abstract_http_ws_free : http_request structure ptr -> c_abstract_http_error_t

(** Foreign C declaration. *)
val snprintf : int

(** Foreign C declaration. *)
val size_t_fmt : string

(** Foreign C declaration. *)
module C_abstract_http_sse_state : sig
  (** Enumerator constant. *)
  val c_abstract_http_sse_state_connecting : int

  (** Enumerator constant. *)
  val c_abstract_http_sse_state_connected : int

  (** Enumerator constant. *)
  val c_abstract_http_sse_state_reconnecting : int

  (** Enumerator constant. *)
  val c_abstract_http_sse_state_closed : int

  (** Polymorphic variant representation. *)
  type t = [
    | `C_ABSTRACT_HTTP_SSE_STATE_CONNECTING  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_SSE_STATE_CONNECTED  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_SSE_STATE_RECONNECTING  (** Enumerator tag. *)
    | `C_ABSTRACT_HTTP_SSE_STATE_CLOSED  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type c_abstract_http_sse_state = C_abstract_http_sse_state.t

(** Ctypes view for c_abstract_http_sse_state. *)
val c_abstract_http_sse_state : c_abstract_http_sse_state typ

(** Foreign C declaration. *)
type c_abstract_http_sse_event

(** Ctypes structure descriptor for c_abstract_http_sse_event. *)
val c_abstract_http_sse_event : c_abstract_http_sse_event structure typ

(** Struct field descriptor. *)
val c_abstract_http_sse_event_id : (string, c_abstract_http_sse_event structure) field

(** < Event ID, or NULL if none *)
val c_abstract_http_sse_event_event : (string, c_abstract_http_sse_event structure) field

(** < Event type (e.g., "message") *)
val c_abstract_http_sse_event_data : (string, c_abstract_http_sse_event structure) field

(** < Event data payload *)
val c_abstract_http_sse_event_data_len : (Unsigned.size_t, c_abstract_http_sse_event structure) field

(** Foreign C declaration. *)
type c_abstract_http_sse_config

(** Ctypes structure descriptor for c_abstract_http_sse_config. *)
val c_abstract_http_sse_config : c_abstract_http_sse_config structure typ

(** Struct field descriptor. *)
val c_abstract_http_sse_config_last_event_id : (string, c_abstract_http_sse_config structure) field

(** < Optional Last-Event-ID for resuming streams *)
val c_abstract_http_sse_config_retry_timeout_ms : (int32, c_abstract_http_sse_config structure) field

(** Foreign C declaration. *)
type c_abstract_http_sse_on_event = (c_abstract_http_sse_event structure ptr -> unit ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for c_abstract_http_sse_on_event. *)
val c_abstract_http_sse_on_event : c_abstract_http_sse_on_event typ

(** Foreign C declaration. *)
type c_abstract_http_sse_on_error = (int32 -> unit ptr -> unit ptr)

(** Ctypes descriptor for c_abstract_http_sse_on_error. *)
val c_abstract_http_sse_on_error : c_abstract_http_sse_on_error typ

(** Foreign C declaration. *)
type c_abstract_http_sse_on_close = (unit ptr -> unit ptr)

(** Ctypes descriptor for c_abstract_http_sse_on_close. *)
val c_abstract_http_sse_on_close : c_abstract_http_sse_on_close typ

(**  Initialize an SSE stream request.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val c_abstract_http_sse_init : http_request structure ptr -> c_abstract_http_sse_config structure ptr -> c_abstract_http_error_t

(**  Run a blocking loop to read SSE events for the given connection.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @param _arg_6 Input argument.
    @return Foreign call result. *)
val c_abstract_http_sse_sync_read_loop : http_client structure ptr -> http_request structure ptr -> c_abstract_http_sse_on_event -> c_abstract_http_sse_on_error -> c_abstract_http_sse_on_close -> unit ptr -> int32 ptr -> c_abstract_http_error_t

(**  Register an SSE connection with the underlying transport's   asynchronous event loop.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Foreign call result. *)
val c_abstract_http_sse_async_register : http_client structure ptr -> http_request structure ptr -> c_abstract_http_sse_on_event -> c_abstract_http_sse_on_error -> c_abstract_http_sse_on_close -> unit ptr -> c_abstract_http_error_t

(**  Clean up internal SSE resources attached to an HttpRequest.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val c_abstract_http_sse_free : http_request structure ptr -> c_abstract_http_error_t

(**  Initialize global Apple networking environment.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_apple_global_init : unit -> c_abstract_http_error_t

(**  Cleanup global Apple networking environment.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_apple_global_cleanup : unit -> c_abstract_http_error_t

(**  Create a new Apple-backed transport context.
    @param () Unit argument.
    @return Wrapped call result. *)
val http_apple_context_init : unit -> (c_abstract_http_error_t * http_transport_context structure ptr)

(**  Free the transport context.
    @param _arg_0 Input argument.
    @return Foreign call result. *)
val http_apple_context_free : http_transport_context structure ptr -> c_abstract_http_error_t

(**  Apply configuration settings to the Apple session.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val http_apple_config_apply : http_transport_context structure ptr -> http_config structure ptr -> c_abstract_http_error_t

(**  Select between the modern NSURLSession C-bridge and legacy CFStream.    When compiled with `MACOSX_DEPLOYMENT_TARGET >= 10.11`, deprecated   `CFReadStreamCreateForHTTPRequest` APIs are omitted at compile time and   attempting to disable `NSURLSession` returns `C_ABSTRACT_HTTP_ERR_NOTSUP`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Foreign call result. *)
val http_apple_set_use_nsurlsession : http_transport_context structure ptr -> int32 -> c_abstract_http_error_t

(**  The send implementation for Apple.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val http_apple_send : http_transport_context structure ptr -> http_request structure ptr -> (c_abstract_http_error_t * http_response structure ptr)

(**  The send_multi implementation for Apple.   Matches `http_send_multi_fn` signature.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val http_apple_send_multi : http_transport_context structure ptr -> modality_event_loop structure ptr -> http_multi_request structure ptr -> (c_abstract_http_error_t * http_future structure ptr)

(** Lifts a Ctypes [c_abstract_http_error_t] status value into the unified
    [Ocaml_abstract_http.Error.t] result algebra.
    @param detail Optional diagnostic context string.
    @param operation Name of the C function returning [rc].
    @param rc Decoded Ctypes [c_abstract_http_error_t] status variant.
    @return [Ok ()] when [`C_abstract_http_success], or [Error err] mapped to host OS `errno`. *)
val check_rc :
  ?detail:string ->
  operation:string ->
  c_abstract_http_error_t ->
  (unit, Ocaml_abstract_http.Error.t) result
