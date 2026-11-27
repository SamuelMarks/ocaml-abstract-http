(** Zero-dependency OCaml 5.5 native FFI bindings for cah. *)

(** C enumeration constants. *)
module C_abstract_http_error = struct
  (** Enumerator (C_ABSTRACT_HTTP_SUCCESS). *)
  let c_abstract_http_success = 0

  (** Enumerator (C_ABSTRACT_HTTP_ERR_INVAL). *)
  let c_abstract_http_err_inval = (-1)

  (** Enumerator (C_ABSTRACT_HTTP_ERR_NOMEM). *)
  let c_abstract_http_err_nomem = (-2)

  (** Enumerator (C_ABSTRACT_HTTP_ERR_IO). *)
  let c_abstract_http_err_io = (-3)

  (** Enumerator (C_ABSTRACT_HTTP_ERR_NOTSUP). *)
  let c_abstract_http_err_notsup = (-4)

  (** Enumerator (C_ABSTRACT_HTTP_ERR_TIMEOUT). *)
  let c_abstract_http_err_timeout = (-5)

  (** Enumerator (C_ABSTRACT_HTTP_ERR_SYSCALL). *)
  let c_abstract_http_err_syscall = (-6)

  (** Enumerator (C_ABSTRACT_HTTP_ERR_WS_FRAMING). *)
  let c_abstract_http_err_ws_framing = (-1001)

  (** Enumerator (C_ABSTRACT_HTTP_ERR_WS_HANDSHAKE). *)
  let c_abstract_http_err_ws_handshake = (-1002)

  (** Enumerator (C_ABSTRACT_HTTP_ERR_SSE_PARSE). *)
  let c_abstract_http_err_sse_parse = (-1003)

  (** Enumerator (C_ABSTRACT_HTTP_ERR_SSE_OOM). *)
  let c_abstract_http_err_sse_oom = (-1004)

  (** Enumerator (C_ABSTRACT_HTTP_ERR_WS_CLOSED). *)
  let c_abstract_http_err_ws_closed = (-1005)

  (** Queries host OS compile-time value of (C_ABSTRACT_HTTP_ERR_ACCES).
      @param () Unit argument.
      @return Exact host C enumerator integer value. *)
  external c_abstract_http_err_acces_const : unit -> int = "cdd_ocaml_const_c_abstract_http_err_acces"

  (** Enumerator (C_ABSTRACT_HTTP_ERR_ACCES). *)
  let c_abstract_http_err_acces = c_abstract_http_err_acces_const ()

  (** Queries host OS compile-time value of (C_ABSTRACT_HTTP_ERR_EXIST).
      @param () Unit argument.
      @return Exact host C enumerator integer value. *)
  external c_abstract_http_err_exist_const : unit -> int = "cdd_ocaml_const_c_abstract_http_err_exist"

  (** Enumerator (C_ABSTRACT_HTTP_ERR_EXIST). *)
  let c_abstract_http_err_exist = c_abstract_http_err_exist_const ()

  (** Queries host OS compile-time value of (C_ABSTRACT_HTTP_ERR_LOOP).
      @param () Unit argument.
      @return Exact host C enumerator integer value. *)
  external c_abstract_http_err_loop_const : unit -> int = "cdd_ocaml_const_c_abstract_http_err_loop"

  (** Enumerator (C_ABSTRACT_HTTP_ERR_LOOP). *)
  let c_abstract_http_err_loop = c_abstract_http_err_loop_const ()

  (** Enumerator (C_ABSTRACT_HTTP_ERR_MSGSIZE). *)
  let c_abstract_http_err_msgsize = 90

  (** Queries host OS compile-time value of (C_ABSTRACT_HTTP_ERR_CONNREFUSED).
      @param () Unit argument.
      @return Exact host C enumerator integer value. *)
  external c_abstract_http_err_connrefused_const : unit -> int = "cdd_ocaml_const_c_abstract_http_err_connrefused"

  (** Enumerator (C_ABSTRACT_HTTP_ERR_CONNREFUSED). *)
  let c_abstract_http_err_connrefused = c_abstract_http_err_connrefused_const ()

  (** Queries host OS compile-time value of (C_ABSTRACT_HTTP_ERR_HOSTUNREACH).
      @param () Unit argument.
      @return Exact host C enumerator integer value. *)
  external c_abstract_http_err_hostunreach_const : unit -> int = "cdd_ocaml_const_c_abstract_http_err_hostunreach"

  (** Enumerator (C_ABSTRACT_HTTP_ERR_HOSTUNREACH). *)
  let c_abstract_http_err_hostunreach = c_abstract_http_err_hostunreach_const ()

  (** Queries host OS compile-time value of (C_ABSTRACT_HTTP_ERR_CANCELED).
      @param () Unit argument.
      @return Exact host C enumerator integer value. *)
  external c_abstract_http_err_canceled_const : unit -> int = "cdd_ocaml_const_c_abstract_http_err_canceled"

  (** Enumerator (C_ABSTRACT_HTTP_ERR_CANCELED). *)
  let c_abstract_http_err_canceled = c_abstract_http_err_canceled_const ()
end

(** Integer representation of (c_abstract_http_error). *)
type c_abstract_http_error = int

(** C enumeration constants. *)
module HttpMethod = struct
  (** Enumerator (HTTP_GET). *)
  let http_get = 0

  (** Enumerator (HTTP_POST). *)
  let http_post = 1

  (** Enumerator (HTTP_PUT). *)
  let http_put = 2

  (** Enumerator (HTTP_DELETE). *)
  let http_delete = 3

  (** Enumerator (HTTP_PATCH). *)
  let http_patch = 4

  (** Enumerator (HTTP_HEAD). *)
  let http_head = 5

  (** Enumerator (HTTP_OPTIONS). *)
  let http_options = 6

  (** Enumerator (HTTP_TRACE). *)
  let http_trace = 7

  (** Enumerator (HTTP_QUERY). *)
  let http_query = 8

  (** Enumerator (HTTP_CONNECT). *)
  let http_connect = 9
end

(** Integer representation of (HttpMethod). *)
type http_method = int

(** C enumeration constants. *)
module HttpRetryPolicy = struct
  (** Enumerator (HTTP_RETRY_NONE). *)
  let http_retry_none = 0

  (** Enumerator (HTTP_RETRY_LINEAR). *)
  let http_retry_linear = 1

  (** Enumerator (HTTP_RETRY_EXPONENTIAL). *)
  let http_retry_exponential = 2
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
external sizeof_http_header : unit -> int = "cdd_ocaml_sizeof_http_header"

(** Queries host C `offsetof(struct HttpHeader, key)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `key`. *)
external offsetof_http_header_key : unit -> int = "cdd_ocaml_offsetof_http_header_key"

(** Queries host C `offsetof(struct HttpHeader, value)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `value`. *)
external offsetof_http_header_value : unit -> int = "cdd_ocaml_offsetof_http_header_value"

(** Foreign C struct binding. *)
type http_headers = {
  headers : nativeint;  (** Struct member field. *)
  count : int;  (** < Dynamic array of headers *)
  capacity : int;  (** < Number of headers used *)
}

(** Queries host C `sizeof(struct HttpHeaders)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpHeaders` in bytes. *)
external sizeof_http_headers : unit -> int = "cdd_ocaml_sizeof_http_headers"

(** Queries host C `offsetof(struct HttpHeaders, headers)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `headers`. *)
external offsetof_http_headers_headers : unit -> int = "cdd_ocaml_offsetof_http_headers_headers"

(** Queries host C `offsetof(struct HttpHeaders, count)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `count`. *)
external offsetof_http_headers_count : unit -> int = "cdd_ocaml_offsetof_http_headers_count"

(** Queries host C `offsetof(struct HttpHeaders, capacity)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `capacity`. *)
external offsetof_http_headers_capacity : unit -> int = "cdd_ocaml_offsetof_http_headers_capacity"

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
external sizeof_http_part : unit -> int = "cdd_ocaml_sizeof_http_part"

(** Queries host C `offsetof(struct HttpPart, name)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `name`. *)
external offsetof_http_part_name : unit -> int = "cdd_ocaml_offsetof_http_part_name"

(** Queries host C `offsetof(struct HttpPart, filename)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `filename`. *)
external offsetof_http_part_filename : unit -> int = "cdd_ocaml_offsetof_http_part_filename"

(** Queries host C `offsetof(struct HttpPart, content_type)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `content_type`. *)
external offsetof_http_part_content_type : unit -> int = "cdd_ocaml_offsetof_http_part_content_type"

(** Queries host C `offsetof(struct HttpPart, headers)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `headers`. *)
external offsetof_http_part_headers : unit -> int = "cdd_ocaml_offsetof_http_part_headers"

(** Queries host C `offsetof(struct HttpPart, data)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `data`. *)
external offsetof_http_part_data : unit -> int = "cdd_ocaml_offsetof_http_part_data"

(** Queries host C `offsetof(struct HttpPart, data_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `data_len`. *)
external offsetof_http_part_data_len : unit -> int = "cdd_ocaml_offsetof_http_part_data_len"

(** Foreign C struct binding. *)
type http_parts = {
  parts : nativeint;  (** Struct member field. *)
  count : int;  (** < Dynamic array of parts *)
  capacity : int;  (** < Number of parts used *)
}

(** Queries host C `sizeof(struct HttpParts)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpParts` in bytes. *)
external sizeof_http_parts : unit -> int = "cdd_ocaml_sizeof_http_parts"

(** Queries host C `offsetof(struct HttpParts, parts)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `parts`. *)
external offsetof_http_parts_parts : unit -> int = "cdd_ocaml_offsetof_http_parts_parts"

(** Queries host C `offsetof(struct HttpParts, count)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `count`. *)
external offsetof_http_parts_count : unit -> int = "cdd_ocaml_offsetof_http_parts_count"

(** Queries host C `offsetof(struct HttpParts, capacity)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `capacity`. *)
external offsetof_http_parts_capacity : unit -> int = "cdd_ocaml_offsetof_http_parts_capacity"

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
external sizeof_http_request : unit -> int = "cdd_ocaml_sizeof_http_request"

(** Queries host C `offsetof(struct HttpRequest, url)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `url`. *)
external offsetof_http_request_url : unit -> int = "cdd_ocaml_offsetof_http_request_url"

(** Queries host C `offsetof(struct HttpRequest, method)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `method`. *)
external offsetof_http_request_method_ : unit -> int = "cdd_ocaml_offsetof_http_request_method_"

(** Queries host C `offsetof(struct HttpRequest, headers)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `headers`. *)
external offsetof_http_request_headers : unit -> int = "cdd_ocaml_offsetof_http_request_headers"

(** Queries host C `offsetof(struct HttpRequest, body)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `body`. *)
external offsetof_http_request_body : unit -> int = "cdd_ocaml_offsetof_http_request_body"

(** Queries host C `offsetof(struct HttpRequest, body_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `body_len`. *)
external offsetof_http_request_body_len : unit -> int = "cdd_ocaml_offsetof_http_request_body_len"

(** Queries host C `offsetof(struct HttpRequest, parts)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `parts`. *)
external offsetof_http_request_parts : unit -> int = "cdd_ocaml_offsetof_http_request_parts"

(** Queries host C `offsetof(struct HttpRequest, on_chunk)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `on_chunk`. *)
external offsetof_http_request_on_chunk : unit -> int = "cdd_ocaml_offsetof_http_request_on_chunk"

(** Queries host C `offsetof(struct HttpRequest, on_chunk_user_data)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `on_chunk_user_data`. *)
external offsetof_http_request_on_chunk_user_data : unit -> int = "cdd_ocaml_offsetof_http_request_on_chunk_user_data"

(** Queries host C `offsetof(struct HttpRequest, read_chunk)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `read_chunk`. *)
external offsetof_http_request_read_chunk : unit -> int = "cdd_ocaml_offsetof_http_request_read_chunk"

(** Queries host C `offsetof(struct HttpRequest, read_chunk_user_data)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `read_chunk_user_data`. *)
external offsetof_http_request_read_chunk_user_data : unit -> int = "cdd_ocaml_offsetof_http_request_read_chunk_user_data"

(** Queries host C `offsetof(struct HttpRequest, expected_body_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `expected_body_len`. *)
external offsetof_http_request_expected_body_len : unit -> int = "cdd_ocaml_offsetof_http_request_expected_body_len"

(** Queries host C `offsetof(struct HttpRequest, on_progress)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `on_progress`. *)
external offsetof_http_request_on_progress : unit -> int = "cdd_ocaml_offsetof_http_request_on_progress"

(** Queries host C `offsetof(struct HttpRequest, on_progress_user_data)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `on_progress_user_data`. *)
external offsetof_http_request_on_progress_user_data : unit -> int = "cdd_ocaml_offsetof_http_request_on_progress_user_data"

(** Queries host C `offsetof(struct HttpRequest, cancel_token)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `cancel_token`. *)
external offsetof_http_request_cancel_token : unit -> int = "cdd_ocaml_offsetof_http_request_cancel_token"

(** Queries host C `offsetof(struct HttpRequest, ws_ctx)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `ws_ctx`. *)
external offsetof_http_request_ws_ctx : unit -> int = "cdd_ocaml_offsetof_http_request_ws_ctx"

(** Queries host C `offsetof(struct HttpRequest, sse_ctx)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `sse_ctx`. *)
external offsetof_http_request_sse_ctx : unit -> int = "cdd_ocaml_offsetof_http_request_sse_ctx"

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
external sizeof_http_response : unit -> int = "cdd_ocaml_sizeof_http_response"

(** Queries host C `offsetof(struct HttpResponse, status_code)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `status_code`. *)
external offsetof_http_response_status_code : unit -> int = "cdd_ocaml_offsetof_http_response_status_code"

(** Queries host C `offsetof(struct HttpResponse, headers)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `headers`. *)
external offsetof_http_response_headers : unit -> int = "cdd_ocaml_offsetof_http_response_headers"

(** Queries host C `offsetof(struct HttpResponse, body)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `body`. *)
external offsetof_http_response_body : unit -> int = "cdd_ocaml_offsetof_http_response_body"

(** Queries host C `offsetof(struct HttpResponse, body_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `body_len`. *)
external offsetof_http_response_body_len : unit -> int = "cdd_ocaml_offsetof_http_response_body_len"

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
external sizeof_http_cookie : unit -> int = "cdd_ocaml_sizeof_http_cookie"

(** Queries host C `offsetof(struct HttpCookie, name)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `name`. *)
external offsetof_http_cookie_name : unit -> int = "cdd_ocaml_offsetof_http_cookie_name"

(** Queries host C `offsetof(struct HttpCookie, value)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `value`. *)
external offsetof_http_cookie_value : unit -> int = "cdd_ocaml_offsetof_http_cookie_value"

(** Queries host C `offsetof(struct HttpCookie, domain)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `domain`. *)
external offsetof_http_cookie_domain : unit -> int = "cdd_ocaml_offsetof_http_cookie_domain"

(** Queries host C `offsetof(struct HttpCookie, path)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `path`. *)
external offsetof_http_cookie_path : unit -> int = "cdd_ocaml_offsetof_http_cookie_path"

(** Queries host C `offsetof(struct HttpCookie, same_site)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `same_site`. *)
external offsetof_http_cookie_same_site : unit -> int = "cdd_ocaml_offsetof_http_cookie_same_site"

(** Queries host C `offsetof(struct HttpCookie, expires)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `expires`. *)
external offsetof_http_cookie_expires : unit -> int = "cdd_ocaml_offsetof_http_cookie_expires"

(** Queries host C `offsetof(struct HttpCookie, secure)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `secure`. *)
external offsetof_http_cookie_secure : unit -> int = "cdd_ocaml_offsetof_http_cookie_secure"

(** Queries host C `offsetof(struct HttpCookie, http_only)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `http_only`. *)
external offsetof_http_cookie_http_only : unit -> int = "cdd_ocaml_offsetof_http_cookie_http_only"

(** Foreign C struct binding. *)
type http_cookie_jar = {
  cookies : nativeint;  (** Struct member field. *)
  count : int;  (** < Dynamic array of cookies *)
  capacity : int;  (** < Number of cookies stored *)
}

(** Queries host C `sizeof(struct HttpCookieJar)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpCookieJar` in bytes. *)
external sizeof_http_cookie_jar : unit -> int = "cdd_ocaml_sizeof_http_cookie_jar"

(** Queries host C `offsetof(struct HttpCookieJar, cookies)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `cookies`. *)
external offsetof_http_cookie_jar_cookies : unit -> int = "cdd_ocaml_offsetof_http_cookie_jar_cookies"

(** Queries host C `offsetof(struct HttpCookieJar, count)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `count`. *)
external offsetof_http_cookie_jar_count : unit -> int = "cdd_ocaml_offsetof_http_cookie_jar_count"

(** Queries host C `offsetof(struct HttpCookieJar, capacity)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `capacity`. *)
external offsetof_http_cookie_jar_capacity : unit -> int = "cdd_ocaml_offsetof_http_cookie_jar_capacity"

(** C enumeration constants. *)
module ExecutionModality = struct
  (** Enumerator (MODALITY_SYNC). *)
  let modality_sync = 0

  (** Enumerator (MODALITY_ASYNC). *)
  let modality_async = 1

  (** Enumerator (MODALITY_THREAD_POOL). *)
  let modality_thread_pool = 2

  (** Enumerator (MODALITY_MULTIPROCESS). *)
  let modality_multiprocess = 3

  (** Enumerator (MODALITY_GREENTHREAD). *)
  let modality_greenthread = 4

  (** Enumerator (MODALITY_MESSAGE_PASSING). *)
  let modality_message_passing = 5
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
external sizeof_modality_context : unit -> int = "cdd_ocaml_sizeof_modality_context"

(** Queries host C `offsetof(struct ModalityContext, modality)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `modality`. *)
external offsetof_modality_context_modality : unit -> int = "cdd_ocaml_offsetof_modality_context_modality"

(** Queries host C `offsetof(struct ModalityContext, internal_ctx)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `internal_ctx`. *)
external offsetof_modality_context_internal_ctx : unit -> int = "cdd_ocaml_offsetof_modality_context_internal_ctx"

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
external sizeof_http_future : unit -> int = "cdd_ocaml_sizeof_http_future"

(** Queries host C `offsetof(struct HttpFuture, is_ready)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `is_ready`. *)
external offsetof_http_future_is_ready : unit -> int = "cdd_ocaml_offsetof_http_future_is_ready"

(** Queries host C `offsetof(struct HttpFuture, error_code)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `error_code`. *)
external offsetof_http_future_error_code : unit -> int = "cdd_ocaml_offsetof_http_future_error_code"

(** Queries host C `offsetof(struct HttpFuture, response)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `response`. *)
external offsetof_http_future_response : unit -> int = "cdd_ocaml_offsetof_http_future_response"

(** Queries host C `offsetof(struct HttpFuture, internal_state)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `internal_state`. *)
external offsetof_http_future_internal_state : unit -> int = "cdd_ocaml_offsetof_http_future_internal_state"

(** Foreign C struct binding. *)
type http_multi_request = {
  requests : nativeint;  (** Struct member field. *)
  count : int;  (** < Array of pointers to requests *)
  capacity : int;  (** < Number of requests *)
}

(** Queries host C `sizeof(struct HttpMultiRequest)` in bytes.
    @param () Unit argument.
    @return Size of `struct HttpMultiRequest` in bytes. *)
external sizeof_http_multi_request : unit -> int = "cdd_ocaml_sizeof_http_multi_request"

(** Queries host C `offsetof(struct HttpMultiRequest, requests)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `requests`. *)
external offsetof_http_multi_request_requests : unit -> int = "cdd_ocaml_offsetof_http_multi_request_requests"

(** Queries host C `offsetof(struct HttpMultiRequest, count)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `count`. *)
external offsetof_http_multi_request_count : unit -> int = "cdd_ocaml_offsetof_http_multi_request_count"

(** Queries host C `offsetof(struct HttpMultiRequest, capacity)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `capacity`. *)
external offsetof_http_multi_request_capacity : unit -> int = "cdd_ocaml_offsetof_http_multi_request_capacity"

(** C enumeration constants. *)
module HttpVersion = struct
  (** Enumerator (HTTP_VERSION_DEFAULT). *)
  let http_version_default = 0

  (** Enumerator (HTTP_VERSION_1_0). *)
  let http_version_1_0 = 1

  (** Enumerator (HTTP_VERSION_1_1). *)
  let http_version_1_1 = 2

  (** Enumerator (HTTP_VERSION_2). *)
  let http_version_2 = 4

  (** Enumerator (HTTP_VERSION_3). *)
  let http_version_3 = 8

  (** Enumerator (HTTP_VERSION_ANY). *)
  let http_version_any = 15
end

(** Integer representation of (HttpVersion). *)
type http_version = int

(** C enumeration constants. *)
module HttpTlsVersion = struct
  (** Enumerator (HTTP_TLS_VERSION_DEFAULT). *)
  let http_tls_version_default = 0

  (** Enumerator (HTTP_TLS_VERSION_1_0). *)
  let http_tls_version_1_0 = 1

  (** Enumerator (HTTP_TLS_VERSION_1_1). *)
  let http_tls_version_1_1 = 2

  (** Enumerator (HTTP_TLS_VERSION_1_2). *)
  let http_tls_version_1_2 = 4

  (** Enumerator (HTTP_TLS_VERSION_1_3). *)
  let http_tls_version_1_3 = 8

  (** Enumerator (HTTP_TLS_VERSION_ANY). *)
  let http_tls_version_any = 15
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
external sizeof_http_config : unit -> int = "cdd_ocaml_sizeof_http_config"

(** Queries host C `offsetof(struct HttpConfig, timeout_ms)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `timeout_ms`. *)
external offsetof_http_config_timeout_ms : unit -> int = "cdd_ocaml_offsetof_http_config_timeout_ms"

(** Queries host C `offsetof(struct HttpConfig, connect_timeout_ms)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `connect_timeout_ms`. *)
external offsetof_http_config_connect_timeout_ms : unit -> int = "cdd_ocaml_offsetof_http_config_connect_timeout_ms"

(** Queries host C `offsetof(struct HttpConfig, read_timeout_ms)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `read_timeout_ms`. *)
external offsetof_http_config_read_timeout_ms : unit -> int = "cdd_ocaml_offsetof_http_config_read_timeout_ms"

(** Queries host C `offsetof(struct HttpConfig, write_timeout_ms)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `write_timeout_ms`. *)
external offsetof_http_config_write_timeout_ms : unit -> int = "cdd_ocaml_offsetof_http_config_write_timeout_ms"

(** Queries host C `offsetof(struct HttpConfig, verify_peer)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `verify_peer`. *)
external offsetof_http_config_verify_peer : unit -> int = "cdd_ocaml_offsetof_http_config_verify_peer"

(** Queries host C `offsetof(struct HttpConfig, verify_host)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `verify_host`. *)
external offsetof_http_config_verify_host : unit -> int = "cdd_ocaml_offsetof_http_config_verify_host"

(** Queries host C `offsetof(struct HttpConfig, follow_redirects)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `follow_redirects`. *)
external offsetof_http_config_follow_redirects : unit -> int = "cdd_ocaml_offsetof_http_config_follow_redirects"

(** Queries host C `offsetof(struct HttpConfig, user_agent)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `user_agent`. *)
external offsetof_http_config_user_agent : unit -> int = "cdd_ocaml_offsetof_http_config_user_agent"

(** Queries host C `offsetof(struct HttpConfig, proxy_url)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `proxy_url`. *)
external offsetof_http_config_proxy_url : unit -> int = "cdd_ocaml_offsetof_http_config_proxy_url"

(** Queries host C `offsetof(struct HttpConfig, proxy_username)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `proxy_username`. *)
external offsetof_http_config_proxy_username : unit -> int = "cdd_ocaml_offsetof_http_config_proxy_username"

(** Queries host C `offsetof(struct HttpConfig, proxy_password)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `proxy_password`. *)
external offsetof_http_config_proxy_password : unit -> int = "cdd_ocaml_offsetof_http_config_proxy_password"

(** Queries host C `offsetof(struct HttpConfig, retry_count)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `retry_count`. *)
external offsetof_http_config_retry_count : unit -> int = "cdd_ocaml_offsetof_http_config_retry_count"

(** Queries host C `offsetof(struct HttpConfig, retry_policy)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `retry_policy`. *)
external offsetof_http_config_retry_policy : unit -> int = "cdd_ocaml_offsetof_http_config_retry_policy"

(** Queries host C `offsetof(struct HttpConfig, cookie_jar)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `cookie_jar`. *)
external offsetof_http_config_cookie_jar : unit -> int = "cdd_ocaml_offsetof_http_config_cookie_jar"

(** Queries host C `offsetof(struct HttpConfig, modality)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `modality`. *)
external offsetof_http_config_modality : unit -> int = "cdd_ocaml_offsetof_http_config_modality"

(** Queries host C `offsetof(struct HttpConfig, min_threads)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `min_threads`. *)
external offsetof_http_config_min_threads : unit -> int = "cdd_ocaml_offsetof_http_config_min_threads"

(** Queries host C `offsetof(struct HttpConfig, max_threads)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `max_threads`. *)
external offsetof_http_config_max_threads : unit -> int = "cdd_ocaml_offsetof_http_config_max_threads"

(** Queries host C `offsetof(struct HttpConfig, version_mask)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `version_mask`. *)
external offsetof_http_config_version_mask : unit -> int = "cdd_ocaml_offsetof_http_config_version_mask"

(** Queries host C `offsetof(struct HttpConfig, tls_version_mask)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `tls_version_mask`. *)
external offsetof_http_config_tls_version_mask : unit -> int = "cdd_ocaml_offsetof_http_config_tls_version_mask"

(** Queries host C `offsetof(struct HttpConfig, http3_fallback)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `http3_fallback`. *)
external offsetof_http_config_http3_fallback : unit -> int = "cdd_ocaml_offsetof_http_config_http3_fallback"

(** Queries host C `offsetof(struct HttpConfig, ca_path)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `ca_path`. *)
external offsetof_http_config_ca_path : unit -> int = "cdd_ocaml_offsetof_http_config_ca_path"

(** Queries host C `offsetof(struct HttpConfig, ca_buffer)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `ca_buffer`. *)
external offsetof_http_config_ca_buffer : unit -> int = "cdd_ocaml_offsetof_http_config_ca_buffer"

(** Queries host C `offsetof(struct HttpConfig, ca_buffer_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `ca_buffer_len`. *)
external offsetof_http_config_ca_buffer_len : unit -> int = "cdd_ocaml_offsetof_http_config_ca_buffer_len"

(** Queries host C `offsetof(struct HttpConfig, client_cert_path)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `client_cert_path`. *)
external offsetof_http_config_client_cert_path : unit -> int = "cdd_ocaml_offsetof_http_config_client_cert_path"

(** Queries host C `offsetof(struct HttpConfig, client_key_path)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `client_key_path`. *)
external offsetof_http_config_client_key_path : unit -> int = "cdd_ocaml_offsetof_http_config_client_key_path"

(** Queries host C `offsetof(struct HttpConfig, cert_pin_sha256)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `cert_pin_sha256`. *)
external offsetof_http_config_cert_pin_sha256 : unit -> int = "cdd_ocaml_offsetof_http_config_cert_pin_sha256"

(** Queries host C `offsetof(struct HttpConfig, keep_alive_enabled)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `keep_alive_enabled`. *)
external offsetof_http_config_keep_alive_enabled : unit -> int = "cdd_ocaml_offsetof_http_config_keep_alive_enabled"

(** Queries host C `offsetof(struct HttpConfig, keep_alive_idle_ms)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `keep_alive_idle_ms`. *)
external offsetof_http_config_keep_alive_idle_ms : unit -> int = "cdd_ocaml_offsetof_http_config_keep_alive_idle_ms"

(** Queries host C `offsetof(struct HttpConfig, max_idle_conns)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `max_idle_conns`. *)
external offsetof_http_config_max_idle_conns : unit -> int = "cdd_ocaml_offsetof_http_config_max_idle_conns"

(**  Opaque structure representing the transport backend context. *)
type http_transport_context = external "cdd_ocaml_http_transport_context"

(** Wraps a raw C pointer address into opaque handle (http_transport_context).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external http_transport_context_of_ptr : nativeint -> http_transport_context = "cdd_ocaml_http_transport_context_of_ptr"

(** Extracts the raw C pointer address from opaque handle (http_transport_context).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external http_transport_context_to_ptr : http_transport_context -> nativeint = "cdd_ocaml_http_transport_context_to_ptr"

(** Checks whether opaque handle (http_transport_context) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external http_transport_context_is_valid : http_transport_context -> bool = "cdd_ocaml_http_transport_context_is_valid"

(** C typedef alias. *)
type http_send_fn = nativeint

(**  Opaque structure representing the asynchronous event loop. *)
type modality_event_loop = external "cdd_ocaml_modality_event_loop"

(** Wraps a raw C pointer address into opaque handle (modality_event_loop).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external modality_event_loop_of_ptr : nativeint -> modality_event_loop = "cdd_ocaml_modality_event_loop_of_ptr"

(** Extracts the raw C pointer address from opaque handle (modality_event_loop).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external modality_event_loop_to_ptr : modality_event_loop -> nativeint = "cdd_ocaml_modality_event_loop_to_ptr"

(** Checks whether opaque handle (modality_event_loop) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external modality_event_loop_is_valid : modality_event_loop -> bool = "cdd_ocaml_modality_event_loop_is_valid"

(** C typedef alias. *)
type http_send_multi_fn = nativeint

(**  Opaque structure representing the thread pool. *)
type abstract_http_thread_pool = external "cdd_ocaml_abstract_http_thread_pool"

(** Wraps a raw C pointer address into opaque handle (abstract_http_thread_pool).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external abstract_http_thread_pool_of_ptr : nativeint -> abstract_http_thread_pool = "cdd_ocaml_abstract_http_thread_pool_of_ptr"

(** Extracts the raw C pointer address from opaque handle (abstract_http_thread_pool).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external abstract_http_thread_pool_to_ptr : abstract_http_thread_pool -> nativeint = "cdd_ocaml_abstract_http_thread_pool_to_ptr"

(** Checks whether opaque handle (abstract_http_thread_pool) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external abstract_http_thread_pool_is_valid : abstract_http_thread_pool -> bool = "cdd_ocaml_abstract_http_thread_pool_is_valid"

(**  Opaque structure representing the actor message bus. *)
type abstract_http_message_bus = external "cdd_ocaml_abstract_http_message_bus"

(** Wraps a raw C pointer address into opaque handle (abstract_http_message_bus).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external abstract_http_message_bus_of_ptr : nativeint -> abstract_http_message_bus = "cdd_ocaml_abstract_http_message_bus_of_ptr"

(** Extracts the raw C pointer address from opaque handle (abstract_http_message_bus).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external abstract_http_message_bus_to_ptr : abstract_http_message_bus -> nativeint = "cdd_ocaml_abstract_http_message_bus_to_ptr"

(** Checks whether opaque handle (abstract_http_message_bus) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external abstract_http_message_bus_is_valid : abstract_http_message_bus -> bool = "cdd_ocaml_abstract_http_message_bus_is_valid"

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
external sizeof_http_client : unit -> int = "cdd_ocaml_sizeof_http_client"

(** Queries host C `offsetof(struct HttpClient, transport)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `transport`. *)
external offsetof_http_client_transport : unit -> int = "cdd_ocaml_offsetof_http_client_transport"

(** Queries host C `offsetof(struct HttpClient, send)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `send`. *)
external offsetof_http_client_send : unit -> int = "cdd_ocaml_offsetof_http_client_send"

(** Queries host C `offsetof(struct HttpClient, send_multi)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `send_multi`. *)
external offsetof_http_client_send_multi : unit -> int = "cdd_ocaml_offsetof_http_client_send_multi"

(** Queries host C `offsetof(struct HttpClient, base_url)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `base_url`. *)
external offsetof_http_client_base_url : unit -> int = "cdd_ocaml_offsetof_http_client_base_url"

(** Queries host C `offsetof(struct HttpClient, config)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `config`. *)
external offsetof_http_client_config : unit -> int = "cdd_ocaml_offsetof_http_client_config"

(** Queries host C `offsetof(struct HttpClient, loop)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `loop`. *)
external offsetof_http_client_loop : unit -> int = "cdd_ocaml_offsetof_http_client_loop"

(** Queries host C `offsetof(struct HttpClient, thread_pool)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `thread_pool`. *)
external offsetof_http_client_thread_pool : unit -> int = "cdd_ocaml_offsetof_http_client_thread_pool"

(** Queries host C `offsetof(struct HttpClient, message_bus)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `message_bus`. *)
external offsetof_http_client_message_bus : unit -> int = "cdd_ocaml_offsetof_http_client_message_bus"

(** Queries host C `offsetof(struct HttpClient, use_multiprocess_ipc)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `use_multiprocess_ipc`. *)
external offsetof_http_client_use_multiprocess_ipc : unit -> int = "cdd_ocaml_offsetof_http_client_use_multiprocess_ipc"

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
external c_abstract_http_strdup : string -> nativeint -> int = "cdd_ocaml_nat_c_abstract_http_strdup"

(**  Send a single HTTP request through the unified client middleware   pipeline.    Resolves relative URLs against `client->base_url`, flattens multipart parts,   injects matching cookies from `client->config.cookie_jar`, executes automatic   retries according to `client->config.retry_count` and   `client->config.retry_policy` (including `Retry-After` headers), and parses   response `Set-Cookie` headers back into `client->config.cookie_jar`.
    @param client Input parameter.
    @param req Input parameter.
    @param res Input parameter.
    @return Operation result. *)
external http_client_send : nativeint -> nativeint -> nativeint -> int = "cdd_ocaml_nat_http_client_send"

(**  Dispatch multiple requests concurrently based on the client's   modality.
    @param client Input parameter.
    @param requests Input parameter.
    @param num_requests Input parameter.
    @param futures Input parameter.
    @param progress_cb Input parameter.
    @param user_data Input parameter.
    @param fail_fast Input parameter.
    @return Operation result. *)
external http_client_send_multi : nativeint -> nativeint -> int -> nativeint -> nativeint -> nativeint -> int32 -> int = "cdd_ocaml_nat_http_client_send_multi_byte" "cdd_ocaml_nat_http_client_send_multi"

(**  Executes the http_headers_init operation.
    @param headers Input parameter.
    @return Operation result. *)
external http_headers_init : nativeint -> int = "cdd_ocaml_nat_http_headers_init"

(**  Executes the http_headers_free operation.
    @param headers Input parameter.
    @return Operation result. *)
external http_headers_free : nativeint -> int = "cdd_ocaml_nat_http_headers_free"

(**  Executes the http_headers_add operation.
    @param headers Input parameter.
    @param key Input parameter.
    @param value Input parameter.
    @return Operation result. *)
external http_headers_add : nativeint -> string -> string -> int = "cdd_ocaml_nat_http_headers_add"

(**  Retrieves the value for a specific header key.
    @param headers Input parameter.
    @param key Input parameter.
    @param out Input parameter.
    @return Operation result. *)
external http_headers_get : nativeint -> string -> nativeint -> int = "cdd_ocaml_nat_http_headers_get"

(**  Removes a header by key.
    @param headers Input parameter.
    @param key Input parameter.
    @return Operation result. *)
external http_headers_remove : nativeint -> string -> int = "cdd_ocaml_nat_http_headers_remove"

(**  Initialize a cookie jar.
    @param jar Input parameter.
    @return Operation result. *)
external http_cookie_jar_init : nativeint -> int = "cdd_ocaml_nat_http_cookie_jar_init"

(**  Free resources held by a cookie jar.
    @param jar Input parameter.
    @return Operation result. *)
external http_cookie_jar_free : nativeint -> int = "cdd_ocaml_nat_http_cookie_jar_free"

(**  Add or update a cookie in the jar.
    @param jar Input parameter.
    @param name Input parameter.
    @param value Input parameter.
    @return Operation result. *)
external http_cookie_jar_set : nativeint -> string -> string -> int = "cdd_ocaml_nat_http_cookie_jar_set"

(**  Get a cookie value from the jar.
    @param jar Input parameter.
    @param name Input parameter.
    @param out Input parameter.
    @return Operation result. *)
external http_cookie_jar_get : nativeint -> string -> nativeint -> int = "cdd_ocaml_nat_http_cookie_jar_get"

(**  Parse an RFC 6265 Set-Cookie header string into the cookie jar.    Extracts cookie name, value, Domain, Path, Expires, Max-Age, Secure,   HttpOnly, and SameSite attributes and inserts or updates the matching entry.
    @param jar Input parameter.
    @param set_cookie_header Input parameter.
    @return Operation result. *)
external http_cookie_jar_parse_set_cookie : nativeint -> string -> int = "cdd_ocaml_nat_http_cookie_jar_parse_set_cookie"

(**  Build an outgoing RFC 6265 Cookie header value for a request URL.    Filters stored cookies by Domain, Path, Secure scheme, and expiration time.   Sets ` out_cookie_header` to NULL with C_ABSTRACT_HTTP_SUCCESS when no   cookies match.
    @param jar Input parameter.
    @param request_url Input parameter.
    @param out_cookie_header Input parameter.
    @return Operation result. *)
external http_cookie_jar_build_header : nativeint -> string -> nativeint -> int = "cdd_ocaml_nat_http_cookie_jar_build_header"

(**  Executes the http_config_init operation.
    @param config Input parameter.
    @return Operation result. *)
external http_config_init : nativeint -> int = "cdd_ocaml_nat_http_config_init"

(**  Executes the http_config_free operation.
    @param config Input parameter.
    @return Operation result. *)
external http_config_free : nativeint -> int = "cdd_ocaml_nat_http_config_free"

(**  Executes the http_client_init operation.
    @param client Input parameter.
    @return Operation result. *)
external http_client_init : nativeint -> int = "cdd_ocaml_nat_http_client_init"

(**  Executes the http_client_free operation.
    @param client Input parameter.
    @return Operation result. *)
external http_client_free : nativeint -> int = "cdd_ocaml_nat_http_client_free"

(**  Executes the http_request_init operation.
    @param req Input parameter.
    @return Operation result. *)
external http_request_init : nativeint -> int = "cdd_ocaml_nat_http_request_init"

(**  Executes the http_request_free operation.
    @param req Input parameter.
    @return Operation result. *)
external http_request_free : nativeint -> int = "cdd_ocaml_nat_http_request_free"

(**  Initialize a ModalityContext.
    @param ctx Input parameter.
    @return Operation result. *)
external http_modality_context_init : nativeint -> int = "cdd_ocaml_nat_http_modality_context_init"

(**  Free a ModalityContext.
    @param ctx Input parameter.
    @return Operation result. *)
external http_modality_context_free : nativeint -> int = "cdd_ocaml_nat_http_modality_context_free"

(**  Initialize a HttpFuture.
    @param future Input parameter.
    @return Operation result. *)
external http_future_init : nativeint -> int = "cdd_ocaml_nat_http_future_init"

(**  Free a HttpFuture.
    @param future Input parameter.
    @return Operation result. *)
external http_future_free : nativeint -> int = "cdd_ocaml_nat_http_future_free"

(**  Wait for a deferred HttpFuture to complete and return its status enum.
    @param future Input parameter.
    @return Operation result. *)
external http_future_await : nativeint -> int = "cdd_ocaml_nat_http_future_await"

(**  Mark an HttpFuture as cancelled and notify any waiting callers.
    @param future Input parameter.
    @return Operation result. *)
external http_future_cancel : nativeint -> int = "cdd_ocaml_nat_http_future_cancel"

(**  Initialize an HttpMultiRequest.
    @param multi Input parameter.
    @return Operation result. *)
external http_multi_request_init : nativeint -> int = "cdd_ocaml_nat_http_multi_request_init"

(**  Free an HttpMultiRequest.
    @param multi Input parameter.
    @return Operation result. *)
external http_multi_request_free : nativeint -> int = "cdd_ocaml_nat_http_multi_request_free"

(**  Add a request to a multi-request struct.
    @param multi Input parameter.
    @param req Input parameter.
    @return Operation result. *)
external http_multi_request_add : nativeint -> nativeint -> int = "cdd_ocaml_nat_http_multi_request_add"

(**  Executes the http_request_set_auth_bearer operation.
    @param req Input parameter.
    @param token Input parameter.
    @return Operation result. *)
external http_request_set_auth_bearer : nativeint -> string -> int = "cdd_ocaml_nat_http_request_set_auth_bearer"

(**  Set HTTP Basic Authorization header with a pre-encoded token.    The token must be the base64-encoded "username:password" string.
    @param req Input parameter.
    @param token Input parameter.
    @return Operation result. *)
external http_request_set_auth_basic : nativeint -> string -> int = "cdd_ocaml_nat_http_request_set_auth_basic"

(**  Set HTTP Basic Authorization header by encoding username and password.    Base64 encodes the "username:password" and applies the Authorization header.
    @param req Input parameter.
    @param username Input parameter.
    @param password Input parameter.
    @return Operation result. *)
external http_request_set_auth_basic_userpwd : nativeint -> string -> string -> int = "cdd_ocaml_nat_http_request_set_auth_basic_userpwd"

(**  Construct an OAuth 2.0 Password Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param req Input parameter.
    @param token_endpoint_url Input parameter.
    @param username Input parameter.
    @param password Input parameter.
    @param client_id Input parameter.
    @param client_secret Input parameter.
    @param scope Input parameter.
    @return Operation result. *)
external http_request_init_oauth2_password_grant : nativeint -> string -> string -> string -> string -> string -> string -> int = "cdd_ocaml_nat_http_request_init_oauth2_password_grant_byte" "cdd_ocaml_nat_http_request_init_oauth2_password_grant"

(**  Construct an OAuth 2.0 Refresh Token Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param req Input parameter.
    @param token_endpoint_url Input parameter.
    @param refresh_token Input parameter.
    @param client_id Input parameter.
    @param client_secret Input parameter.
    @param scope Input parameter.
    @return Operation result. *)
external http_request_init_oauth2_refresh_token_grant : nativeint -> string -> string -> string -> string -> string -> int = "cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant_byte" "cdd_ocaml_nat_http_request_init_oauth2_refresh_token_grant"

(**  Construct an OAuth 2.0 Authorization Code Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param req Input parameter.
    @param token_endpoint_url Input parameter.
    @param code Input parameter.
    @param redirect_uri Input parameter.
    @param client_id Input parameter.
    @param client_secret Input parameter.
    @param code_verifier Input parameter.
    @return Operation result. *)
external http_request_init_oauth2_authorization_code_grant : nativeint -> string -> string -> string -> string -> string -> string -> int = "cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant_byte" "cdd_ocaml_nat_http_request_init_oauth2_authorization_code_grant"

(**  Construct an OAuth 2.0 Client Credentials Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param req Input parameter.
    @param token_endpoint_url Input parameter.
    @param client_id Input parameter.
    @param client_secret Input parameter.
    @param scope Input parameter.
    @return Operation result. *)
external http_request_init_oauth2_client_credentials_grant : nativeint -> string -> string -> string -> string -> int = "cdd_ocaml_nat_http_request_init_oauth2_client_credentials_grant"

(**  Construct an OAuth 2.0 JWT Bearer Grant Request (RFC 7523).    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param req Input parameter.
    @param token_endpoint_url Input parameter.
    @param assertion Input parameter.
    @param scope Input parameter.
    @return Operation result. *)
external http_request_init_oauth2_jwt_bearer_grant : nativeint -> string -> string -> string -> int = "cdd_ocaml_nat_http_request_init_oauth2_jwt_bearer_grant"

(**  Construct an OAuth 2.0 Device Authorization Request (RFC 8628).    Configures the provided HttpRequest object for a POST to the specified device   authorization endpoint.
    @param req Input parameter.
    @param device_endpoint_url Input parameter.
    @param client_id Input parameter.
    @param scope Input parameter.
    @return Operation result. *)
external http_request_init_oauth2_device_authorization_request : nativeint -> string -> string -> string -> int = "cdd_ocaml_nat_http_request_init_oauth2_device_authorization_request"

(**  Construct an OAuth 2.0 Device Access Token Request (RFC 8628).    Configures the provided HttpRequest object for a POST to the token endpoint   to poll for a device code.
    @param req Input parameter.
    @param token_endpoint_url Input parameter.
    @param client_id Input parameter.
    @param device_code Input parameter.
    @return Operation result. *)
external http_request_init_oauth2_device_access_token_request : nativeint -> string -> string -> string -> int = "cdd_ocaml_nat_http_request_init_oauth2_device_access_token_request"

(**  Construct an OAuth 2.0 Token Revocation Request (RFC 7009).    Configures the provided HttpRequest object for a POST to the token revocation   endpoint.
    @param req Input parameter.
    @param revocation_endpoint_url Input parameter.
    @param token Input parameter.
    @param token_type_hint Input parameter.
    @param client_id Input parameter.
    @param client_secret Input parameter.
    @return Operation result. *)
external http_request_init_oauth2_token_revocation : nativeint -> string -> string -> string -> string -> string -> int = "cdd_ocaml_nat_http_request_init_oauth2_token_revocation_byte" "cdd_ocaml_nat_http_request_init_oauth2_token_revocation"

(**  Construct an OAuth 2.0 Token Introspection Request (RFC 7662).    Configures the provided HttpRequest object for a POST to the token   introspection endpoint.
    @param req Input parameter.
    @param introspection_endpoint_url Input parameter.
    @param token Input parameter.
    @param token_type_hint Input parameter.
    @param client_id Input parameter.
    @param client_secret Input parameter.
    @return Operation result. *)
external http_request_init_oauth2_token_introspection : nativeint -> string -> string -> string -> string -> string -> int = "cdd_ocaml_nat_http_request_init_oauth2_token_introspection_byte" "cdd_ocaml_nat_http_request_init_oauth2_token_introspection"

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
external http_oauth2_build_authorization_url : string -> string -> string -> string -> string -> string -> string -> string -> nativeint -> int = "cdd_ocaml_nat_http_oauth2_build_authorization_url_byte" "cdd_ocaml_nat_http_oauth2_build_authorization_url"

(**  Synchronous localhost server intercept for OAuth 2.0 loopback flow.    Starts a minimal HTTP server on 127.0.0.1 at the specified port, accepts   exactly one incoming connection, parses the HTTP GET request line for   query parameters ('code', 'state', 'error', 'error_description'), and   responds with the provided HTML success/failure message.
    @param port Input parameter.
    @param html_response Input parameter.
    @param out_code Input parameter.
    @param out_state Input parameter.
    @param out_error Input parameter.
    @param out_error_desc Input parameter.
    @return Operation result. *)
external http_oauth2_localhost_intercept : int -> string -> nativeint -> nativeint -> nativeint -> nativeint -> int = "cdd_ocaml_nat_http_oauth2_localhost_intercept_byte" "cdd_ocaml_nat_http_oauth2_localhost_intercept"

(**  Executes the http_response_init operation.
    @param res Input parameter.
    @return Operation result. *)
external http_response_init : nativeint -> int = "cdd_ocaml_nat_http_response_init"

(**  Executes the http_response_free operation.
    @param res Input parameter.
    @return Operation result. *)
external http_response_free : nativeint -> int = "cdd_ocaml_nat_http_response_free"

(**  Saves an HTTP response to a file.
    @param res Input parameter.
    @param path Input parameter.
    @return Operation result. *)
external http_response_save_to_file : nativeint -> string -> int = "cdd_ocaml_nat_http_response_save_to_file"

(**  Initialize parts container.
    @param parts Input parameter.
    @return Operation result. *)
external http_parts_init : nativeint -> int = "cdd_ocaml_nat_http_parts_init"

(**  Free parts container contents.
    @param parts Input parameter.
    @return Operation result. *)
external http_parts_free : nativeint -> int = "cdd_ocaml_nat_http_parts_free"

(**  Add a part to the request.
    @param req Input parameter.
    @param name Input parameter.
    @param filename Input parameter.
    @param content_type Input parameter.
    @param data Input parameter.
    @param data_len Input parameter.
    @return Operation result. *)
external http_request_add_part : nativeint -> string -> string -> string -> nativeint -> int -> int = "cdd_ocaml_nat_http_request_add_part_byte" "cdd_ocaml_nat_http_request_add_part"

(**  Add a header to the most recently added multipart part.
    @param req Input parameter.
    @param key Input parameter.
    @param value Input parameter.
    @return Operation result. *)
external http_request_add_part_header_last : nativeint -> string -> string -> int = "cdd_ocaml_nat_http_request_add_part_header_last"

(**  Flatten parts into a single multipart/form-data body buffer.    Generates the boundary, headers, and payload for all parts, concatenates them   into `req->body`, and sets the `Content-Type` header on `req`.   Used by transport layers that lack native multipart support or for   consistency.
    @param req Input parameter.
    @return Operation result. *)
external http_request_flatten_parts : nativeint -> int = "cdd_ocaml_nat_http_request_flatten_parts"

(** C enumeration constants. *)
module CmpModality = struct
  (** Enumerator (CMP_MODALITY_SYNC_SINGLE). *)
  let cmp_modality_sync_single = 0

  (** Enumerator (CMP_MODALITY_SYNC_MULTI). *)
  let cmp_modality_sync_multi = 1

  (** Enumerator (CMP_MODALITY_ASYNC_SINGLE). *)
  let cmp_modality_async_single = 2

  (** Enumerator (CMP_MODALITY_ASYNC_MULTI). *)
  let cmp_modality_async_multi = 3

  (** Enumerator (CMP_MODALITY_GREENTHREADS). *)
  let cmp_modality_greenthreads = 4

  (** Enumerator (CMP_MODALITY_MULTIPROCESS_ACTOR). *)
  let cmp_modality_multiprocess_actor = 5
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
external sizeof_cmp_app_config : unit -> int = "cdd_ocaml_sizeof_cmp_app_config"

(** Queries host C `offsetof(struct CmpAppConfig, modality)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `modality`. *)
external offsetof_cmp_app_config_modality : unit -> int = "cdd_ocaml_offsetof_cmp_app_config_modality"

(** Queries host C `offsetof(struct CmpAppConfig, min_threads)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `min_threads`. *)
external offsetof_cmp_app_config_min_threads : unit -> int = "cdd_ocaml_offsetof_cmp_app_config_min_threads"

(** Queries host C `offsetof(struct CmpAppConfig, max_threads)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `max_threads`. *)
external offsetof_cmp_app_config_max_threads : unit -> int = "cdd_ocaml_offsetof_cmp_app_config_max_threads"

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
external sizeof_cmp_progress_binding : unit -> int = "cdd_ocaml_sizeof_cmp_progress_binding"

(** Queries host C `offsetof(struct CmpProgressBinding, ui_component)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `ui_component`. *)
external offsetof_cmp_progress_binding_ui_component : unit -> int = "cdd_ocaml_offsetof_cmp_progress_binding_ui_component"

(** Queries host C `offsetof(struct CmpProgressBinding, update_progress)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `update_progress`. *)
external offsetof_cmp_progress_binding_update_progress : unit -> int = "cdd_ocaml_offsetof_cmp_progress_binding_update_progress"

(** Queries host C `offsetof(struct CmpProgressBinding, cancel_requested)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `cancel_requested`. *)
external offsetof_cmp_progress_binding_cancel_requested : unit -> int = "cdd_ocaml_offsetof_cmp_progress_binding_cancel_requested"

(** Queries host C `offsetof(struct CmpProgressBinding, framework_cb)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `framework_cb`. *)
external offsetof_cmp_progress_binding_framework_cb : unit -> int = "cdd_ocaml_offsetof_cmp_progress_binding_framework_cb"

(** Queries host C `offsetof(struct CmpProgressBinding, context)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `context`. *)
external offsetof_cmp_progress_binding_context : unit -> int = "cdd_ocaml_offsetof_cmp_progress_binding_context"

(** C typedef alias. *)
type cmp_framework_ui_hook_fn = nativeint

(**  Converts a c-multiplatform modality to a c-abstract-http modality.
    @param cmp_mod Input parameter.
    @param out_mod Input parameter.
    @return Operation result. *)
external cmp_http_modality_adapter : int32 -> nativeint -> int = "cdd_ocaml_nat_cmp_http_modality_adapter"

(**  Injects c-multiplatform configuration into the HTTP configuration.    Applies the framework's modality and thread pool limits to the HTTP layer.
    @param cmp_config Input parameter.
    @param http_config Input parameter.
    @return Operation result. *)
external cmp_http_inject_config : cmp_app_config -> nativeint -> int = "cdd_ocaml_nat_cmp_http_inject_config"

(**  Default progress callback that hooks into the CmpProgressBinding.
    @param current_bytes Input parameter.
    @param total_bytes Input parameter.
    @param user_data Input parameter.
    @return Operation result. *)
external cmp_http_progress_adapter : int -> int -> nativeint -> int = "cdd_ocaml_nat_cmp_http_progress_adapter"

(**  Bind a `CmpProgressBinding` (progress hook + cooperative cancellation   flag) onto an `HttpRequest`.    Configures `req->on_progress`, `req->on_progress_user_data`, and   `req->cancel_token` (`&binding->cancel_requested`). Passing `binding == NULL`   detaches any active CMP binding from `req`.
    @param req Input parameter.
    @param binding Input parameter.
    @return Operation result. *)
external cmp_http_bind_request : nativeint -> nativeint -> int = "cdd_ocaml_nat_cmp_http_bind_request"

(** C enumeration constants. *)
module HttpLoopEvent = struct
  (** Enumerator (HTTP_LOOP_READ). *)
  let http_loop_read = 1

  (** Enumerator (HTTP_LOOP_WRITE). *)
  let http_loop_write = 2

  (** Enumerator (HTTP_LOOP_ERROR). *)
  let http_loop_error = 4
end

(** Integer representation of (HttpLoopEvent). *)
type http_loop_event = int

(** C enumeration constants. *)
module HttpLoopBackend = struct
  (** Enumerator (HTTP_LOOP_BACKEND_AUTO). *)
  let http_loop_backend_auto = 0

  (** Enumerator (HTTP_LOOP_BACKEND_SELECT). *)
  let http_loop_backend_select = 1

  (** Enumerator (HTTP_LOOP_BACKEND_EPOLL). *)
  let http_loop_backend_epoll = 2

  (** Enumerator (HTTP_LOOP_BACKEND_KQUEUE). *)
  let http_loop_backend_kqueue = 3

  (** Enumerator (HTTP_LOOP_BACKEND_IOCP). *)
  let http_loop_backend_iocp = 4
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
external sizeof_http_loop_hooks : unit -> int = "cdd_ocaml_sizeof_http_loop_hooks"

(** Queries host C `offsetof(struct HttpLoopHooks, external_context)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `external_context`. *)
external offsetof_http_loop_hooks_external_context : unit -> int = "cdd_ocaml_offsetof_http_loop_hooks_external_context"

(** Queries host C `offsetof(struct HttpLoopHooks, add_fd)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `add_fd`. *)
external offsetof_http_loop_hooks_add_fd : unit -> int = "cdd_ocaml_offsetof_http_loop_hooks_add_fd"

(** Queries host C `offsetof(struct HttpLoopHooks, mod_fd)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `mod_fd`. *)
external offsetof_http_loop_hooks_mod_fd : unit -> int = "cdd_ocaml_offsetof_http_loop_hooks_mod_fd"

(** Queries host C `offsetof(struct HttpLoopHooks, remove_fd)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `remove_fd`. *)
external offsetof_http_loop_hooks_remove_fd : unit -> int = "cdd_ocaml_offsetof_http_loop_hooks_remove_fd"

(** Queries host C `offsetof(struct HttpLoopHooks, add_timer)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `add_timer`. *)
external offsetof_http_loop_hooks_add_timer : unit -> int = "cdd_ocaml_offsetof_http_loop_hooks_add_timer"

(** Queries host C `offsetof(struct HttpLoopHooks, cancel_timer)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `cancel_timer`. *)
external offsetof_http_loop_hooks_cancel_timer : unit -> int = "cdd_ocaml_offsetof_http_loop_hooks_cancel_timer"

(** Queries host C `offsetof(struct HttpLoopHooks, wakeup)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `wakeup`. *)
external offsetof_http_loop_hooks_wakeup : unit -> int = "cdd_ocaml_offsetof_http_loop_hooks_wakeup"

(**  Initialize an event loop context using the platform's optimal backend.
    @param loop Input parameter.
    @return Operation result. *)
external http_loop_init : nativeint -> int = "cdd_ocaml_nat_http_loop_init"

(**  Initialize an event loop context with an explicit I/O backend.
    @param loop Input parameter.
    @param backend Input parameter.
    @return Operation result. *)
external http_loop_init_with_backend : nativeint -> int -> int = "cdd_ocaml_nat_http_loop_init_with_backend"

(**  Query the active I/O multiplexing backend of an event loop.
    @param loop Input parameter.
    @param out_backend Input parameter.
    @return Operation result. *)
external http_loop_get_backend : modality_event_loop -> nativeint -> int = "cdd_ocaml_nat_http_loop_get_backend"

(**  Initialize an event loop context that proxies to an external reactor.
    @param loop Input parameter.
    @param hooks Input parameter.
    @return Operation result. *)
external http_loop_init_external : nativeint -> nativeint -> int = "cdd_ocaml_nat_http_loop_init_external"

(**  Free an event loop context.
    @param loop Input parameter.
    @return Operation result. *)
external http_loop_free : modality_event_loop -> int = "cdd_ocaml_nat_http_loop_free"

(**  Run the event loop. Mimics Node's uv_run.   Blocks until no more active handles/timers exist or stop is called.
    @param loop Input parameter.
    @return Operation result. *)
external http_loop_run : modality_event_loop -> int = "cdd_ocaml_nat_http_loop_run"

(**  Run a single iteration of the event loop.   Non-blocking by default. Useful for hooking into a framework's idle phase   (e.g. cmp_run_loop).
    @param loop Input parameter.
    @return Operation result. *)
external http_loop_tick : modality_event_loop -> int = "cdd_ocaml_nat_http_loop_tick"

(**  Stop the event loop from running further.
    @param loop Input parameter.
    @return Operation result. *)
external http_loop_stop : modality_event_loop -> int = "cdd_ocaml_nat_http_loop_stop"

(**  Register a file descriptor/socket for polling.
    @param loop Input parameter.
    @param fd Input parameter.
    @param events Input parameter.
    @param cb Input parameter.
    @param user_data Input parameter.
    @return Operation result. *)
external http_loop_add_fd : modality_event_loop -> int32 -> int32 -> nativeint -> nativeint -> int = "cdd_ocaml_nat_http_loop_add_fd"

(**  Modify the polled events for a file descriptor.
    @param loop Input parameter.
    @param fd Input parameter.
    @param events Input parameter.
    @return Operation result. *)
external http_loop_mod_fd : modality_event_loop -> int32 -> int32 -> int = "cdd_ocaml_nat_http_loop_mod_fd"

(**  Remove a file descriptor from polling.
    @param loop Input parameter.
    @param fd Input parameter.
    @return Operation result. *)
external http_loop_remove_fd : modality_event_loop -> int32 -> int = "cdd_ocaml_nat_http_loop_remove_fd"

(**  Register a timeout using the internal min-heap.
    @param loop Input parameter.
    @param timeout_ms Input parameter.
    @param cb Input parameter.
    @param user_data Input parameter.
    @param out_timer_id Input parameter.
    @return Operation result. *)
external http_loop_add_timer : modality_event_loop -> int -> nativeint -> nativeint -> nativeint -> int = "cdd_ocaml_nat_http_loop_add_timer"

(**  Cancel a timer.
    @param loop Input parameter.
    @param timer_id Input parameter.
    @return Operation result. *)
external http_loop_cancel_timer : modality_event_loop -> int32 -> int = "cdd_ocaml_nat_http_loop_cancel_timer"

(**  Signal the event loop to wake up from an external thread.   Used for connecting WinHTTP's asynchronous callbacks.
    @param loop Input parameter.
    @return Operation result. *)
external http_loop_wakeup : modality_event_loop -> int = "cdd_ocaml_nat_http_loop_wakeup"

(**  Retrieve the current monotonic/wall clock timestamp in milliseconds.
    @param out_ms Input parameter.
    @return Operation result. *)
external c_abstract_http_get_time_ms : nativeint -> int = "cdd_ocaml_nat_c_abstract_http_get_time_ms"

(**  Unmocked implementation of `c_abstract_http_get_time_ms`.
    @param out_ms Input parameter.
    @return Operation result. *)
external real_c_abstract_http_get_time_ms : nativeint -> int = "cdd_ocaml_nat_real_c_abstract_http_get_time_ms"

(**  Clear the stop_requested flag on an event loop for test reuse.
    @param loop Input parameter.
    @return Operation result. *)
external abstract_http_event_loop_test_unstop : modality_event_loop -> int = "cdd_ocaml_nat_abstract_http_event_loop_test_unstop"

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
external sizeof_abstract_http_thread_pool_hooks : unit -> int = "cdd_ocaml_sizeof_abstract_http_thread_pool_hooks"

(** Queries host C `offsetof(struct AbstractHttpThreadPoolHooks, external_context)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `external_context`. *)
external offsetof_abstract_http_thread_pool_hooks_external_context : unit -> int = "cdd_ocaml_offsetof_abstract_http_thread_pool_hooks_external_context"

(** Queries host C `offsetof(struct AbstractHttpThreadPoolHooks, push)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `push`. *)
external offsetof_abstract_http_thread_pool_hooks_push : unit -> int = "cdd_ocaml_offsetof_abstract_http_thread_pool_hooks_push"

(**  Opaque mutex type. *)
type abstract_http_mutex = external "cdd_ocaml_abstract_http_mutex"

(** Wraps a raw C pointer address into opaque handle (abstract_http_mutex).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external abstract_http_mutex_of_ptr : nativeint -> abstract_http_mutex = "cdd_ocaml_abstract_http_mutex_of_ptr"

(** Extracts the raw C pointer address from opaque handle (abstract_http_mutex).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external abstract_http_mutex_to_ptr : abstract_http_mutex -> nativeint = "cdd_ocaml_abstract_http_mutex_to_ptr"

(** Checks whether opaque handle (abstract_http_mutex) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external abstract_http_mutex_is_valid : abstract_http_mutex -> bool = "cdd_ocaml_abstract_http_mutex_is_valid"

(**  Opaque condition variable type. *)
type abstract_http_cond = external "cdd_ocaml_abstract_http_cond"

(** Wraps a raw C pointer address into opaque handle (abstract_http_cond).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external abstract_http_cond_of_ptr : nativeint -> abstract_http_cond = "cdd_ocaml_abstract_http_cond_of_ptr"

(** Extracts the raw C pointer address from opaque handle (abstract_http_cond).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external abstract_http_cond_to_ptr : abstract_http_cond -> nativeint = "cdd_ocaml_abstract_http_cond_to_ptr"

(** Checks whether opaque handle (abstract_http_cond) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external abstract_http_cond_is_valid : abstract_http_cond -> bool = "cdd_ocaml_abstract_http_cond_is_valid"

(**  Initialize a mutex.
    @param mutex Input parameter.
    @return Operation result. *)
external abstract_http_mutex_init : nativeint -> int = "cdd_ocaml_nat_abstract_http_mutex_init"

(**  Lock a mutex.
    @param mutex Input parameter.
    @return Operation result. *)
external abstract_http_mutex_lock : abstract_http_mutex -> int = "cdd_ocaml_nat_abstract_http_mutex_lock"

(**  Unlock a mutex.
    @param mutex Input parameter.
    @return Operation result. *)
external abstract_http_mutex_unlock : abstract_http_mutex -> int = "cdd_ocaml_nat_abstract_http_mutex_unlock"

(**  Free a mutex wrapper.
    @param mutex Input parameter.
    @return Operation result. *)
external abstract_http_mutex_free : abstract_http_mutex -> int = "cdd_ocaml_nat_abstract_http_mutex_free"

(**  Initialize a condition variable.
    @param cond Input parameter.
    @return Operation result. *)
external abstract_http_cond_init : nativeint -> int = "cdd_ocaml_nat_abstract_http_cond_init"

(**  Wait on a condition variable.
    @param cond Input parameter.
    @param mutex Input parameter.
    @return Operation result. *)
external abstract_http_cond_wait : abstract_http_cond -> abstract_http_mutex -> int = "cdd_ocaml_nat_abstract_http_cond_wait"

(**  Signal a condition variable (wake one).
    @param cond Input parameter.
    @return Operation result. *)
external abstract_http_cond_signal : abstract_http_cond -> int = "cdd_ocaml_nat_abstract_http_cond_signal"

(**  Broadcast a condition variable (wake all).
    @param cond Input parameter.
    @return Operation result. *)
external abstract_http_cond_broadcast : abstract_http_cond -> int = "cdd_ocaml_nat_abstract_http_cond_broadcast"

(**  Free a condition variable.
    @param cond Input parameter.
    @return Operation result. *)
external abstract_http_cond_free : abstract_http_cond -> int = "cdd_ocaml_nat_abstract_http_cond_free"

(**  Initialize a thread pool.
    @param pool Input parameter.
    @param num_threads Input parameter.
    @return Operation result. *)
external abstract_http_thread_pool_init : nativeint -> int -> int = "cdd_ocaml_nat_abstract_http_thread_pool_init"

(**  Initialize a thread pool that delegates tasks to an external worker   pool.
    @param pool Input parameter.
    @param hooks Input parameter.
    @return Operation result. *)
external abstract_http_thread_pool_init_external : nativeint -> nativeint -> int = "cdd_ocaml_nat_abstract_http_thread_pool_init_external"

(**  Push a task to the thread pool queue.
    @param pool Input parameter.
    @param cb Input parameter.
    @param arg Input parameter.
    @return Operation result. *)
external abstract_http_thread_pool_push : abstract_http_thread_pool -> nativeint -> nativeint -> int = "cdd_ocaml_nat_abstract_http_thread_pool_push"

(**  Destroy the thread pool, waiting for tasks to complete.
    @param pool Input parameter.
    @return Operation result. *)
external abstract_http_thread_pool_free : abstract_http_thread_pool -> int = "cdd_ocaml_nat_abstract_http_thread_pool_free"

(**  Opaque structure representing a Thread Local Storage key. *)
type abstract_http_tls_key = external "cdd_ocaml_abstract_http_tls_key"

(** Wraps a raw C pointer address into opaque handle (abstract_http_tls_key).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external abstract_http_tls_key_of_ptr : nativeint -> abstract_http_tls_key = "cdd_ocaml_abstract_http_tls_key_of_ptr"

(** Extracts the raw C pointer address from opaque handle (abstract_http_tls_key).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external abstract_http_tls_key_to_ptr : abstract_http_tls_key -> nativeint = "cdd_ocaml_abstract_http_tls_key_to_ptr"

(** Checks whether opaque handle (abstract_http_tls_key) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external abstract_http_tls_key_is_valid : abstract_http_tls_key -> bool = "cdd_ocaml_abstract_http_tls_key_is_valid"

(**  Sets a thread-local value for the given key.
    @param key Input parameter.
    @param value Input parameter.
    @return Operation result. *)
external abstract_http_tls_set : abstract_http_tls_key -> nativeint -> int = "cdd_ocaml_nat_abstract_http_tls_set"

(**  Gets the thread-local value for the given key.
    @param key Input parameter.
    @param out_value Input parameter.
    @return Operation result. *)
external abstract_http_tls_get : abstract_http_tls_key -> nativeint -> int = "cdd_ocaml_nat_abstract_http_tls_get"

(**  Deletes a TLS key.
    @param key Input parameter.
    @return Operation result. *)
external abstract_http_tls_key_delete : abstract_http_tls_key -> int = "cdd_ocaml_nat_abstract_http_tls_key_delete"

(**  Opaque Coroutine state. *)
type abstract_http_coroutine = external "cdd_ocaml_abstract_http_coroutine"

(** Wraps a raw C pointer address into opaque handle (abstract_http_coroutine).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external abstract_http_coroutine_of_ptr : nativeint -> abstract_http_coroutine = "cdd_ocaml_abstract_http_coroutine_of_ptr"

(** Extracts the raw C pointer address from opaque handle (abstract_http_coroutine).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external abstract_http_coroutine_to_ptr : abstract_http_coroutine -> nativeint = "cdd_ocaml_abstract_http_coroutine_to_ptr"

(** Checks whether opaque handle (abstract_http_coroutine) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external abstract_http_coroutine_is_valid : abstract_http_coroutine -> bool = "cdd_ocaml_abstract_http_coroutine_is_valid"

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
external sizeof_abstract_http_coroutine_hooks : unit -> int = "cdd_ocaml_sizeof_abstract_http_coroutine_hooks"

(** Queries host C `offsetof(struct AbstractHttpCoroutineHooks, init)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `init`. *)
external offsetof_abstract_http_coroutine_hooks_init : unit -> int = "cdd_ocaml_offsetof_abstract_http_coroutine_hooks_init"

(** Queries host C `offsetof(struct AbstractHttpCoroutineHooks, free)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `free`. *)
external offsetof_abstract_http_coroutine_hooks_free : unit -> int = "cdd_ocaml_offsetof_abstract_http_coroutine_hooks_free"

(** Queries host C `offsetof(struct AbstractHttpCoroutineHooks, resume)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `resume`. *)
external offsetof_abstract_http_coroutine_hooks_resume : unit -> int = "cdd_ocaml_offsetof_abstract_http_coroutine_hooks_resume"

(** Queries host C `offsetof(struct AbstractHttpCoroutineHooks, yield)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `yield`. *)
external offsetof_abstract_http_coroutine_hooks_yield : unit -> int = "cdd_ocaml_offsetof_abstract_http_coroutine_hooks_yield"

(** Queries host C `offsetof(struct AbstractHttpCoroutineHooks, is_done)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `is_done`. *)
external offsetof_abstract_http_coroutine_hooks_is_done : unit -> int = "cdd_ocaml_offsetof_abstract_http_coroutine_hooks_is_done"

(**  Register external coroutine hooks.
    @param hooks Input parameter.
    @return Operation result. *)
external abstract_http_coroutine_set_hooks : nativeint -> int = "cdd_ocaml_nat_abstract_http_coroutine_set_hooks"

(**  Initialize a new coroutine.
    @param co Input parameter.
    @param stack_size Input parameter.
    @param cb Input parameter.
    @param arg Input parameter.
    @return Operation result. *)
external abstract_http_coroutine_init : nativeint -> int -> nativeint -> nativeint -> int = "cdd_ocaml_nat_abstract_http_coroutine_init"

(**  Free resources associated with a coroutine.   Must be called after the coroutine finishes.
    @param co Input parameter.
    @return Operation result. *)
external abstract_http_coroutine_free : abstract_http_coroutine -> int = "cdd_ocaml_nat_abstract_http_coroutine_free"

(**  Transfer execution to the coroutine.   The caller will block until the coroutine calls   `abstract_http_coroutine_yield` or finishes.
    @param co Input parameter.
    @return Operation result. *)
external abstract_http_coroutine_resume : abstract_http_coroutine -> int = "cdd_ocaml_nat_abstract_http_coroutine_resume"

(**  Yield execution back to the resumer.   MUST be called from within the currently active coroutine.
    @param () Unit argument.
    @return Operation result. *)
external abstract_http_coroutine_yield : unit -> int = "cdd_ocaml_nat_abstract_http_coroutine_yield"

(**  Check if the coroutine has finished executing.
    @param co Input parameter.
    @param out_is_done Input parameter.
    @return Operation result. *)
external abstract_http_coroutine_is_done : abstract_http_coroutine -> nativeint -> int = "cdd_ocaml_nat_abstract_http_coroutine_is_done"

(** C enumeration constants. *)
module AbstractHttpMessageType = struct
  (** Enumerator (ABSTRACT_HTTP_MSG_HTTP_SEND). *)
  let abstract_http_msg_http_send = 1

  (** Enumerator (ABSTRACT_HTTP_MSG_HTTP_RESPONSE). *)
  let abstract_http_msg_http_response = 2

  (** Enumerator (ABSTRACT_HTTP_MSG_SHUTDOWN). *)
  let abstract_http_msg_shutdown = 3

  (** Enumerator (ABSTRACT_HTTP_MSG_CUSTOM). *)
  let abstract_http_msg_custom = 1000
end

(** Integer representation of (AbstractHttpMessageType). *)
type abstract_http_message_type = int

(**  Opaque Actor type. *)
type abstract_http_actor = external "cdd_ocaml_abstract_http_actor"

(** Wraps a raw C pointer address into opaque handle (abstract_http_actor).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external abstract_http_actor_of_ptr : nativeint -> abstract_http_actor = "cdd_ocaml_abstract_http_actor_of_ptr"

(** Extracts the raw C pointer address from opaque handle (abstract_http_actor).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external abstract_http_actor_to_ptr : abstract_http_actor -> nativeint = "cdd_ocaml_abstract_http_actor_to_ptr"

(** Checks whether opaque handle (abstract_http_actor) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external abstract_http_actor_is_valid : abstract_http_actor -> bool = "cdd_ocaml_abstract_http_actor_is_valid"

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
external sizeof_abstract_http_message : unit -> int = "cdd_ocaml_sizeof_abstract_http_message"

(** Queries host C `offsetof(struct AbstractHttpMessage, type)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `type`. *)
external offsetof_abstract_http_message_type_ : unit -> int = "cdd_ocaml_offsetof_abstract_http_message_type_"

(** Queries host C `offsetof(struct AbstractHttpMessage, payload)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `payload`. *)
external offsetof_abstract_http_message_payload : unit -> int = "cdd_ocaml_offsetof_abstract_http_message_payload"

(** Queries host C `offsetof(struct AbstractHttpMessage, sender)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `sender`. *)
external offsetof_abstract_http_message_sender : unit -> int = "cdd_ocaml_offsetof_abstract_http_message_sender"

(** Queries host C `offsetof(struct AbstractHttpMessage, receiver)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `receiver`. *)
external offsetof_abstract_http_message_receiver : unit -> int = "cdd_ocaml_offsetof_abstract_http_message_receiver"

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
external sizeof_abstract_http_actor_hooks : unit -> int = "cdd_ocaml_sizeof_abstract_http_actor_hooks"

(** Queries host C `offsetof(struct AbstractHttpActorHooks, bus_init)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `bus_init`. *)
external offsetof_abstract_http_actor_hooks_bus_init : unit -> int = "cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_init"

(** Queries host C `offsetof(struct AbstractHttpActorHooks, bus_free)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `bus_free`. *)
external offsetof_abstract_http_actor_hooks_bus_free : unit -> int = "cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_free"

(** Queries host C `offsetof(struct AbstractHttpActorHooks, bus_process)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `bus_process`. *)
external offsetof_abstract_http_actor_hooks_bus_process : unit -> int = "cdd_ocaml_offsetof_abstract_http_actor_hooks_bus_process"

(** Queries host C `offsetof(struct AbstractHttpActorHooks, actor_spawn)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `actor_spawn`. *)
external offsetof_abstract_http_actor_hooks_actor_spawn : unit -> int = "cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_spawn"

(** Queries host C `offsetof(struct AbstractHttpActorHooks, actor_send)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `actor_send`. *)
external offsetof_abstract_http_actor_hooks_actor_send : unit -> int = "cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_send"

(** Queries host C `offsetof(struct AbstractHttpActorHooks, actor_get_state)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `actor_get_state`. *)
external offsetof_abstract_http_actor_hooks_actor_get_state : unit -> int = "cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_get_state"

(** Queries host C `offsetof(struct AbstractHttpActorHooks, actor_get_name)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `actor_get_name`. *)
external offsetof_abstract_http_actor_hooks_actor_get_name : unit -> int = "cdd_ocaml_offsetof_abstract_http_actor_hooks_actor_get_name"

(**  Register external actor hooks.
    @param hooks Input parameter.
    @return Operation result. *)
external abstract_http_actor_set_hooks : nativeint -> int = "cdd_ocaml_nat_abstract_http_actor_set_hooks"

(**  Initialize a new global message bus.
    @param bus Input parameter.
    @return Operation result. *)
external abstract_http_message_bus_init : nativeint -> int = "cdd_ocaml_nat_abstract_http_message_bus_init"

(**  Free a message bus.
    @param bus Input parameter.
    @return Operation result. *)
external abstract_http_message_bus_free : abstract_http_message_bus -> int = "cdd_ocaml_nat_abstract_http_message_bus_free"

(**  Process all pending messages in the bus queue (run the event loop).   Non-blocking if the queue is empty unless blocked explicitly by the   implementation.
    @param bus Input parameter.
    @param out_processed Input parameter.
    @return Operation result. *)
external abstract_http_message_bus_process : abstract_http_message_bus -> nativeint -> int = "cdd_ocaml_nat_abstract_http_message_bus_process"

(**  Spawn a new Actor and register it to the bus.
    @param bus Input parameter.
    @param name Input parameter.
    @param handler Input parameter.
    @param state Input parameter.
    @param actor Input parameter.
    @return Operation result. *)
external abstract_http_actor_spawn : abstract_http_message_bus -> string -> nativeint -> nativeint -> nativeint -> int = "cdd_ocaml_nat_abstract_http_actor_spawn"

(**  Send a message directly to a target Actor asynchronously.
    @param bus Input parameter.
    @param msg Input parameter.
    @return Operation result. *)
external abstract_http_actor_send : abstract_http_message_bus -> nativeint -> int = "cdd_ocaml_nat_abstract_http_actor_send"

(**  Retrieve the state of an actor.
    @param actor Input parameter.
    @param state Input parameter.
    @return Operation result. *)
external abstract_http_actor_get_state : abstract_http_actor -> nativeint -> int = "cdd_ocaml_nat_abstract_http_actor_get_state"

(**  Retrieve the name of an actor.
    @param actor Input parameter.
    @param name Input parameter.
    @return Operation result. *)
external abstract_http_actor_get_name : abstract_http_actor -> nativeint -> int = "cdd_ocaml_nat_abstract_http_actor_get_name"

(** Foreign C struct binding. *)
type abstract_http_ipc_pipe = {
  read_handle : nativeint;  (** Struct member field. *)
  write_handle : nativeint;  (** < Platform-specific read handle (e.g. fd or HANDLE) *)
}

(** Queries host C `sizeof(struct AbstractHttpIpcPipe)` in bytes.
    @param () Unit argument.
    @return Size of `struct AbstractHttpIpcPipe` in bytes. *)
external sizeof_abstract_http_ipc_pipe : unit -> int = "cdd_ocaml_sizeof_abstract_http_ipc_pipe"

(** Queries host C `offsetof(struct AbstractHttpIpcPipe, read_handle)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `read_handle`. *)
external offsetof_abstract_http_ipc_pipe_read_handle : unit -> int = "cdd_ocaml_offsetof_abstract_http_ipc_pipe_read_handle"

(** Queries host C `offsetof(struct AbstractHttpIpcPipe, write_handle)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `write_handle`. *)
external offsetof_abstract_http_ipc_pipe_write_handle : unit -> int = "cdd_ocaml_offsetof_abstract_http_ipc_pipe_write_handle"

(**  Opaque process handle. *)
type abstract_http_process = external "cdd_ocaml_abstract_http_process"

(** Wraps a raw C pointer address into opaque handle (abstract_http_process).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external abstract_http_process_of_ptr : nativeint -> abstract_http_process = "cdd_ocaml_abstract_http_process_of_ptr"

(** Extracts the raw C pointer address from opaque handle (abstract_http_process).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external abstract_http_process_to_ptr : abstract_http_process -> nativeint = "cdd_ocaml_abstract_http_process_to_ptr"

(** Checks whether opaque handle (abstract_http_process) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external abstract_http_process_is_valid : abstract_http_process -> bool = "cdd_ocaml_abstract_http_process_is_valid"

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
external sizeof_abstract_http_process_hooks : unit -> int = "cdd_ocaml_sizeof_abstract_http_process_hooks"

(** Queries host C `offsetof(struct AbstractHttpProcessHooks, spawn)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `spawn`. *)
external offsetof_abstract_http_process_hooks_spawn : unit -> int = "cdd_ocaml_offsetof_abstract_http_process_hooks_spawn"

(** Queries host C `offsetof(struct AbstractHttpProcessHooks, wait_and_free)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `wait_and_free`. *)
external offsetof_abstract_http_process_hooks_wait_and_free : unit -> int = "cdd_ocaml_offsetof_abstract_http_process_hooks_wait_and_free"

(** Queries host C `offsetof(struct AbstractHttpProcessHooks, ipc_write)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `ipc_write`. *)
external offsetof_abstract_http_process_hooks_ipc_write : unit -> int = "cdd_ocaml_offsetof_abstract_http_process_hooks_ipc_write"

(** Queries host C `offsetof(struct AbstractHttpProcessHooks, ipc_read)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `ipc_read`. *)
external offsetof_abstract_http_process_hooks_ipc_read : unit -> int = "cdd_ocaml_offsetof_abstract_http_process_hooks_ipc_read"

(**  Register external process hooks.
    @param hooks Input parameter.
    @return Operation result. *)
external abstract_http_process_set_hooks : nativeint -> int = "cdd_ocaml_nat_abstract_http_process_set_hooks"

(**  Initialize an IPC pipe pair.
    @param ipc_pipe Input parameter.
    @return Operation result. *)
external abstract_http_ipc_pipe_init : nativeint -> int = "cdd_ocaml_nat_abstract_http_ipc_pipe_init"

(**  Close an IPC pipe.
    @param ipc_pipe Input parameter.
    @return Operation result. *)
external abstract_http_ipc_pipe_free : nativeint -> int = "cdd_ocaml_nat_abstract_http_ipc_pipe_free"

(**  Spawn a child process.   The child process will execute the current executable but with a specific   internal argument flag that routes it to the worker main.
    @param proc Input parameter.
    @param parent_to_child Input parameter.
    @param child_to_parent Input parameter.
    @return Operation result. *)
external abstract_http_process_spawn : nativeint -> nativeint -> nativeint -> int = "cdd_ocaml_nat_abstract_http_process_spawn"

(**  Wait for a process to exit and free its handle.
    @param proc Input parameter.
    @param exit_code Input parameter.
    @return Operation result. *)
external abstract_http_process_wait_and_free : abstract_http_process -> nativeint -> int = "cdd_ocaml_nat_abstract_http_process_wait_and_free"

(**  Serialize an HttpRequest into a buffer.
    @param req Input parameter.
    @param out_buf Input parameter.
    @param out_len Input parameter.
    @return Operation result. *)
external abstract_http_ipc_serialize_request : nativeint -> nativeint -> nativeint -> int = "cdd_ocaml_nat_abstract_http_ipc_serialize_request"

(**  Deserialize a buffer into an HttpRequest.
    @param buf Input parameter.
    @param len Input parameter.
    @param req Input parameter.
    @return Operation result. *)
external abstract_http_ipc_deserialize_request : string -> int -> nativeint -> int = "cdd_ocaml_nat_abstract_http_ipc_deserialize_request"

(**  Serialize an HttpResponse into a buffer.
    @param res Input parameter.
    @param out_buf Input parameter.
    @param out_len Input parameter.
    @return Operation result. *)
external abstract_http_ipc_serialize_response : nativeint -> nativeint -> nativeint -> int = "cdd_ocaml_nat_abstract_http_ipc_serialize_response"

(**  Deserialize a buffer into an HttpResponse.
    @param buf Input parameter.
    @param len Input parameter.
    @param res Input parameter.
    @return Operation result. *)
external abstract_http_ipc_deserialize_response : string -> int -> nativeint -> int = "cdd_ocaml_nat_abstract_http_ipc_deserialize_response"

(**  Write data to an IPC pipe endpoint securely.
    @param handle Input parameter.
    @param data Input parameter.
    @param len Input parameter.
    @return Operation result. *)
external abstract_http_ipc_write : nativeint -> nativeint -> int -> int = "cdd_ocaml_nat_abstract_http_ipc_write"

(**  Read data from an IPC pipe endpoint securely.
    @param handle Input parameter.
    @param data Input parameter.
    @param len Input parameter.
    @return Operation result. *)
external abstract_http_ipc_read : nativeint -> nativeint -> int -> int = "cdd_ocaml_nat_abstract_http_ipc_read"

(**  Initialize the global transport layer.
    @param () Unit argument.
    @return Operation result. *)
external transport_global_init : unit -> int = "cdd_ocaml_nat_transport_global_init"

(**  Clean up the global transport layer.
    @param () Unit argument.
    @return Operation result. *)
external transport_global_cleanup : unit -> int = "cdd_ocaml_nat_transport_global_cleanup"

(**  Initialize a new HTTP client transport.
    @param client Input parameter.
    @return Operation result. *)
external transport_factory_init_client : nativeint -> int = "cdd_ocaml_nat_transport_factory_init_client"

(**  Clean up an HTTP client transport.
    @param client Input parameter.
    @return Operation result. *)
external transport_factory_cleanup_client : nativeint -> int = "cdd_ocaml_nat_transport_factory_cleanup_client"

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
external sizeof_http_raw_tls_hooks : unit -> int = "cdd_ocaml_sizeof_http_raw_tls_hooks"

(** Queries host C `offsetof(struct HttpRawTlsHooks, provider_data)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `provider_data`. *)
external offsetof_http_raw_tls_hooks_provider_data : unit -> int = "cdd_ocaml_offsetof_http_raw_tls_hooks_provider_data"

(** Queries host C `offsetof(struct HttpRawTlsHooks, open)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `open`. *)
external offsetof_http_raw_tls_hooks_open_ : unit -> int = "cdd_ocaml_offsetof_http_raw_tls_hooks_open_"

(** Queries host C `offsetof(struct HttpRawTlsHooks, handshake)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `handshake`. *)
external offsetof_http_raw_tls_hooks_handshake : unit -> int = "cdd_ocaml_offsetof_http_raw_tls_hooks_handshake"

(** Queries host C `offsetof(struct HttpRawTlsHooks, read)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `read`. *)
external offsetof_http_raw_tls_hooks_read : unit -> int = "cdd_ocaml_offsetof_http_raw_tls_hooks_read"

(** Queries host C `offsetof(struct HttpRawTlsHooks, write)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `write`. *)
external offsetof_http_raw_tls_hooks_write : unit -> int = "cdd_ocaml_offsetof_http_raw_tls_hooks_write"

(** Queries host C `offsetof(struct HttpRawTlsHooks, close)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `close`. *)
external offsetof_http_raw_tls_hooks_close : unit -> int = "cdd_ocaml_offsetof_http_raw_tls_hooks_close"

(**  Initialize the global raw socket environment.
    @param () Unit argument.
    @return Operation result. *)
external http_raw_global_init : unit -> int = "cdd_ocaml_nat_http_raw_global_init"

(**  Cleanup the global raw socket environment.
    @param () Unit argument.
    @return Operation result. *)
external http_raw_global_cleanup : unit -> int = "cdd_ocaml_nat_http_raw_global_cleanup"

(**  Initialize a new raw socket transport context.
    @param ctx Input parameter.
    @return Operation result. *)
external http_raw_context_init : nativeint -> int = "cdd_ocaml_nat_http_raw_context_init"

(**  Free a raw socket transport context.
    @param ctx Input parameter.
    @return Operation result. *)
external http_raw_context_free : http_transport_context -> int = "cdd_ocaml_nat_http_raw_context_free"

(**  Apply configuration to a raw socket transport context.
    @param ctx Input parameter.
    @param config Input parameter.
    @return Operation result. *)
external http_raw_config_apply : http_transport_context -> nativeint -> int = "cdd_ocaml_nat_http_raw_config_apply"

(**  Register or clear custom TLS hooks on a raw socket transport context.
    @param ctx Input parameter.
    @param hooks Input parameter.
    @return Operation result. *)
external http_raw_set_tls_hooks : http_transport_context -> nativeint -> int = "cdd_ocaml_nat_http_raw_set_tls_hooks"

(**  Send an HTTP request synchronously using raw sockets.
    @param ctx Input parameter.
    @param req Input parameter.
    @param res Input parameter.
    @return Operation result. *)
external http_raw_send : http_transport_context -> nativeint -> nativeint -> int = "cdd_ocaml_nat_http_raw_send"

(**  Send multiple HTTP requests asynchronously using raw sockets.
    @param ctx Input parameter.
    @param loop Input parameter.
    @param reqs Input parameter.
    @param future Input parameter.
    @return Operation result. *)
external http_raw_send_multi : http_transport_context -> modality_event_loop -> nativeint -> nativeint -> int = "cdd_ocaml_nat_http_raw_send_multi"

(** C enumeration constants. *)
module C_abstract_http_ws_opcode = struct
  (** Enumerator (C_ABSTRACT_HTTP_WS_OPCODE_CONTINUATION). *)
  let c_abstract_http_ws_opcode_continuation = 0

  (** Enumerator (C_ABSTRACT_HTTP_WS_OPCODE_TEXT). *)
  let c_abstract_http_ws_opcode_text = 1

  (** Enumerator (C_ABSTRACT_HTTP_WS_OPCODE_BINARY). *)
  let c_abstract_http_ws_opcode_binary = 2

  (** Enumerator (C_ABSTRACT_HTTP_WS_OPCODE_CLOSE). *)
  let c_abstract_http_ws_opcode_close = 8

  (** Enumerator (C_ABSTRACT_HTTP_WS_OPCODE_PING). *)
  let c_abstract_http_ws_opcode_ping = 9

  (** Enumerator (C_ABSTRACT_HTTP_WS_OPCODE_PONG). *)
  let c_abstract_http_ws_opcode_pong = 10
end

(** Integer representation of (c_abstract_http_ws_opcode). *)
type c_abstract_http_ws_opcode = int

(** C enumeration constants. *)
module C_abstract_http_ws_state = struct
  (** Enumerator (C_ABSTRACT_HTTP_WS_STATE_CONNECTING). *)
  let c_abstract_http_ws_state_connecting = 0

  (** Enumerator (C_ABSTRACT_HTTP_WS_STATE_OPEN). *)
  let c_abstract_http_ws_state_open = 1

  (** Enumerator (C_ABSTRACT_HTTP_WS_STATE_CLOSING). *)
  let c_abstract_http_ws_state_closing = 2

  (** Enumerator (C_ABSTRACT_HTTP_WS_STATE_CLOSED). *)
  let c_abstract_http_ws_state_closed = 3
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
external sizeof_c_abstract_http_ws_event : unit -> int = "cdd_ocaml_sizeof_c_abstract_http_ws_event"

(** Queries host C `offsetof(struct c_abstract_http_ws_event, opcode)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `opcode`. *)
external offsetof_c_abstract_http_ws_event_opcode : unit -> int = "cdd_ocaml_offsetof_c_abstract_http_ws_event_opcode"

(** Queries host C `offsetof(struct c_abstract_http_ws_event, payload)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `payload`. *)
external offsetof_c_abstract_http_ws_event_payload : unit -> int = "cdd_ocaml_offsetof_c_abstract_http_ws_event_payload"

(** Queries host C `offsetof(struct c_abstract_http_ws_event, payload_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `payload_len`. *)
external offsetof_c_abstract_http_ws_event_payload_len : unit -> int = "cdd_ocaml_offsetof_c_abstract_http_ws_event_payload_len"

(** Queries host C `offsetof(struct c_abstract_http_ws_event, is_fin)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `is_fin`. *)
external offsetof_c_abstract_http_ws_event_is_fin : unit -> int = "cdd_ocaml_offsetof_c_abstract_http_ws_event_is_fin"

(** Foreign C struct binding. *)
type c_abstract_http_ws_config = {
  custom_headers : nativeint;  (** Struct member field. *)
  subprotocols : string;  (** < Null-terminated array of custom headers *)
  masking_preference : int32;  (** < Comma-separated list of subprotocols *)
}

(** Queries host C `sizeof(struct c_abstract_http_ws_config)` in bytes.
    @param () Unit argument.
    @return Size of `struct c_abstract_http_ws_config` in bytes. *)
external sizeof_c_abstract_http_ws_config : unit -> int = "cdd_ocaml_sizeof_c_abstract_http_ws_config"

(** Queries host C `offsetof(struct c_abstract_http_ws_config, custom_headers)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `custom_headers`. *)
external offsetof_c_abstract_http_ws_config_custom_headers : unit -> int = "cdd_ocaml_offsetof_c_abstract_http_ws_config_custom_headers"

(** Queries host C `offsetof(struct c_abstract_http_ws_config, subprotocols)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `subprotocols`. *)
external offsetof_c_abstract_http_ws_config_subprotocols : unit -> int = "cdd_ocaml_offsetof_c_abstract_http_ws_config_subprotocols"

(** Queries host C `offsetof(struct c_abstract_http_ws_config, masking_preference)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `masking_preference`. *)
external offsetof_c_abstract_http_ws_config_masking_preference : unit -> int = "cdd_ocaml_offsetof_c_abstract_http_ws_config_masking_preference"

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
external c_abstract_http_ws_init : nativeint -> nativeint -> int = "cdd_ocaml_nat_c_abstract_http_ws_init"

(**  Run a blocking loop to read WebSocket frames for the given connection.
    @param client Input parameter.
    @param req Input parameter.
    @param on_msg Input parameter.
    @param on_err Input parameter.
    @param on_close Input parameter.
    @param user_data Input parameter.
    @param exit_flag Input parameter.
    @return Operation result. *)
external c_abstract_http_ws_sync_read_loop : nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> int = "cdd_ocaml_nat_c_abstract_http_ws_sync_read_loop_byte" "cdd_ocaml_nat_c_abstract_http_ws_sync_read_loop"

(**  Perform an HTTP/1.1 `101 Switching Protocols` WebSocket handshake,   detach persistent ownership of the upgraded non-blocking socket, and   register full-duplex frame read/write handlers on `client->loop`.
    @param client Input parameter.
    @param req Input parameter.
    @param on_msg Input parameter.
    @param on_err Input parameter.
    @param on_close Input parameter.
    @param user_data Input parameter.
    @return Operation result. *)
external c_abstract_http_ws_async_connect : nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> int = "cdd_ocaml_nat_c_abstract_http_ws_async_connect_byte" "cdd_ocaml_nat_c_abstract_http_ws_async_connect"

(**  Register a WebSocket connection with the underlying transport's   asynchronous event loop (or thread pool fallback).
    @param client Input parameter.
    @param req Input parameter.
    @param on_msg Input parameter.
    @param on_err Input parameter.
    @param on_close Input parameter.
    @param user_data Input parameter.
    @return Operation result. *)
external c_abstract_http_ws_async_register : nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> int = "cdd_ocaml_nat_c_abstract_http_ws_async_register_byte" "cdd_ocaml_nat_c_abstract_http_ws_async_register"

(**  Queue a WebSocket frame to be sent asynchronously or from a thread   pool.
    @param req Input parameter.
    @param opcode Input parameter.
    @param payload Input parameter.
    @param len Input parameter.
    @return Operation result. *)
external c_abstract_http_ws_send_async : nativeint -> int -> bytes -> int -> int = "cdd_ocaml_nat_c_abstract_http_ws_send_async"

(**  Send a WebSocket frame.
    @param req Input parameter.
    @param opcode Input parameter.
    @param payload Input parameter.
    @param len Input parameter.
    @return Operation result. *)
external c_abstract_http_ws_send : nativeint -> int -> bytes -> int -> int = "cdd_ocaml_nat_c_abstract_http_ws_send"

(**  Close a WebSocket connection.
    @param req Input parameter.
    @param status_code Input parameter.
    @return Operation result. *)
external c_abstract_http_ws_close : nativeint -> int32 -> int = "cdd_ocaml_nat_c_abstract_http_ws_close"

(**  Register or clear custom TLS hooks on a WebSocket request for `wss://`   connections.    When (@)p hooks is NULL, `wss://` connections fall back to the library's   default TLS provider (`c_abstract_http_get_default_tls_hooks`).
    @param req Input parameter.
    @param hooks Input parameter.
    @return Operation result. *)
external c_abstract_http_ws_set_tls_hooks : nativeint -> nativeint -> int = "cdd_ocaml_nat_c_abstract_http_ws_set_tls_hooks"

(**  Free WebSocket stream resources attached to an HTTP request.
    @param req Input parameter.
    @return Operation result. *)
external c_abstract_http_ws_free : nativeint -> int = "cdd_ocaml_nat_c_abstract_http_ws_free"

(** C enumeration constants. *)
module C_abstract_http_sse_state = struct
  (** Enumerator (C_ABSTRACT_HTTP_SSE_STATE_CONNECTING). *)
  let c_abstract_http_sse_state_connecting = 0

  (** Enumerator (C_ABSTRACT_HTTP_SSE_STATE_CONNECTED). *)
  let c_abstract_http_sse_state_connected = 1

  (** Enumerator (C_ABSTRACT_HTTP_SSE_STATE_RECONNECTING). *)
  let c_abstract_http_sse_state_reconnecting = 2

  (** Enumerator (C_ABSTRACT_HTTP_SSE_STATE_CLOSED). *)
  let c_abstract_http_sse_state_closed = 3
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
external sizeof_c_abstract_http_sse_event : unit -> int = "cdd_ocaml_sizeof_c_abstract_http_sse_event"

(** Queries host C `offsetof(struct c_abstract_http_sse_event, id)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `id`. *)
external offsetof_c_abstract_http_sse_event_id : unit -> int = "cdd_ocaml_offsetof_c_abstract_http_sse_event_id"

(** Queries host C `offsetof(struct c_abstract_http_sse_event, event)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `event`. *)
external offsetof_c_abstract_http_sse_event_event : unit -> int = "cdd_ocaml_offsetof_c_abstract_http_sse_event_event"

(** Queries host C `offsetof(struct c_abstract_http_sse_event, data)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `data`. *)
external offsetof_c_abstract_http_sse_event_data : unit -> int = "cdd_ocaml_offsetof_c_abstract_http_sse_event_data"

(** Queries host C `offsetof(struct c_abstract_http_sse_event, data_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `data_len`. *)
external offsetof_c_abstract_http_sse_event_data_len : unit -> int = "cdd_ocaml_offsetof_c_abstract_http_sse_event_data_len"

(** Foreign C struct binding. *)
type c_abstract_http_sse_config = {
  last_event_id : string;  (** Struct member field. *)
  retry_timeout_ms : int32;  (** < Optional Last-Event-ID for resuming streams *)
}

(** Queries host C `sizeof(struct c_abstract_http_sse_config)` in bytes.
    @param () Unit argument.
    @return Size of `struct c_abstract_http_sse_config` in bytes. *)
external sizeof_c_abstract_http_sse_config : unit -> int = "cdd_ocaml_sizeof_c_abstract_http_sse_config"

(** Queries host C `offsetof(struct c_abstract_http_sse_config, last_event_id)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `last_event_id`. *)
external offsetof_c_abstract_http_sse_config_last_event_id : unit -> int = "cdd_ocaml_offsetof_c_abstract_http_sse_config_last_event_id"

(** Queries host C `offsetof(struct c_abstract_http_sse_config, retry_timeout_ms)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `retry_timeout_ms`. *)
external offsetof_c_abstract_http_sse_config_retry_timeout_ms : unit -> int = "cdd_ocaml_offsetof_c_abstract_http_sse_config_retry_timeout_ms"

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
external c_abstract_http_sse_init : nativeint -> nativeint -> int = "cdd_ocaml_nat_c_abstract_http_sse_init"

(**  Run a blocking loop to read SSE events for the given connection.
    @param client Input parameter.
    @param req Input parameter.
    @param on_evt Input parameter.
    @param on_err Input parameter.
    @param on_close Input parameter.
    @param user_data Input parameter.
    @param exit_flag Input parameter.
    @return Operation result. *)
external c_abstract_http_sse_sync_read_loop : nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> int = "cdd_ocaml_nat_c_abstract_http_sse_sync_read_loop_byte" "cdd_ocaml_nat_c_abstract_http_sse_sync_read_loop"

(**  Register an SSE connection with the underlying transport's   asynchronous event loop.
    @param client Input parameter.
    @param req Input parameter.
    @param on_evt Input parameter.
    @param on_err Input parameter.
    @param on_close Input parameter.
    @param user_data Input parameter.
    @return Operation result. *)
external c_abstract_http_sse_async_register : nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> nativeint -> int = "cdd_ocaml_nat_c_abstract_http_sse_async_register_byte" "cdd_ocaml_nat_c_abstract_http_sse_async_register"

(**  Clean up internal SSE resources attached to an HttpRequest.
    @param req Input parameter.
    @return Operation result. *)
external c_abstract_http_sse_free : nativeint -> int = "cdd_ocaml_nat_c_abstract_http_sse_free"

(**  Initialize global Apple networking environment.
    @param () Unit argument.
    @return Operation result. *)
external http_apple_global_init : unit -> int = "cdd_ocaml_nat_http_apple_global_init"

(**  Cleanup global Apple networking environment.
    @param () Unit argument.
    @return Operation result. *)
external http_apple_global_cleanup : unit -> int = "cdd_ocaml_nat_http_apple_global_cleanup"

(**  Create a new Apple-backed transport context.
    @param ctx Input parameter.
    @return Operation result. *)
external http_apple_context_init : nativeint -> int = "cdd_ocaml_nat_http_apple_context_init"

(**  Free the transport context.
    @param ctx Input parameter.
    @return Operation result. *)
external http_apple_context_free : http_transport_context -> int = "cdd_ocaml_nat_http_apple_context_free"

(**  Apply configuration settings to the Apple session.
    @param ctx Input parameter.
    @param config Input parameter.
    @return Operation result. *)
external http_apple_config_apply : http_transport_context -> nativeint -> int = "cdd_ocaml_nat_http_apple_config_apply"

(**  Select between the modern NSURLSession C-bridge and legacy CFStream.    When compiled with `MACOSX_DEPLOYMENT_TARGET >= 10.11`, deprecated   `CFReadStreamCreateForHTTPRequest` APIs are omitted at compile time and   attempting to disable `NSURLSession` returns `C_ABSTRACT_HTTP_ERR_NOTSUP`.
    @param ctx Input parameter.
    @param enabled Input parameter.
    @return Operation result. *)
external http_apple_set_use_nsurlsession : http_transport_context -> int32 -> int = "cdd_ocaml_nat_http_apple_set_use_nsurlsession"

(**  The send implementation for Apple.
    @param ctx Input parameter.
    @param req Input parameter.
    @param res Input parameter.
    @return Operation result. *)
external http_apple_send : http_transport_context -> nativeint -> nativeint -> int = "cdd_ocaml_nat_http_apple_send"

(**  The send_multi implementation for Apple.   Matches `http_send_multi_fn` signature.
    @param ctx Input parameter.
    @param loop Input parameter.
    @param multi Input parameter.
    @param futures Input parameter.
    @return Operation result. *)
external http_apple_send_multi : http_transport_context -> modality_event_loop -> nativeint -> nativeint -> int = "cdd_ocaml_nat_http_apple_send_multi"

