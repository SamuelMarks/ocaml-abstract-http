(** Auto-generated OCaml Ctypes bindings for c_abstract_http_bundle. *)

open Ctypes
open Foreign

(** Opens the shared foreign library handle.
    @param () Unit trigger.
    @return Loaded dynamic library handle. *)
let _open_lib () =
  let env_stem =
    match Sys.getenv_opt "C_ABSTRACT_HTTP_BUNDLE_LIB_PATH" with
    | Some p when String.length p > 0 -> [ p ]
    | _ -> []
  in
  let env_orm =
    match Sys.getenv_opt "OCAML_ORM_LIB_PATH" with
    | Some p when String.length p > 0 -> [ p ]
    | _ -> []
  in
  let candidates = env_stem @ env_orm @ [
    "libc_abstract_http_bundle.so";
    "libc_abstract_http_bundle.dylib";
    "c_abstract_http_bundle.dll";
    "libc_abstract_http_bundle.dll";
  ] in
  let rec try_load = function
    | [] -> Dl.dlopen ?filename:None ~flags:[Dl.RTLD_NOW; Dl.RTLD_GLOBAL]
    | filename :: rest ->
        (try Dl.dlopen ~filename ~flags:[Dl.RTLD_NOW]
         with Dl.DL_error _ -> try_load rest)
  in
  try_load candidates

(** Cached foreign library handle. *)
let _lib = _open_lib ()

(** Built-in FFI error struct tag. *)
type cdd_ffi_error_t

(** Ctypes descriptor for cdd_ffi_error_t. *)
let cdd_ffi_error_t : cdd_ffi_error_t structure typ = structure "cdd_ffi_error_t"

(** Error status code field. *)
let cdd_ffi_error_t_code = field cdd_ffi_error_t "code" int

(** Optional error message field. *)
let cdd_ffi_error_t_message = field cdd_ffi_error_t "message" string_opt

(** Seals the cdd_ffi_error_t struct layout. *)
let () = seal cdd_ffi_error_t

(** Foreign C declaration. *)
module C_abstract_http_error = struct
  (** Enumerator constant. *)
  let c_abstract_http_success = 0

  (** Enumerator constant. *)
  let c_abstract_http_err_inval = (-1)

  (** Enumerator constant. *)
  let c_abstract_http_err_nomem = (-2)

  (** Enumerator constant. *)
  let c_abstract_http_err_io = (-3)

  (** Enumerator constant. *)
  let c_abstract_http_err_notsup = (-4)

  (** Enumerator constant. *)
  let c_abstract_http_err_timeout = (-5)

  (** Enumerator constant. *)
  let c_abstract_http_err_syscall = (-6)

  (** Enumerator constant. *)
  let c_abstract_http_err_ws_framing = (-1001)

  (** Enumerator constant. *)
  let c_abstract_http_err_ws_handshake = (-1002)

  (** Enumerator constant. *)
  let c_abstract_http_err_sse_parse = (-1003)

  (** Enumerator constant. *)
  let c_abstract_http_err_sse_oom = (-1004)

  (** Enumerator constant. *)
  let c_abstract_http_err_ws_closed = (-1005)

  (** Host compile-time constant probe for c_abstract_http_err_acces.
      @param () Unit argument.
      @return Host C enumerator value. *)
  external c_abstract_http_err_acces_const : unit -> int = "cdd_ocaml_const_c_abstract_http_err_acces"

  (** Enumerator constant. *)
  let c_abstract_http_err_acces = c_abstract_http_err_acces_const ()

  (** Host compile-time constant probe for c_abstract_http_err_exist.
      @param () Unit argument.
      @return Host C enumerator value. *)
  external c_abstract_http_err_exist_const : unit -> int = "cdd_ocaml_const_c_abstract_http_err_exist"

  (** Enumerator constant. *)
  let c_abstract_http_err_exist = c_abstract_http_err_exist_const ()

  (** Host compile-time constant probe for c_abstract_http_err_loop.
      @param () Unit argument.
      @return Host C enumerator value. *)
  external c_abstract_http_err_loop_const : unit -> int = "cdd_ocaml_const_c_abstract_http_err_loop"

  (** Enumerator constant. *)
  let c_abstract_http_err_loop = c_abstract_http_err_loop_const ()

  (** Enumerator constant. *)
  let c_abstract_http_err_msgsize = 90

  (** Host compile-time constant probe for c_abstract_http_err_connrefused.
      @param () Unit argument.
      @return Host C enumerator value. *)
  external c_abstract_http_err_connrefused_const : unit -> int = "cdd_ocaml_const_c_abstract_http_err_connrefused"

  (** Enumerator constant. *)
  let c_abstract_http_err_connrefused = c_abstract_http_err_connrefused_const ()

  (** Host compile-time constant probe for c_abstract_http_err_hostunreach.
      @param () Unit argument.
      @return Host C enumerator value. *)
  external c_abstract_http_err_hostunreach_const : unit -> int = "cdd_ocaml_const_c_abstract_http_err_hostunreach"

  (** Enumerator constant. *)
  let c_abstract_http_err_hostunreach = c_abstract_http_err_hostunreach_const ()

  (** Host compile-time constant probe for c_abstract_http_err_canceled.
      @param () Unit argument.
      @return Host C enumerator value. *)
  external c_abstract_http_err_canceled_const : unit -> int = "cdd_ocaml_const_c_abstract_http_err_canceled"

  (** Enumerator constant. *)
  let c_abstract_http_err_canceled = c_abstract_http_err_canceled_const ()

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
  let of_int v =
    if v = c_abstract_http_success then `C_ABSTRACT_HTTP_SUCCESS
    else if v = c_abstract_http_err_inval then `C_ABSTRACT_HTTP_ERR_INVAL
    else if v = c_abstract_http_err_nomem then `C_ABSTRACT_HTTP_ERR_NOMEM
    else if v = c_abstract_http_err_io then `C_ABSTRACT_HTTP_ERR_IO
    else if v = c_abstract_http_err_notsup then `C_ABSTRACT_HTTP_ERR_NOTSUP
    else if v = c_abstract_http_err_timeout then `C_ABSTRACT_HTTP_ERR_TIMEOUT
    else if v = c_abstract_http_err_syscall then `C_ABSTRACT_HTTP_ERR_SYSCALL
    else if v = c_abstract_http_err_ws_framing then `C_ABSTRACT_HTTP_ERR_WS_FRAMING
    else if v = c_abstract_http_err_ws_handshake then `C_ABSTRACT_HTTP_ERR_WS_HANDSHAKE
    else if v = c_abstract_http_err_sse_parse then `C_ABSTRACT_HTTP_ERR_SSE_PARSE
    else if v = c_abstract_http_err_sse_oom then `C_ABSTRACT_HTTP_ERR_SSE_OOM
    else if v = c_abstract_http_err_ws_closed then `C_ABSTRACT_HTTP_ERR_WS_CLOSED
    else if v = c_abstract_http_err_acces then `C_ABSTRACT_HTTP_ERR_ACCES
    else if v = c_abstract_http_err_exist then `C_ABSTRACT_HTTP_ERR_EXIST
    else if v = c_abstract_http_err_loop then `C_ABSTRACT_HTTP_ERR_LOOP
    else if v = c_abstract_http_err_msgsize then `C_ABSTRACT_HTTP_ERR_MSGSIZE
    else if v = c_abstract_http_err_connrefused then `C_ABSTRACT_HTTP_ERR_CONNREFUSED
    else if v = c_abstract_http_err_hostunreach then `C_ABSTRACT_HTTP_ERR_HOSTUNREACH
    else if v = c_abstract_http_err_canceled then `C_ABSTRACT_HTTP_ERR_CANCELED
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `C_ABSTRACT_HTTP_SUCCESS -> c_abstract_http_success
    | `C_ABSTRACT_HTTP_ERR_INVAL -> c_abstract_http_err_inval
    | `C_ABSTRACT_HTTP_ERR_NOMEM -> c_abstract_http_err_nomem
    | `C_ABSTRACT_HTTP_ERR_IO -> c_abstract_http_err_io
    | `C_ABSTRACT_HTTP_ERR_NOTSUP -> c_abstract_http_err_notsup
    | `C_ABSTRACT_HTTP_ERR_TIMEOUT -> c_abstract_http_err_timeout
    | `C_ABSTRACT_HTTP_ERR_SYSCALL -> c_abstract_http_err_syscall
    | `C_ABSTRACT_HTTP_ERR_WS_FRAMING -> c_abstract_http_err_ws_framing
    | `C_ABSTRACT_HTTP_ERR_WS_HANDSHAKE -> c_abstract_http_err_ws_handshake
    | `C_ABSTRACT_HTTP_ERR_SSE_PARSE -> c_abstract_http_err_sse_parse
    | `C_ABSTRACT_HTTP_ERR_SSE_OOM -> c_abstract_http_err_sse_oom
    | `C_ABSTRACT_HTTP_ERR_WS_CLOSED -> c_abstract_http_err_ws_closed
    | `C_ABSTRACT_HTTP_ERR_ACCES -> c_abstract_http_err_acces
    | `C_ABSTRACT_HTTP_ERR_EXIST -> c_abstract_http_err_exist
    | `C_ABSTRACT_HTTP_ERR_LOOP -> c_abstract_http_err_loop
    | `C_ABSTRACT_HTTP_ERR_MSGSIZE -> c_abstract_http_err_msgsize
    | `C_ABSTRACT_HTTP_ERR_CONNREFUSED -> c_abstract_http_err_connrefused
    | `C_ABSTRACT_HTTP_ERR_HOSTUNREACH -> c_abstract_http_err_hostunreach
    | `C_ABSTRACT_HTTP_ERR_CANCELED -> c_abstract_http_err_canceled
    | `Unknown v -> v

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type c_abstract_http_error = C_abstract_http_error.t

(** Ctypes view for c_abstract_http_error. *)
let c_abstract_http_error : c_abstract_http_error typ = C_abstract_http_error.t_view

(** Foreign C declaration. *)
module HttpMethod = struct
  (** Enumerator constant. *)
  let http_get = 0

  (** Enumerator constant. *)
  let http_post = 1

  (** Enumerator constant. *)
  let http_put = 2

  (** Enumerator constant. *)
  let http_delete = 3

  (** Enumerator constant. *)
  let http_patch = 4

  (** Enumerator constant. *)
  let http_head = 5

  (** Enumerator constant. *)
  let http_options = 6

  (** Enumerator constant. *)
  let http_trace = 7

  (** Enumerator constant. *)
  let http_query = 8

  (** Enumerator constant. *)
  let http_connect = 9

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
  let of_int v =
    if v = http_get then `HTTP_GET
    else if v = http_post then `HTTP_POST
    else if v = http_put then `HTTP_PUT
    else if v = http_delete then `HTTP_DELETE
    else if v = http_patch then `HTTP_PATCH
    else if v = http_head then `HTTP_HEAD
    else if v = http_options then `HTTP_OPTIONS
    else if v = http_trace then `HTTP_TRACE
    else if v = http_query then `HTTP_QUERY
    else if v = http_connect then `HTTP_CONNECT
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `HTTP_GET -> http_get
    | `HTTP_POST -> http_post
    | `HTTP_PUT -> http_put
    | `HTTP_DELETE -> http_delete
    | `HTTP_PATCH -> http_patch
    | `HTTP_HEAD -> http_head
    | `HTTP_OPTIONS -> http_options
    | `HTTP_TRACE -> http_trace
    | `HTTP_QUERY -> http_query
    | `HTTP_CONNECT -> http_connect
    | `Unknown v -> v

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type http_method = HttpMethod.t

(** Ctypes view for http_method. *)
let http_method : http_method typ = HttpMethod.t_view

(** Foreign C declaration. *)
module HttpRetryPolicy = struct
  (** Enumerator constant. *)
  let http_retry_none = 0

  (** Enumerator constant. *)
  let http_retry_linear = 1

  (** Enumerator constant. *)
  let http_retry_exponential = 2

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
  let of_int v =
    if v = http_retry_none then `HTTP_RETRY_NONE
    else if v = http_retry_linear then `HTTP_RETRY_LINEAR
    else if v = http_retry_exponential then `HTTP_RETRY_EXPONENTIAL
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `HTTP_RETRY_NONE -> http_retry_none
    | `HTTP_RETRY_LINEAR -> http_retry_linear
    | `HTTP_RETRY_EXPONENTIAL -> http_retry_exponential
    | `Unknown v -> v

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type http_retry_policy = HttpRetryPolicy.t

(** Ctypes view for http_retry_policy. *)
let http_retry_policy : http_retry_policy typ = HttpRetryPolicy.t_view

(** Foreign C declaration. *)
type http_header

(** Ctypes structure descriptor for http_header. *)
let http_header : http_header structure typ = structure "HttpHeader"

(** Struct field descriptor. *)
let http_header_key = field http_header "key" (ptr char)

(** < Header name (allocated) *)
let http_header_value = field http_header "value" (ptr char)

(** Seals the http_header layout. *)
let () = seal http_header

(** Foreign C declaration. *)
type http_headers

(** Ctypes structure descriptor for http_headers. *)
let http_headers : http_headers structure typ = structure "HttpHeaders"

(** Struct field descriptor. *)
let http_headers_headers = field http_headers "headers" (ptr http_header)

(** < Dynamic array of headers *)
let http_headers_count = field http_headers "count" size_t

(** < Number of headers used *)
let http_headers_capacity = field http_headers "capacity" size_t

(** Seals the http_headers layout. *)
let () = seal http_headers

(** Foreign C declaration. *)
type http_part

(** Ctypes structure descriptor for http_part. *)
let http_part : http_part structure typ = structure "HttpPart"

(** Struct field descriptor. *)
let http_part_name = field http_part "name" (ptr char)

(** < Form field name *)
let http_part_filename = field http_part "filename" (ptr char)

(** < Filename (optional, implies file upload) *)
let http_part_content_type = field http_part "content_type" (ptr char)

(** < Content-Type of the part (e.g. "application/json"),                          optional *)
let http_part_headers = field http_part "headers" http_headers

(** < Optional per-part headers *)
let http_part_data = field http_part "data" (ptr void)

(** < Pointer to data buffer *)
let http_part_data_len = field http_part "data_len" size_t

(** Seals the http_part layout. *)
let () = seal http_part

(** Foreign C declaration. *)
type http_parts

(** Ctypes structure descriptor for http_parts. *)
let http_parts : http_parts structure typ = structure "HttpParts"

(** Struct field descriptor. *)
let http_parts_parts = field http_parts "parts" (ptr http_part)

(** < Dynamic array of parts *)
let http_parts_count = field http_parts "count" size_t

(** < Number of parts used *)
let http_parts_capacity = field http_parts "capacity" size_t

(** Seals the http_parts layout. *)
let () = seal http_parts

(** Foreign C declaration. *)
type http_on_chunk_fn = (unit ptr -> unit ptr -> Unsigned.size_t -> unit ptr)

(** Ctypes descriptor for http_on_chunk_fn. *)
let http_on_chunk_fn : http_on_chunk_fn typ = (Foreign.funptr ((ptr void) @-> (ptr void) @-> size_t @-> returning (ptr void)))

(** Foreign C declaration. *)
type c_abstract_http_error_t = c_abstract_http_error

(** Ctypes descriptor for c_abstract_http_error_t. *)
let c_abstract_http_error_t : c_abstract_http_error_t typ = c_abstract_http_error

(** Foreign C declaration. *)
type http_read_chunk_fn = (unit ptr -> unit ptr -> Unsigned.size_t -> Unsigned.size_t ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for http_read_chunk_fn. *)
let http_read_chunk_fn : http_read_chunk_fn typ = (Foreign.funptr ((ptr void) @-> (ptr void) @-> size_t @-> (ptr size_t) @-> returning c_abstract_http_error_t))

(** Foreign C declaration. *)
type http_on_progress_fn = (Unsigned.size_t -> Unsigned.size_t -> unit ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for http_on_progress_fn. *)
let http_on_progress_fn : http_on_progress_fn typ = (Foreign.funptr (size_t @-> size_t @-> (ptr void) @-> returning c_abstract_http_error_t))

(** Foreign C declaration. *)
type http_request

(** Ctypes structure descriptor for http_request. *)
let http_request : http_request structure typ = structure "HttpRequest"

(** Struct field descriptor. *)
let http_request_url = field http_request "url" (ptr char)

(** < Full destination URL *)
let http_request_method_ = field http_request "method" http_method

(** < HTTP Verb *)
let http_request_headers = field http_request "headers" http_headers

(** < Request headers *)
let http_request_body = field http_request "body" (ptr void)

(** < Raw body payload (mutually exclusive with parts generally,                  but flattened parts end up here) *)
let http_request_body_len = field http_request "body_len" size_t

(** < Length of raw body *)
let http_request_parts = field http_request "parts" http_parts

(** < Multipart segments (if any) *)
let http_request_on_chunk = field http_request "on_chunk" http_on_chunk_fn

(** < Optional callback for streaming response bodies *)
let http_request_on_chunk_user_data = field http_request "on_chunk_user_data" (ptr void)

(** < User data passed to the on_chunk callback *)
let http_request_read_chunk = field http_request "read_chunk" http_read_chunk_fn

(** < Optional callback for streaming request bodies *)
let http_request_read_chunk_user_data = field http_request "read_chunk_user_data" (ptr void)

(** < User data for the read_chunk callback *)
let http_request_expected_body_len = field http_request "expected_body_len" size_t

(** < Expected total upload size (set to 0 for                                  unknown/chunked) *)
let http_request_on_progress = field http_request "on_progress" http_on_progress_fn

(** < Optional upload/download progress callback *)
let http_request_on_progress_user_data = field http_request "on_progress_user_data" (ptr void)

(** < User data passed to on_progress *)
let http_request_cancel_token = field http_request "cancel_token" (ptr int32_t)

(** < Optional cooperative cancellation flag                                        (non-zero aborts) *)
let http_request_ws_ctx = field http_request "ws_ctx" (ptr void)

(** < Opaque WebSocket stream context *)
let http_request_sse_ctx = field http_request "sse_ctx" (ptr void)

(** Seals the http_request layout. *)
let () = seal http_request

(** Foreign C declaration. *)
type http_response

(** Ctypes structure descriptor for http_response. *)
let http_response : http_response structure typ = structure "HttpResponse"

(** Struct field descriptor. *)
let http_response_status_code = field http_response "status_code" int32_t

(** < HTTP Status Code (e.g. 200, 404) *)
let http_response_headers = field http_response "headers" http_headers

(** < Response Headers *)
let http_response_body = field http_response "body" (ptr void)

(** < Response Body Payload *)
let http_response_body_len = field http_response "body_len" size_t

(** Seals the http_response layout. *)
let () = seal http_response

(** Foreign C declaration. *)
type http_cookie

(** Ctypes structure descriptor for http_cookie. *)
let http_cookie : http_cookie structure typ = structure "HttpCookie"

(** Struct field descriptor. *)
let http_cookie_name = field http_cookie "name" (ptr char)

(** < Cookie name (allocated) *)
let http_cookie_value = field http_cookie "value" (ptr char)

(** < Cookie value (allocated) *)
let http_cookie_domain = field http_cookie "domain" (ptr char)

(** < Domain attribute (allocated, optional) *)
let http_cookie_path = field http_cookie "path" (ptr char)

(** < Path attribute (allocated, optional) *)
let http_cookie_same_site = field http_cookie "same_site" (ptr char)

(** < SameSite attribute (allocated, optional) *)
let http_cookie_expires = field http_cookie "expires" (ptr void)

(** < Expiration timestamp (unix epoch), 0 if session cookie *)
let http_cookie_secure = field http_cookie "secure" int32_t

(** < Secure flag (1 = true, 0 = false) *)
let http_cookie_http_only = field http_cookie "http_only" int32_t

(** Seals the http_cookie layout. *)
let () = seal http_cookie

(** Foreign C declaration. *)
type http_cookie_jar

(** Ctypes structure descriptor for http_cookie_jar. *)
let http_cookie_jar : http_cookie_jar structure typ = structure "HttpCookieJar"

(** Struct field descriptor. *)
let http_cookie_jar_cookies = field http_cookie_jar "cookies" (ptr http_cookie)

(** < Dynamic array of cookies *)
let http_cookie_jar_count = field http_cookie_jar "count" size_t

(** < Number of cookies stored *)
let http_cookie_jar_capacity = field http_cookie_jar "capacity" size_t

(** Seals the http_cookie_jar layout. *)
let () = seal http_cookie_jar

(** Foreign C declaration. *)
module ExecutionModality = struct
  (** Enumerator constant. *)
  let modality_sync = 0

  (** Enumerator constant. *)
  let modality_async = 1

  (** Enumerator constant. *)
  let modality_thread_pool = 2

  (** Enumerator constant. *)
  let modality_multiprocess = 3

  (** Enumerator constant. *)
  let modality_greenthread = 4

  (** Enumerator constant. *)
  let modality_message_passing = 5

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
  let of_int v =
    if v = modality_sync then `MODALITY_SYNC
    else if v = modality_async then `MODALITY_ASYNC
    else if v = modality_thread_pool then `MODALITY_THREAD_POOL
    else if v = modality_multiprocess then `MODALITY_MULTIPROCESS
    else if v = modality_greenthread then `MODALITY_GREENTHREAD
    else if v = modality_message_passing then `MODALITY_MESSAGE_PASSING
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `MODALITY_SYNC -> modality_sync
    | `MODALITY_ASYNC -> modality_async
    | `MODALITY_THREAD_POOL -> modality_thread_pool
    | `MODALITY_MULTIPROCESS -> modality_multiprocess
    | `MODALITY_GREENTHREAD -> modality_greenthread
    | `MODALITY_MESSAGE_PASSING -> modality_message_passing
    | `Unknown v -> v

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type execution_modality = ExecutionModality.t

(** Ctypes view for execution_modality. *)
let execution_modality : execution_modality typ = ExecutionModality.t_view

(** Foreign C declaration. *)
type modality_context

(** Ctypes structure descriptor for modality_context. *)
let modality_context : modality_context structure typ = structure "ModalityContext"

(** Struct field descriptor. *)
let modality_context_modality = field modality_context "modality" execution_modality

(** < The specific modality selected *)
let modality_context_internal_ctx = field modality_context "internal_ctx" (ptr void)

(** Seals the modality_context layout. *)
let () = seal modality_context

(** Foreign C declaration. *)
type http_future

(** Ctypes structure descriptor for http_future. *)
let http_future : http_future structure typ = structure "HttpFuture"

(** Struct field descriptor. *)
let http_future_is_ready = field http_future "is_ready" int32_t

(** < 1 if completed, 0 otherwise *)
let http_future_error_code = field http_future "error_code" int32_t

(** < Error code if request failed *)
let http_future_response = field http_future "response" (ptr http_response)

(** < The resulting response, if successful *)
let http_future_internal_state = field http_future "internal_state" (ptr void)

(** Seals the http_future layout. *)
let () = seal http_future

(** Foreign C declaration. *)
type http_multi_request

(** Ctypes structure descriptor for http_multi_request. *)
let http_multi_request : http_multi_request structure typ = structure "HttpMultiRequest"

(** Struct field descriptor. *)
let http_multi_request_requests = field http_multi_request "requests" (ptr (ptr http_request))

(** < Array of pointers to requests *)
let http_multi_request_count = field http_multi_request "count" size_t

(** < Number of requests *)
let http_multi_request_capacity = field http_multi_request "capacity" size_t

(** Seals the http_multi_request layout. *)
let () = seal http_multi_request

(** Foreign C declaration. *)
module HttpVersion = struct
  (** Enumerator constant. *)
  let http_version_default = 0

  (** Enumerator constant. *)
  let http_version_1_0 = 1

  (** Enumerator constant. *)
  let http_version_1_1 = 2

  (** Enumerator constant. *)
  let http_version_2 = 4

  (** Enumerator constant. *)
  let http_version_3 = 8

  (** Enumerator constant. *)
  let http_version_any = 15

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
  let of_int v =
    if v = http_version_default then `HTTP_VERSION_DEFAULT
    else if v = http_version_1_0 then `HTTP_VERSION_1_0
    else if v = http_version_1_1 then `HTTP_VERSION_1_1
    else if v = http_version_2 then `HTTP_VERSION_2
    else if v = http_version_3 then `HTTP_VERSION_3
    else if v = http_version_any then `HTTP_VERSION_ANY
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `HTTP_VERSION_DEFAULT -> http_version_default
    | `HTTP_VERSION_1_0 -> http_version_1_0
    | `HTTP_VERSION_1_1 -> http_version_1_1
    | `HTTP_VERSION_2 -> http_version_2
    | `HTTP_VERSION_3 -> http_version_3
    | `HTTP_VERSION_ANY -> http_version_any
    | `Unknown v -> v

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type http_version = HttpVersion.t

(** Ctypes view for http_version. *)
let http_version : http_version typ = HttpVersion.t_view

(** Foreign C declaration. *)
module HttpTlsVersion = struct
  (** Enumerator constant. *)
  let http_tls_version_default = 0

  (** Enumerator constant. *)
  let http_tls_version_1_0 = 1

  (** Enumerator constant. *)
  let http_tls_version_1_1 = 2

  (** Enumerator constant. *)
  let http_tls_version_1_2 = 4

  (** Enumerator constant. *)
  let http_tls_version_1_3 = 8

  (** Enumerator constant. *)
  let http_tls_version_any = 15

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
  let of_int v =
    if v = http_tls_version_default then `HTTP_TLS_VERSION_DEFAULT
    else if v = http_tls_version_1_0 then `HTTP_TLS_VERSION_1_0
    else if v = http_tls_version_1_1 then `HTTP_TLS_VERSION_1_1
    else if v = http_tls_version_1_2 then `HTTP_TLS_VERSION_1_2
    else if v = http_tls_version_1_3 then `HTTP_TLS_VERSION_1_3
    else if v = http_tls_version_any then `HTTP_TLS_VERSION_ANY
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `HTTP_TLS_VERSION_DEFAULT -> http_tls_version_default
    | `HTTP_TLS_VERSION_1_0 -> http_tls_version_1_0
    | `HTTP_TLS_VERSION_1_1 -> http_tls_version_1_1
    | `HTTP_TLS_VERSION_1_2 -> http_tls_version_1_2
    | `HTTP_TLS_VERSION_1_3 -> http_tls_version_1_3
    | `HTTP_TLS_VERSION_ANY -> http_tls_version_any
    | `Unknown v -> v

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type http_tls_version = HttpTlsVersion.t

(** Ctypes view for http_tls_version. *)
let http_tls_version : http_tls_version typ = HttpTlsVersion.t_view

(** Foreign C declaration. *)
type http_config

(** Ctypes structure descriptor for http_config. *)
let http_config : http_config structure typ = structure "HttpConfig"

(** Struct field descriptor. *)
let http_config_timeout_ms = field http_config "timeout_ms" (ptr void)

(** < General timeout in milliseconds *)
let http_config_connect_timeout_ms = field http_config "connect_timeout_ms" (ptr void)

(** < Connect timeout in milliseconds (0 to use                               timeout_ms) *)
let http_config_read_timeout_ms = field http_config "read_timeout_ms" (ptr void)

(** < Receive/Read timeout in milliseconds (0 to use                               timeout_ms) *)
let http_config_write_timeout_ms = field http_config "write_timeout_ms" (ptr void)

(** < Send/Write timeout in milliseconds (0 to use                               timeout_ms) *)
let http_config_verify_peer = field http_config "verify_peer" int32_t

(** < 1 to verify SSL peer, 0 to ignore *)
let http_config_verify_host = field http_config "verify_host" int32_t

(** < 1 to verify SSL host, 0 to ignore *)
let http_config_follow_redirects = field http_config "follow_redirects" int32_t

(** < 1 to automatically follow 3xx redirects, 0 to                               disable *)
let http_config_user_agent = field http_config "user_agent" (ptr char)

(** < Custom User-Agent string *)
let http_config_proxy_url = field http_config "proxy_url" (ptr char)

(** < Proxy URL (e.g. "http://10.0.0.1:8080") *)
let http_config_proxy_username = field http_config "proxy_username" (ptr char)

(** < Proxy basic auth username (optional) *)
let http_config_proxy_password = field http_config "proxy_password" (ptr char)

(** < Proxy basic auth password (optional) *)
let http_config_retry_count = field http_config "retry_count" int32_t

(** < Max retries on failure (default 0) *)
let http_config_retry_policy = field http_config "retry_policy" http_retry_policy

(** < Backoff strategy *)
let http_config_cookie_jar = field http_config "cookie_jar" (ptr http_cookie_jar)

(** < Optional shared cookie jar for                                         persistence across requests *)
let http_config_modality = field http_config "modality" execution_modality

(** < Execution paradigm *)
let http_config_min_threads = field http_config "min_threads" size_t

(** < Min threads for thread pool modality *)
let http_config_max_threads = field http_config "max_threads" size_t

(** < Max threads for thread pool modality *)
let http_config_version_mask = field http_config "version_mask" uint32_t

(** < Preferred HTTP version(s) (bitmask of enum                                     HttpVersion) *)
let http_config_tls_version_mask = field http_config "tls_version_mask" uint32_t

(** < Allowed TLS version(s) (bitmask of enum                                     HttpTlsVersion) *)
let http_config_http3_fallback = field http_config "http3_fallback" int32_t

(** < 1 to fallback to HTTP/1.1/2 if HTTP/3 fails, 0                                otherwise *)
let http_config_ca_path = field http_config "ca_path" (ptr char)

(** < Optional PEM/DER CA bundle file path *)
let http_config_ca_buffer = field http_config "ca_buffer" (ptr uint8_t)

(** < Optional in-memory PEM/DER CA certificate *)
let http_config_ca_buffer_len = field http_config "ca_buffer_len" size_t

(** < Byte length of ca_buffer *)
let http_config_client_cert_path = field http_config "client_cert_path" (ptr char)

(** < Optional mTLS client certificate path *)
let http_config_client_key_path = field http_config "client_key_path" (ptr char)

(** < Optional mTLS client private key path *)
let http_config_cert_pin_sha256 = field http_config "cert_pin_sha256" (ptr char)

(** < Optional SHA-256 SPKI pin (sha256//b64 or hex) *)
let http_config_keep_alive_enabled = field http_config "keep_alive_enabled" int32_t

(** < 1 to enable HTTP/1.1 keep-alive connection                              pooling, 0 to close per request *)
let http_config_keep_alive_idle_ms = field http_config "keep_alive_idle_ms" (ptr void)

(** < Max idle lifetime in ms for pooled connections                               (0 for backend default) *)
let http_config_max_idle_conns = field http_config "max_idle_conns" size_t

(** Seals the http_config layout. *)
let () = seal http_config

(**  Opaque structure representing the transport backend context. *)
type http_transport_context

(** Ctypes structure descriptor for http_transport_context. *)
let http_transport_context : http_transport_context structure typ = structure "HttpTransportContext"

(** Foreign C declaration. *)
type http_send_fn = (http_transport_context structure ptr -> http_request structure ptr -> http_response structure ptr ptr -> unit ptr)

(** Ctypes descriptor for http_send_fn. *)
let http_send_fn : http_send_fn typ = (Foreign.funptr ((ptr http_transport_context) @-> (ptr http_request) @-> (ptr (ptr http_response)) @-> returning (ptr void)))

(**  Opaque structure representing the asynchronous event loop. *)
type modality_event_loop

(** Ctypes structure descriptor for modality_event_loop. *)
let modality_event_loop : modality_event_loop structure typ = structure "ModalityEventLoop"

(** Foreign C declaration. *)
type http_send_multi_fn = (http_transport_context structure ptr -> modality_event_loop structure ptr -> http_multi_request structure ptr -> http_future structure ptr ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for http_send_multi_fn. *)
let http_send_multi_fn : http_send_multi_fn typ = (Foreign.funptr ((ptr http_transport_context) @-> (ptr modality_event_loop) @-> (ptr http_multi_request) @-> (ptr (ptr http_future)) @-> returning c_abstract_http_error_t))

(**  Opaque structure representing the thread pool. *)
type abstract_http_thread_pool

(** Ctypes structure descriptor for abstract_http_thread_pool. *)
let abstract_http_thread_pool : abstract_http_thread_pool structure typ = structure "AbstractHttpThreadPool"

(**  Opaque structure representing the actor message bus. *)
type abstract_http_message_bus

(** Ctypes structure descriptor for abstract_http_message_bus. *)
let abstract_http_message_bus : abstract_http_message_bus structure typ = structure "AbstractHttpMessageBus"

(** Foreign C declaration. *)
type http_client

(** Ctypes structure descriptor for http_client. *)
let http_client : http_client structure typ = structure "HttpClient"

(** Struct field descriptor. *)
let http_client_transport = field http_client "transport" (ptr http_transport_context)

(** < Backend-specific context (CURL , HINTERNET, etc.) *)
let http_client_f_send = field http_client "send" http_send_fn

(** < Function pointer to execute requests *)
let http_client_f_send_multi = field http_client "send_multi" http_send_multi_fn

(** < Function pointer for multi/async requests *)
let http_client_base_url = field http_client "base_url" (ptr char)

(** < Base URL for API calls *)
let http_client_config = field http_client "config" http_config

(**  Runtime State *)
let http_client_loop = field http_client "loop" (ptr modality_event_loop)

(** < Event loop for async mode *)
let http_client_thread_pool = field http_client "thread_pool" (ptr abstract_http_thread_pool)

(** < Thread pool for multi-threaded mode *)
let http_client_message_bus = field http_client "message_bus" (ptr abstract_http_message_bus)

(** < Message bus for actor message-passing mode *)
let http_client_use_multiprocess_ipc = field http_client "use_multiprocess_ipc" int32_t

(** Seals the http_client layout. *)
let () = seal http_client

(** Foreign C declaration. *)
type http_multi_progress_cb = (Unsigned.size_t -> Unsigned.size_t -> unit ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for http_multi_progress_cb. *)
let http_multi_progress_cb : http_multi_progress_cb typ = (Foreign.funptr (size_t @-> size_t @-> (ptr void) @-> returning c_abstract_http_error_t))

(** Foreign C declaration. *)
let inline = 0

(** Foreign C declaration. *)
let _bool = 0

(** Foreign C declaration. *)
let __forceinline = 0

(** Foreign C declaration. *)
let enotsup = 0

(** Foreign C declaration. *)
let enosys = 0

(** Foreign C declaration. *)
let ecanceled = 0

(** Foreign C declaration. *)
let eloop = 40

(** Foreign C declaration. *)
let econnrefused = 111

(** Foreign C declaration. *)
let ehostunreach = 113

(** Foreign C declaration. *)
let c_abstract_http_num_format = "%I64d"

(** Foreign C declaration. *)
let abstract_http_int64_fmt = "%I64d"

(** Foreign C declaration. *)
let num_long_fmt = "l"

(**  64-bit signed integer for legacy MSVC *)
type abstract_http_int64_t = int64

(** Ctypes descriptor for abstract_http_int64_t. *)
let abstract_http_int64_t : abstract_http_int64_t typ = int64_t

(**  64-bit unsigned integer for legacy MSVC *)
type abstract_http_uint64_t = Unsigned.uint64

(** Ctypes descriptor for abstract_http_uint64_t. *)
let abstract_http_uint64_t : abstract_http_uint64_t typ = uint64_t

(** Raw Ctypes foreign binding for c_abstract_http_strdup. *)
let _raw_c_abstract_http_strdup = foreign ~from:_lib "c_abstract_http_strdup" (string @-> (ptr (ptr char)) @-> returning c_abstract_http_error_t)

(**  Duplicate a NUL-terminated string onto the heap.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let c_abstract_http_strdup _arg_0 =
  let _out_1 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_c_abstract_http_strdup _arg_0 _out_1 in
  (_ret, (!@ _out_1))

(** Raw Ctypes foreign binding for http_client_send. *)
let _raw_http_client_send = foreign ~from:_lib ~release_runtime_lock:true "http_client_send" ((ptr http_client) @-> (ptr http_request) @-> (ptr (ptr http_response)) @-> returning c_abstract_http_error_t)

(**  Send a single HTTP request through the unified client middleware   pipeline.    Resolves relative URLs against `client->base_url`, flattens multipart parts,   injects matching cookies from `client->config.cookie_jar`, executes automatic   retries according to `client->config.retry_count` and   `client->config.retry_policy` (including `Retry-After` headers), and parses   response `Set-Cookie` headers back into `client->config.cookie_jar`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let http_client_send _arg_0 _arg_1 =
  let _out_1 = Ctypes.allocate http_request _arg_1 in
  let _out_2 = Ctypes.allocate (ptr http_response) (from_voidp http_response null) in
  let _ret = _raw_http_client_send _arg_0 _out_1 _out_2 in
  (_ret, (!@ _out_1), (!@ _out_2))

(** Raw Ctypes foreign binding for http_client_send_multi. *)
let _raw_http_client_send_multi = foreign ~from:_lib ~release_runtime_lock:true "http_client_send_multi" ((ptr http_client) @-> (ptr (ptr http_request)) @-> size_t @-> (ptr (ptr http_future)) @-> http_multi_progress_cb @-> (ptr void) @-> int32_t @-> returning c_abstract_http_error_t)

(**  Dispatch multiple requests concurrently based on the client's   modality.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @param _arg_6 Input argument.
    @return Wrapped call result. *)
let http_client_send_multi _arg_0 _arg_1 _arg_2 _arg_4 _arg_5 _arg_6 =
  let _out_3 = Ctypes.allocate (ptr http_future) (from_voidp http_future null) in
  let _ret = _raw_http_client_send_multi _arg_0 _arg_1 _arg_2 _out_3 _arg_4 _arg_5 _arg_6 in
  (_ret, (!@ _out_3))

(**  Executes the http_headers_init operation. *)
let http_headers_init = foreign ~from:_lib "http_headers_init" ((ptr http_headers) @-> returning c_abstract_http_error_t)

(**  Executes the http_headers_free operation. *)
let http_headers_free = foreign ~from:_lib "http_headers_free" ((ptr http_headers) @-> returning c_abstract_http_error_t)

(**  Executes the http_headers_add operation. *)
let http_headers_add = foreign ~from:_lib "http_headers_add" ((ptr http_headers) @-> string @-> string @-> returning c_abstract_http_error_t)

(**  Retrieves the value for a specific header key. *)
let http_headers_get = foreign ~from:_lib "http_headers_get" ((ptr http_headers) @-> string @-> (ptr (ptr char)) @-> returning c_abstract_http_error_t)

(**  Removes a header by key. *)
let http_headers_remove = foreign ~from:_lib "http_headers_remove" ((ptr http_headers) @-> string @-> returning c_abstract_http_error_t)

(**  Initialize a cookie jar. *)
let http_cookie_jar_init = foreign ~from:_lib "http_cookie_jar_init" ((ptr http_cookie_jar) @-> returning c_abstract_http_error_t)

(**  Free resources held by a cookie jar. *)
let http_cookie_jar_free = foreign ~from:_lib "http_cookie_jar_free" ((ptr http_cookie_jar) @-> returning c_abstract_http_error_t)

(**  Add or update a cookie in the jar. *)
let http_cookie_jar_set = foreign ~from:_lib "http_cookie_jar_set" ((ptr http_cookie_jar) @-> string @-> string @-> returning c_abstract_http_error_t)

(**  Get a cookie value from the jar. *)
let http_cookie_jar_get = foreign ~from:_lib "http_cookie_jar_get" ((ptr http_cookie_jar) @-> string @-> (ptr (ptr char)) @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for http_cookie_jar_parse_set_cookie. *)
let _raw_http_cookie_jar_parse_set_cookie = foreign ~from:_lib "http_cookie_jar_parse_set_cookie" ((ptr http_cookie_jar) @-> string @-> returning c_abstract_http_error_t)

(**  Parse an RFC 6265 Set-Cookie header string into the cookie jar.    Extracts cookie name, value, Domain, Path, Expires, Max-Age, Secure,   HttpOnly, and SameSite attributes and inserts or updates the matching entry.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let http_cookie_jar_parse_set_cookie _arg_0 _arg_1 =
  let _out_0 = Ctypes.allocate http_cookie_jar _arg_0 in
  let _ret = _raw_http_cookie_jar_parse_set_cookie _out_0 _arg_1 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_cookie_jar_build_header. *)
let _raw_http_cookie_jar_build_header = foreign ~from:_lib "http_cookie_jar_build_header" ((ptr http_cookie_jar) @-> string @-> (ptr (ptr char)) @-> returning c_abstract_http_error_t)

(**  Build an outgoing RFC 6265 Cookie header value for a request URL.    Filters stored cookies by Domain, Path, Secure scheme, and expiration time.   Sets ` out_cookie_header` to NULL with C_ABSTRACT_HTTP_SUCCESS when no   cookies match.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let http_cookie_jar_build_header _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_http_cookie_jar_build_header _arg_0 _arg_1 _out_2 in
  (_ret, (!@ _out_2))

(**  Executes the http_config_init operation. *)
let http_config_init = foreign ~from:_lib "http_config_init" ((ptr http_config) @-> returning c_abstract_http_error_t)

(**  Executes the http_config_free operation. *)
let http_config_free = foreign ~from:_lib "http_config_free" ((ptr http_config) @-> returning c_abstract_http_error_t)

(**  Executes the http_client_init operation. *)
let http_client_init = foreign ~from:_lib "http_client_init" ((ptr http_client) @-> returning c_abstract_http_error_t)

(**  Executes the http_client_free operation. *)
let http_client_free = foreign ~from:_lib "http_client_free" ((ptr http_client) @-> returning c_abstract_http_error_t)

(**  Executes the http_request_init operation. *)
let http_request_init = foreign ~from:_lib "http_request_init" ((ptr http_request) @-> returning c_abstract_http_error_t)

(**  Executes the http_request_free operation. *)
let http_request_free = foreign ~from:_lib "http_request_free" ((ptr http_request) @-> returning c_abstract_http_error_t)

(**  Initialize a ModalityContext. *)
let http_modality_context_init = foreign ~from:_lib "http_modality_context_init" ((ptr modality_context) @-> returning c_abstract_http_error_t)

(**  Free a ModalityContext. *)
let http_modality_context_free = foreign ~from:_lib "http_modality_context_free" ((ptr modality_context) @-> returning c_abstract_http_error_t)

(**  Initialize a HttpFuture. *)
let http_future_init = foreign ~from:_lib "http_future_init" ((ptr http_future) @-> returning c_abstract_http_error_t)

(**  Free a HttpFuture. *)
let http_future_free = foreign ~from:_lib "http_future_free" ((ptr http_future) @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for http_future_await. *)
let _raw_http_future_await = foreign ~from:_lib ~release_runtime_lock:true "http_future_await" ((ptr http_future) @-> returning c_abstract_http_error_t)

(**  Wait for a deferred HttpFuture to complete and return its status enum.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let http_future_await _arg_0 =
  let _out_0 = Ctypes.allocate http_future _arg_0 in
  let _ret = _raw_http_future_await _out_0 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_future_cancel. *)
let _raw_http_future_cancel = foreign ~from:_lib "http_future_cancel" ((ptr http_future) @-> returning c_abstract_http_error_t)

(**  Mark an HttpFuture as cancelled and notify any waiting callers.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let http_future_cancel _arg_0 =
  let _out_0 = Ctypes.allocate http_future _arg_0 in
  let _ret = _raw_http_future_cancel _out_0 in
  (_ret, (!@ _out_0))

(**  Initialize an HttpMultiRequest. *)
let http_multi_request_init = foreign ~from:_lib "http_multi_request_init" ((ptr http_multi_request) @-> returning c_abstract_http_error_t)

(**  Free an HttpMultiRequest. *)
let http_multi_request_free = foreign ~from:_lib "http_multi_request_free" ((ptr http_multi_request) @-> returning c_abstract_http_error_t)

(**  Add a request to a multi-request struct. *)
let http_multi_request_add = foreign ~from:_lib "http_multi_request_add" ((ptr http_multi_request) @-> (ptr http_request) @-> returning c_abstract_http_error_t)

(**  Executes the http_request_set_auth_bearer operation. *)
let http_request_set_auth_bearer = foreign ~from:_lib "http_request_set_auth_bearer" ((ptr http_request) @-> string @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for http_request_set_auth_basic. *)
let _raw_http_request_set_auth_basic = foreign ~from:_lib "http_request_set_auth_basic" ((ptr http_request) @-> string @-> returning c_abstract_http_error_t)

(**  Set HTTP Basic Authorization header with a pre-encoded token.    The token must be the base64-encoded "username:password" string.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let http_request_set_auth_basic _arg_0 _arg_1 =
  let _out_0 = Ctypes.allocate http_request _arg_0 in
  let _ret = _raw_http_request_set_auth_basic _out_0 _arg_1 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_request_set_auth_basic_userpwd. *)
let _raw_http_request_set_auth_basic_userpwd = foreign ~from:_lib "http_request_set_auth_basic_userpwd" ((ptr http_request) @-> string @-> string @-> returning c_abstract_http_error_t)

(**  Set HTTP Basic Authorization header by encoding username and password.    Base64 encodes the "username:password" and applies the Authorization header.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let http_request_set_auth_basic_userpwd _arg_0 _arg_1 _arg_2 =
  let _out_0 = Ctypes.allocate http_request _arg_0 in
  let _ret = _raw_http_request_set_auth_basic_userpwd _out_0 _arg_1 _arg_2 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_request_init_oauth2_password_grant. *)
let _raw_http_request_init_oauth2_password_grant = foreign ~from:_lib "http_request_init_oauth2_password_grant" ((ptr http_request) @-> string @-> string @-> string @-> string @-> string @-> string @-> returning c_abstract_http_error_t)

(**  Construct an OAuth 2.0 Password Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @param _arg_6 Input argument.
    @return Wrapped call result. *)
let http_request_init_oauth2_password_grant _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 _arg_6 =
  let _out_0 = Ctypes.allocate http_request _arg_0 in
  let _ret = _raw_http_request_init_oauth2_password_grant _out_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 _arg_6 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_request_init_oauth2_refresh_token_grant. *)
let _raw_http_request_init_oauth2_refresh_token_grant = foreign ~from:_lib "http_request_init_oauth2_refresh_token_grant" ((ptr http_request) @-> string @-> string @-> string @-> string @-> string @-> returning c_abstract_http_error_t)

(**  Construct an OAuth 2.0 Refresh Token Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Wrapped call result. *)
let http_request_init_oauth2_refresh_token_grant _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 =
  let _out_0 = Ctypes.allocate http_request _arg_0 in
  let _ret = _raw_http_request_init_oauth2_refresh_token_grant _out_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_request_init_oauth2_authorization_code_grant. *)
let _raw_http_request_init_oauth2_authorization_code_grant = foreign ~from:_lib "http_request_init_oauth2_authorization_code_grant" ((ptr http_request) @-> string @-> string @-> string @-> string @-> string @-> string @-> returning c_abstract_http_error_t)

(**  Construct an OAuth 2.0 Authorization Code Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @param _arg_6 Input argument.
    @return Wrapped call result. *)
let http_request_init_oauth2_authorization_code_grant _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 _arg_6 =
  let _out_0 = Ctypes.allocate http_request _arg_0 in
  let _ret = _raw_http_request_init_oauth2_authorization_code_grant _out_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 _arg_6 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_request_init_oauth2_client_credentials_grant. *)
let _raw_http_request_init_oauth2_client_credentials_grant = foreign ~from:_lib "http_request_init_oauth2_client_credentials_grant" ((ptr http_request) @-> string @-> string @-> string @-> string @-> returning c_abstract_http_error_t)

(**  Construct an OAuth 2.0 Client Credentials Grant Request.    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @return Wrapped call result. *)
let http_request_init_oauth2_client_credentials_grant _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 =
  let _out_0 = Ctypes.allocate http_request _arg_0 in
  let _ret = _raw_http_request_init_oauth2_client_credentials_grant _out_0 _arg_1 _arg_2 _arg_3 _arg_4 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_request_init_oauth2_jwt_bearer_grant. *)
let _raw_http_request_init_oauth2_jwt_bearer_grant = foreign ~from:_lib "http_request_init_oauth2_jwt_bearer_grant" ((ptr http_request) @-> string @-> string @-> string @-> returning c_abstract_http_error_t)

(**  Construct an OAuth 2.0 JWT Bearer Grant Request (RFC 7523).    Configures the provided HttpRequest object for a POST to the specified token   endpoint with application/x-www-form-urlencoded content.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
let http_request_init_oauth2_jwt_bearer_grant _arg_0 _arg_1 _arg_2 _arg_3 =
  let _out_0 = Ctypes.allocate http_request _arg_0 in
  let _ret = _raw_http_request_init_oauth2_jwt_bearer_grant _out_0 _arg_1 _arg_2 _arg_3 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_request_init_oauth2_device_authorization_request. *)
let _raw_http_request_init_oauth2_device_authorization_request = foreign ~from:_lib "http_request_init_oauth2_device_authorization_request" ((ptr http_request) @-> string @-> string @-> string @-> returning c_abstract_http_error_t)

(**  Construct an OAuth 2.0 Device Authorization Request (RFC 8628).    Configures the provided HttpRequest object for a POST to the specified device   authorization endpoint.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
let http_request_init_oauth2_device_authorization_request _arg_0 _arg_1 _arg_2 _arg_3 =
  let _out_0 = Ctypes.allocate http_request _arg_0 in
  let _ret = _raw_http_request_init_oauth2_device_authorization_request _out_0 _arg_1 _arg_2 _arg_3 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_request_init_oauth2_device_access_token_request. *)
let _raw_http_request_init_oauth2_device_access_token_request = foreign ~from:_lib "http_request_init_oauth2_device_access_token_request" ((ptr http_request) @-> string @-> string @-> string @-> returning c_abstract_http_error_t)

(**  Construct an OAuth 2.0 Device Access Token Request (RFC 8628).    Configures the provided HttpRequest object for a POST to the token endpoint   to poll for a device code.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
let http_request_init_oauth2_device_access_token_request _arg_0 _arg_1 _arg_2 _arg_3 =
  let _out_0 = Ctypes.allocate http_request _arg_0 in
  let _ret = _raw_http_request_init_oauth2_device_access_token_request _out_0 _arg_1 _arg_2 _arg_3 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_request_init_oauth2_token_revocation. *)
let _raw_http_request_init_oauth2_token_revocation = foreign ~from:_lib "http_request_init_oauth2_token_revocation" ((ptr http_request) @-> string @-> string @-> string @-> string @-> string @-> returning c_abstract_http_error_t)

(**  Construct an OAuth 2.0 Token Revocation Request (RFC 7009).    Configures the provided HttpRequest object for a POST to the token revocation   endpoint.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Wrapped call result. *)
let http_request_init_oauth2_token_revocation _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 =
  let _out_0 = Ctypes.allocate http_request _arg_0 in
  let _ret = _raw_http_request_init_oauth2_token_revocation _out_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_request_init_oauth2_token_introspection. *)
let _raw_http_request_init_oauth2_token_introspection = foreign ~from:_lib "http_request_init_oauth2_token_introspection" ((ptr http_request) @-> string @-> string @-> string @-> string @-> string @-> returning c_abstract_http_error_t)

(**  Construct an OAuth 2.0 Token Introspection Request (RFC 7662).    Configures the provided HttpRequest object for a POST to the token   introspection endpoint.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Wrapped call result. *)
let http_request_init_oauth2_token_introspection _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 =
  let _out_0 = Ctypes.allocate http_request _arg_0 in
  let _ret = _raw_http_request_init_oauth2_token_introspection _out_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_oauth2_build_authorization_url. *)
let _raw_http_oauth2_build_authorization_url = foreign ~from:_lib "http_oauth2_build_authorization_url" (string @-> string @-> string @-> string @-> string @-> string @-> string @-> string @-> (ptr (ptr char)) @-> returning c_abstract_http_error_t)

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
let http_oauth2_build_authorization_url _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 _arg_6 _arg_7 =
  let _out_8 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_http_oauth2_build_authorization_url _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 _arg_6 _arg_7 _out_8 in
  (_ret, (!@ _out_8))

(** Raw Ctypes foreign binding for http_oauth2_localhost_intercept. *)
let _raw_http_oauth2_localhost_intercept = foreign ~from:_lib ~release_runtime_lock:true "http_oauth2_localhost_intercept" (uint16_t @-> string @-> (ptr (ptr char)) @-> (ptr (ptr char)) @-> (ptr (ptr char)) @-> (ptr (ptr char)) @-> returning c_abstract_http_error_t)

(**  Synchronous localhost server intercept for OAuth 2.0 loopback flow.    Starts a minimal HTTP server on 127.0.0.1 at the specified port, accepts   exactly one incoming connection, parses the HTTP GET request line for   query parameters ('code', 'state', 'error', 'error_description'), and   responds with the provided HTML success/failure message.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let http_oauth2_localhost_intercept _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _out_3 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _out_4 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _out_5 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_http_oauth2_localhost_intercept _arg_0 _arg_1 _out_2 _out_3 _out_4 _out_5 in
  (_ret, (!@ _out_2), (!@ _out_3), (!@ _out_4), (!@ _out_5))

(**  Executes the http_response_init operation. *)
let http_response_init = foreign ~from:_lib "http_response_init" ((ptr http_response) @-> returning c_abstract_http_error_t)

(**  Executes the http_response_free operation. *)
let http_response_free = foreign ~from:_lib "http_response_free" ((ptr http_response) @-> returning c_abstract_http_error_t)

(**  Saves an HTTP response to a file. *)
let http_response_save_to_file = foreign ~from:_lib ~release_runtime_lock:true "http_response_save_to_file" ((ptr http_response) @-> string @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for http_parts_init. *)
let _raw_http_parts_init = foreign ~from:_lib "http_parts_init" ((ptr http_parts) @-> returning c_abstract_http_error_t)

(**  Initialize parts container.
    @param () Unit argument.
    @return Wrapped call result. *)
let http_parts_init () =
  let _out_0 = Ctypes.allocate http_parts (make http_parts) in
  let _ret = _raw_http_parts_init _out_0 in
  (_ret, (!@ _out_0))

(**  Free parts container contents. *)
let http_parts_free = foreign ~from:_lib "http_parts_free" ((ptr http_parts) @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for http_request_add_part. *)
let _raw_http_request_add_part = foreign ~from:_lib "http_request_add_part" ((ptr http_request) @-> string @-> string @-> string @-> (ptr void) @-> size_t @-> returning c_abstract_http_error_t)

(**  Add a part to the request.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Wrapped call result. *)
let http_request_add_part _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 =
  let _out_0 = Ctypes.allocate http_request _arg_0 in
  let _ret = _raw_http_request_add_part _out_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_request_add_part_header_last. *)
let _raw_http_request_add_part_header_last = foreign ~from:_lib "http_request_add_part_header_last" ((ptr http_request) @-> string @-> string @-> returning c_abstract_http_error_t)

(**  Add a header to the most recently added multipart part.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let http_request_add_part_header_last _arg_0 _arg_1 _arg_2 =
  let _out_0 = Ctypes.allocate http_request _arg_0 in
  let _ret = _raw_http_request_add_part_header_last _out_0 _arg_1 _arg_2 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_request_flatten_parts. *)
let _raw_http_request_flatten_parts = foreign ~from:_lib "http_request_flatten_parts" ((ptr http_request) @-> returning c_abstract_http_error_t)

(**  Flatten parts into a single multipart/form-data body buffer.    Generates the boundary, headers, and payload for all parts, concatenates them   into `req->body`, and sets the `Content-Type` header on `req`.   Used by transport layers that lack native multipart support or for   consistency.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let http_request_flatten_parts _arg_0 =
  let _out_0 = Ctypes.allocate http_request _arg_0 in
  let _ret = _raw_http_request_flatten_parts _out_0 in
  (_ret, (!@ _out_0))

(** Foreign C declaration. *)
module CmpModality = struct
  (** Enumerator constant. *)
  let cmp_modality_sync_single = 0

  (** Enumerator constant. *)
  let cmp_modality_sync_multi = 1

  (** Enumerator constant. *)
  let cmp_modality_async_single = 2

  (** Enumerator constant. *)
  let cmp_modality_async_multi = 3

  (** Enumerator constant. *)
  let cmp_modality_greenthreads = 4

  (** Enumerator constant. *)
  let cmp_modality_multiprocess_actor = 5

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
  let of_int v =
    if v = cmp_modality_sync_single then `CMP_MODALITY_SYNC_SINGLE
    else if v = cmp_modality_sync_multi then `CMP_MODALITY_SYNC_MULTI
    else if v = cmp_modality_async_single then `CMP_MODALITY_ASYNC_SINGLE
    else if v = cmp_modality_async_multi then `CMP_MODALITY_ASYNC_MULTI
    else if v = cmp_modality_greenthreads then `CMP_MODALITY_GREENTHREADS
    else if v = cmp_modality_multiprocess_actor then `CMP_MODALITY_MULTIPROCESS_ACTOR
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `CMP_MODALITY_SYNC_SINGLE -> cmp_modality_sync_single
    | `CMP_MODALITY_SYNC_MULTI -> cmp_modality_sync_multi
    | `CMP_MODALITY_ASYNC_SINGLE -> cmp_modality_async_single
    | `CMP_MODALITY_ASYNC_MULTI -> cmp_modality_async_multi
    | `CMP_MODALITY_GREENTHREADS -> cmp_modality_greenthreads
    | `CMP_MODALITY_MULTIPROCESS_ACTOR -> cmp_modality_multiprocess_actor
    | `Unknown v -> v

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type cmp_modality = CmpModality.t

(** Ctypes view for cmp_modality. *)
let cmp_modality : cmp_modality typ = CmpModality.t_view

(** Foreign C declaration. *)
type cmp_app_config

(** Ctypes structure descriptor for cmp_app_config. *)
let cmp_app_config : cmp_app_config structure typ = structure "CmpAppConfig"

(** Struct field descriptor. *)
let cmp_app_config_modality = field cmp_app_config "modality" int32_t

(** < cast from cmp_modality_t *)
let cmp_app_config_min_threads = field cmp_app_config "min_threads" size_t

(** < minimum threads for pools *)
let cmp_app_config_max_threads = field cmp_app_config "max_threads" size_t

(** Seals the cmp_app_config layout. *)
let () = seal cmp_app_config

(** Foreign C declaration. *)
type cmp_progress_binding

(** Ctypes structure descriptor for cmp_progress_binding. *)
let cmp_progress_binding : cmp_progress_binding structure typ = structure "CmpProgressBinding"

(** Struct field descriptor. *)
let cmp_progress_binding_ui_component = field cmp_progress_binding "ui_component" (ptr void)

(** < Pointer to UI component state *)
let cmp_progress_binding_update_progress = field cmp_progress_binding "update_progress" (Foreign.funptr ((ptr void) @-> float @-> returning c_abstract_http_error_t))

(** < Callback for updating progress *)
let cmp_progress_binding_cancel_requested = field cmp_progress_binding "cancel_requested" int32_t

(** < 1 if the user closed the UI view and wants to abort *)
let cmp_progress_binding_framework_cb = field cmp_progress_binding "framework_cb" (ptr void)

(** < Generic pointer referencing framework hook *)
let cmp_progress_binding_context = field cmp_progress_binding "context" (ptr void)

(** Seals the cmp_progress_binding layout. *)
let () = seal cmp_progress_binding

(** Foreign C declaration. *)
type cmp_framework_ui_hook_fn = (unit ptr -> unit ptr -> float -> c_abstract_http_error_t)

(** Ctypes descriptor for cmp_framework_ui_hook_fn. *)
let cmp_framework_ui_hook_fn : cmp_framework_ui_hook_fn typ = (Foreign.funptr ((ptr void) @-> (ptr void) @-> float @-> returning c_abstract_http_error_t))

(** Raw Ctypes foreign binding for cmp_http_modality_adapter. *)
let _raw_cmp_http_modality_adapter = foreign ~from:_lib "cmp_http_modality_adapter" (int32_t @-> (ptr execution_modality) @-> returning c_abstract_http_error_t)

(**  Converts a c-multiplatform modality to a c-abstract-http modality.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let cmp_http_modality_adapter _arg_0 =
  let _out_1 = Ctypes.allocate execution_modality (ExecutionModality.of_int 0) in
  let _ret = _raw_cmp_http_modality_adapter _arg_0 _out_1 in
  (_ret, (!@ _out_1))

(**  Injects c-multiplatform configuration into the HTTP configuration.    Applies the framework's modality and thread pool limits to the HTTP layer. *)
let cmp_http_inject_config = foreign ~from:_lib "cmp_http_inject_config" ((ptr cmp_app_config) @-> (ptr http_config) @-> returning c_abstract_http_error_t)

(**  Default progress callback that hooks into the CmpProgressBinding. *)
let cmp_http_progress_adapter = foreign ~from:_lib "cmp_http_progress_adapter" (size_t @-> size_t @-> (ptr void) @-> returning c_abstract_http_error_t)

(**  Bind a `CmpProgressBinding` (progress hook + cooperative cancellation   flag) onto an `HttpRequest`.    Configures `req->on_progress`, `req->on_progress_user_data`, and   `req->cancel_token` (`&binding->cancel_requested`). Passing `binding == NULL`   detaches any active CMP binding from `req`. *)
let cmp_http_bind_request = foreign ~from:_lib "cmp_http_bind_request" ((ptr http_request) @-> (ptr cmp_progress_binding) @-> returning c_abstract_http_error_t)

(** Foreign C declaration. *)
module HttpLoopEvent = struct
  (** Enumerator constant. *)
  let http_loop_read = 1

  (** Enumerator constant. *)
  let http_loop_write = 2

  (** Enumerator constant. *)
  let http_loop_error = 4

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
  let of_int v =
    if v = http_loop_read then `HTTP_LOOP_READ
    else if v = http_loop_write then `HTTP_LOOP_WRITE
    else if v = http_loop_error then `HTTP_LOOP_ERROR
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `HTTP_LOOP_READ -> http_loop_read
    | `HTTP_LOOP_WRITE -> http_loop_write
    | `HTTP_LOOP_ERROR -> http_loop_error
    | `Unknown v -> v

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type http_loop_event = HttpLoopEvent.t

(** Ctypes view for http_loop_event. *)
let http_loop_event : http_loop_event typ = HttpLoopEvent.t_view

(** Foreign C declaration. *)
module HttpLoopBackend = struct
  (** Enumerator constant. *)
  let http_loop_backend_auto = 0

  (** Enumerator constant. *)
  let http_loop_backend_select = 1

  (** Enumerator constant. *)
  let http_loop_backend_epoll = 2

  (** Enumerator constant. *)
  let http_loop_backend_kqueue = 3

  (** Enumerator constant. *)
  let http_loop_backend_iocp = 4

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
  let of_int v =
    if v = http_loop_backend_auto then `HTTP_LOOP_BACKEND_AUTO
    else if v = http_loop_backend_select then `HTTP_LOOP_BACKEND_SELECT
    else if v = http_loop_backend_epoll then `HTTP_LOOP_BACKEND_EPOLL
    else if v = http_loop_backend_kqueue then `HTTP_LOOP_BACKEND_KQUEUE
    else if v = http_loop_backend_iocp then `HTTP_LOOP_BACKEND_IOCP
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `HTTP_LOOP_BACKEND_AUTO -> http_loop_backend_auto
    | `HTTP_LOOP_BACKEND_SELECT -> http_loop_backend_select
    | `HTTP_LOOP_BACKEND_EPOLL -> http_loop_backend_epoll
    | `HTTP_LOOP_BACKEND_KQUEUE -> http_loop_backend_kqueue
    | `HTTP_LOOP_BACKEND_IOCP -> http_loop_backend_iocp
    | `Unknown v -> v

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type http_loop_backend = HttpLoopBackend.t

(** Ctypes view for http_loop_backend. *)
let http_loop_backend : http_loop_backend typ = HttpLoopBackend.t_view

(** Foreign C declaration. *)
type http_loop_cb = (modality_event_loop structure ptr -> int32 -> int32 -> unit ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for http_loop_cb. *)
let http_loop_cb : http_loop_cb typ = (Foreign.funptr ((ptr modality_event_loop) @-> int32_t @-> int32_t @-> (ptr void) @-> returning c_abstract_http_error_t))

(** Foreign C declaration. *)
type http_timer_cb = (modality_event_loop structure ptr -> int32 -> unit ptr -> unit ptr)

(** Ctypes descriptor for http_timer_cb. *)
let http_timer_cb : http_timer_cb typ = (Foreign.funptr ((ptr modality_event_loop) @-> int32_t @-> (ptr void) @-> returning (ptr void)))

(** Foreign C declaration. *)
type http_loop_hooks

(** Ctypes structure descriptor for http_loop_hooks. *)
let http_loop_hooks : http_loop_hooks structure typ = structure "HttpLoopHooks"

(** Struct field descriptor. *)
let http_loop_hooks_external_context = field http_loop_hooks "external_context" (ptr void)

(**  Polling Hooks *)
let http_loop_hooks_add_fd = field http_loop_hooks "add_fd" (Foreign.funptr ((ptr void) @-> int32_t @-> int32_t @-> http_loop_cb @-> (ptr void) @-> returning c_abstract_http_error_t))

(** < Register file descriptor *)
let http_loop_hooks_mod_fd = field http_loop_hooks "mod_fd" (Foreign.funptr ((ptr void) @-> int32_t @-> int32_t @-> returning c_abstract_http_error_t))

(** < Modify file descriptor events *)
let http_loop_hooks_remove_fd = field http_loop_hooks "remove_fd" (Foreign.funptr ((ptr void) @-> int32_t @-> returning c_abstract_http_error_t))

(**  Timer Hooks *)
let http_loop_hooks_add_timer = field http_loop_hooks "add_timer" (Foreign.funptr ((ptr void) @-> (ptr void) @-> http_timer_cb @-> (ptr void) @-> (ptr int32_t) @-> returning c_abstract_http_error_t))

(** < Register a timer *)
let http_loop_hooks_cancel_timer = field http_loop_hooks "cancel_timer" (Foreign.funptr ((ptr void) @-> int32_t @-> returning c_abstract_http_error_t))

(**  Wakeup Hook *)
let http_loop_hooks_wakeup = field http_loop_hooks "wakeup" (Foreign.funptr ((ptr void) @-> returning c_abstract_http_error_t))

(** Seals the http_loop_hooks layout. *)
let () = seal http_loop_hooks

(** Raw Ctypes foreign binding for http_loop_init. *)
let _raw_http_loop_init = foreign ~from:_lib "http_loop_init" ((ptr (ptr modality_event_loop)) @-> returning c_abstract_http_error_t)

(**  Initialize an event loop context using the platform's optimal backend.
    @param () Unit argument.
    @return Wrapped call result. *)
let http_loop_init () =
  let _out_0 = Ctypes.allocate (ptr modality_event_loop) (from_voidp modality_event_loop null) in
  let _ret = _raw_http_loop_init _out_0 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_loop_init_with_backend. *)
let _raw_http_loop_init_with_backend = foreign ~from:_lib "http_loop_init_with_backend" ((ptr (ptr modality_event_loop)) @-> http_loop_backend @-> returning c_abstract_http_error_t)

(**  Initialize an event loop context with an explicit I/O backend.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let http_loop_init_with_backend _arg_1 =
  let _out_0 = Ctypes.allocate (ptr modality_event_loop) (from_voidp modality_event_loop null) in
  let _ret = _raw_http_loop_init_with_backend _out_0 _arg_1 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for http_loop_get_backend. *)
let _raw_http_loop_get_backend = foreign ~from:_lib "http_loop_get_backend" ((ptr modality_event_loop) @-> (ptr http_loop_backend) @-> returning c_abstract_http_error_t)

(**  Query the active I/O multiplexing backend of an event loop.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let http_loop_get_backend _arg_0 =
  let _out_1 = Ctypes.allocate http_loop_backend (HttpLoopBackend.of_int 0) in
  let _ret = _raw_http_loop_get_backend _arg_0 _out_1 in
  (_ret, (!@ _out_1))

(** Raw Ctypes foreign binding for http_loop_init_external. *)
let _raw_http_loop_init_external = foreign ~from:_lib "http_loop_init_external" ((ptr (ptr modality_event_loop)) @-> (ptr http_loop_hooks) @-> returning c_abstract_http_error_t)

(**  Initialize an event loop context that proxies to an external reactor.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let http_loop_init_external _arg_1 =
  let _out_0 = Ctypes.allocate (ptr modality_event_loop) (from_voidp modality_event_loop null) in
  let _ret = _raw_http_loop_init_external _out_0 _arg_1 in
  (_ret, (!@ _out_0))

(**  Free an event loop context. *)
let http_loop_free = foreign ~from:_lib "http_loop_free" ((ptr modality_event_loop) @-> returning c_abstract_http_error_t)

(**  Run the event loop. Mimics Node's uv_run.   Blocks until no more active handles/timers exist or stop is called. *)
let http_loop_run = foreign ~from:_lib ~release_runtime_lock:true "http_loop_run" ((ptr modality_event_loop) @-> returning c_abstract_http_error_t)

(**  Run a single iteration of the event loop.   Non-blocking by default. Useful for hooking into a framework's idle phase   (e.g. cmp_run_loop). *)
let http_loop_tick = foreign ~from:_lib ~release_runtime_lock:true "http_loop_tick" ((ptr modality_event_loop) @-> returning c_abstract_http_error_t)

(**  Stop the event loop from running further. *)
let http_loop_stop = foreign ~from:_lib "http_loop_stop" ((ptr modality_event_loop) @-> returning c_abstract_http_error_t)

(**  Register a file descriptor/socket for polling. *)
let http_loop_add_fd = foreign ~from:_lib "http_loop_add_fd" ((ptr modality_event_loop) @-> int32_t @-> int32_t @-> http_loop_cb @-> (ptr void) @-> returning c_abstract_http_error_t)

(**  Modify the polled events for a file descriptor. *)
let http_loop_mod_fd = foreign ~from:_lib "http_loop_mod_fd" ((ptr modality_event_loop) @-> int32_t @-> int32_t @-> returning c_abstract_http_error_t)

(**  Remove a file descriptor from polling. *)
let http_loop_remove_fd = foreign ~from:_lib "http_loop_remove_fd" ((ptr modality_event_loop) @-> int32_t @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for http_loop_add_timer. *)
let _raw_http_loop_add_timer = foreign ~from:_lib "http_loop_add_timer" ((ptr modality_event_loop) @-> (ptr void) @-> http_timer_cb @-> (ptr void) @-> (ptr int32_t) @-> returning c_abstract_http_error_t)

(**  Register a timeout using the internal min-heap.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
let http_loop_add_timer _arg_0 _arg_1 _arg_2 _arg_3 =
  let _out_4 = Ctypes.allocate int32_t 0l in
  let _ret = _raw_http_loop_add_timer _arg_0 _arg_1 _arg_2 _arg_3 _out_4 in
  (_ret, (!@ _out_4))

(**  Cancel a timer. *)
let http_loop_cancel_timer = foreign ~from:_lib "http_loop_cancel_timer" ((ptr modality_event_loop) @-> int32_t @-> returning c_abstract_http_error_t)

(**  Signal the event loop to wake up from an external thread.   Used for connecting WinHTTP's asynchronous callbacks. *)
let http_loop_wakeup = foreign ~from:_lib "http_loop_wakeup" ((ptr modality_event_loop) @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for c_abstract_http_get_time_ms. *)
let _raw_c_abstract_http_get_time_ms = foreign ~from:_lib "c_abstract_http_get_time_ms" ((ptr int64_t) @-> returning c_abstract_http_error_t)

(**  Retrieve the current monotonic/wall clock timestamp in milliseconds.
    @param () Unit argument.
    @return Wrapped call result. *)
let c_abstract_http_get_time_ms () =
  let _out_0 = Ctypes.allocate int64_t 0L in
  let _ret = _raw_c_abstract_http_get_time_ms _out_0 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for real_c_abstract_http_get_time_ms. *)
let _raw_real_c_abstract_http_get_time_ms = foreign ~from:_lib "real_c_abstract_http_get_time_ms" ((ptr int64_t) @-> returning c_abstract_http_error_t)

(**  Unmocked implementation of `c_abstract_http_get_time_ms`.
    @param () Unit argument.
    @return Wrapped call result. *)
let real_c_abstract_http_get_time_ms () =
  let _out_0 = Ctypes.allocate int64_t 0L in
  let _ret = _raw_real_c_abstract_http_get_time_ms _out_0 in
  (_ret, (!@ _out_0))

(**  Clear the stop_requested flag on an event loop for test reuse. *)
let abstract_http_event_loop_test_unstop = foreign ~from:_lib "abstract_http_event_loop_test_unstop" ((ptr modality_event_loop) @-> returning c_abstract_http_error_t)

(** Foreign C declaration. *)
type abstract_http_thread_task_cb = (unit ptr -> unit ptr)

(** Ctypes descriptor for abstract_http_thread_task_cb. *)
let abstract_http_thread_task_cb : abstract_http_thread_task_cb typ = (Foreign.funptr ((ptr void) @-> returning (ptr void)))

(** Foreign C declaration. *)
type abstract_http_thread_pool_hooks

(** Ctypes structure descriptor for abstract_http_thread_pool_hooks. *)
let abstract_http_thread_pool_hooks : abstract_http_thread_pool_hooks structure typ = structure "AbstractHttpThreadPoolHooks"

(** Struct field descriptor. *)
let abstract_http_thread_pool_hooks_external_context = field abstract_http_thread_pool_hooks "external_context" (ptr void)

(** < Context passed to hooks *)
let abstract_http_thread_pool_hooks_push = field abstract_http_thread_pool_hooks "push" (Foreign.funptr ((ptr void) @-> abstract_http_thread_task_cb @-> (ptr void) @-> returning c_abstract_http_error_t))

(** Seals the abstract_http_thread_pool_hooks layout. *)
let () = seal abstract_http_thread_pool_hooks

(**  Opaque mutex type. *)
type abstract_http_mutex

(** Ctypes structure descriptor for abstract_http_mutex. *)
let abstract_http_mutex : abstract_http_mutex structure typ = structure "AbstractHttpMutex"

(**  Opaque condition variable type. *)
type abstract_http_cond

(** Ctypes structure descriptor for abstract_http_cond. *)
let abstract_http_cond : abstract_http_cond structure typ = structure "AbstractHttpCond"

(** Raw Ctypes foreign binding for abstract_http_mutex_init. *)
let _raw_abstract_http_mutex_init = foreign ~from:_lib "abstract_http_mutex_init" ((ptr (ptr abstract_http_mutex)) @-> returning c_abstract_http_error_t)

(**  Initialize a mutex.
    @param () Unit argument.
    @return Wrapped call result. *)
let abstract_http_mutex_init () =
  let _out_0 = Ctypes.allocate (ptr abstract_http_mutex) (from_voidp abstract_http_mutex null) in
  let _ret = _raw_abstract_http_mutex_init _out_0 in
  (_ret, (!@ _out_0))

(**  Lock a mutex. *)
let abstract_http_mutex_lock = foreign ~from:_lib "abstract_http_mutex_lock" ((ptr abstract_http_mutex) @-> returning c_abstract_http_error_t)

(**  Unlock a mutex. *)
let abstract_http_mutex_unlock = foreign ~from:_lib "abstract_http_mutex_unlock" ((ptr abstract_http_mutex) @-> returning c_abstract_http_error_t)

(**  Free a mutex wrapper. *)
let abstract_http_mutex_free = foreign ~from:_lib "abstract_http_mutex_free" ((ptr abstract_http_mutex) @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for abstract_http_cond_init. *)
let _raw_abstract_http_cond_init = foreign ~from:_lib "abstract_http_cond_init" ((ptr (ptr abstract_http_cond)) @-> returning c_abstract_http_error_t)

(**  Initialize a condition variable.
    @param () Unit argument.
    @return Wrapped call result. *)
let abstract_http_cond_init () =
  let _out_0 = Ctypes.allocate (ptr abstract_http_cond) (from_voidp abstract_http_cond null) in
  let _ret = _raw_abstract_http_cond_init _out_0 in
  (_ret, (!@ _out_0))

(**  Wait on a condition variable. *)
let abstract_http_cond_wait = foreign ~from:_lib ~release_runtime_lock:true "abstract_http_cond_wait" ((ptr abstract_http_cond) @-> (ptr abstract_http_mutex) @-> returning c_abstract_http_error_t)

(**  Signal a condition variable (wake one). *)
let abstract_http_cond_signal = foreign ~from:_lib "abstract_http_cond_signal" ((ptr abstract_http_cond) @-> returning c_abstract_http_error_t)

(**  Broadcast a condition variable (wake all). *)
let abstract_http_cond_broadcast = foreign ~from:_lib "abstract_http_cond_broadcast" ((ptr abstract_http_cond) @-> returning c_abstract_http_error_t)

(**  Free a condition variable. *)
let abstract_http_cond_free = foreign ~from:_lib "abstract_http_cond_free" ((ptr abstract_http_cond) @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for abstract_http_thread_pool_init. *)
let _raw_abstract_http_thread_pool_init = foreign ~from:_lib "abstract_http_thread_pool_init" ((ptr (ptr abstract_http_thread_pool)) @-> size_t @-> returning c_abstract_http_error_t)

(**  Initialize a thread pool.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let abstract_http_thread_pool_init _arg_1 =
  let _out_0 = Ctypes.allocate (ptr abstract_http_thread_pool) (from_voidp abstract_http_thread_pool null) in
  let _ret = _raw_abstract_http_thread_pool_init _out_0 _arg_1 in
  (_ret, (!@ _out_0))

(** Raw Ctypes foreign binding for abstract_http_thread_pool_init_external. *)
let _raw_abstract_http_thread_pool_init_external = foreign ~from:_lib "abstract_http_thread_pool_init_external" ((ptr (ptr abstract_http_thread_pool)) @-> (ptr abstract_http_thread_pool_hooks) @-> returning c_abstract_http_error_t)

(**  Initialize a thread pool that delegates tasks to an external worker   pool.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let abstract_http_thread_pool_init_external _arg_1 =
  let _out_0 = Ctypes.allocate (ptr abstract_http_thread_pool) (from_voidp abstract_http_thread_pool null) in
  let _ret = _raw_abstract_http_thread_pool_init_external _out_0 _arg_1 in
  (_ret, (!@ _out_0))

(**  Push a task to the thread pool queue. *)
let abstract_http_thread_pool_push = foreign ~from:_lib "abstract_http_thread_pool_push" ((ptr abstract_http_thread_pool) @-> abstract_http_thread_task_cb @-> (ptr void) @-> returning c_abstract_http_error_t)

(**  Destroy the thread pool, waiting for tasks to complete. *)
let abstract_http_thread_pool_free = foreign ~from:_lib "abstract_http_thread_pool_free" ((ptr abstract_http_thread_pool) @-> returning c_abstract_http_error_t)

(**  Opaque structure representing a Thread Local Storage key. *)
type abstract_http_tls_key

(** Ctypes structure descriptor for abstract_http_tls_key. *)
let abstract_http_tls_key : abstract_http_tls_key structure typ = structure "AbstractHttpTlsKey"

(**  Sets a thread-local value for the given key. *)
let abstract_http_tls_set = foreign ~from:_lib "abstract_http_tls_set" ((ptr abstract_http_tls_key) @-> (ptr void) @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for abstract_http_tls_get. *)
let _raw_abstract_http_tls_get = foreign ~from:_lib "abstract_http_tls_get" ((ptr abstract_http_tls_key) @-> (ptr (ptr void)) @-> returning c_abstract_http_error_t)

(**  Gets the thread-local value for the given key.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let abstract_http_tls_get _arg_0 =
  let _out_1 = Ctypes.allocate (ptr void) null in
  let _ret = _raw_abstract_http_tls_get _arg_0 _out_1 in
  (_ret, (!@ _out_1))

(**  Deletes a TLS key. *)
let abstract_http_tls_key_delete = foreign ~from:_lib "abstract_http_tls_key_delete" ((ptr abstract_http_tls_key) @-> returning c_abstract_http_error_t)

(**  Opaque Coroutine state. *)
type abstract_http_coroutine

(** Ctypes structure descriptor for abstract_http_coroutine. *)
let abstract_http_coroutine : abstract_http_coroutine structure typ = structure "AbstractHttpCoroutine"

(** Foreign C declaration. *)
type abstract_http_coroutine_cb = (unit ptr -> unit ptr)

(** Ctypes descriptor for abstract_http_coroutine_cb. *)
let abstract_http_coroutine_cb : abstract_http_coroutine_cb typ = (Foreign.funptr ((ptr void) @-> returning (ptr void)))

(** Foreign C declaration. *)
type abstract_http_coroutine_hooks

(** Ctypes structure descriptor for abstract_http_coroutine_hooks. *)
let abstract_http_coroutine_hooks : abstract_http_coroutine_hooks structure typ = structure "AbstractHttpCoroutineHooks"

(** Struct field descriptor. *)
let abstract_http_coroutine_hooks_init = field abstract_http_coroutine_hooks "init" (Foreign.funptr ((ptr (ptr abstract_http_coroutine)) @-> size_t @-> abstract_http_coroutine_cb @-> (ptr void) @-> returning c_abstract_http_error_t))

(** < Hook for coroutine initialization *)
let abstract_http_coroutine_hooks_free = field abstract_http_coroutine_hooks "free" (Foreign.funptr ((ptr abstract_http_coroutine) @-> returning c_abstract_http_error_t))

(** < Hook for coroutine destruction *)
let abstract_http_coroutine_hooks_resume = field abstract_http_coroutine_hooks "resume" (Foreign.funptr ((ptr abstract_http_coroutine) @-> returning c_abstract_http_error_t))

(** < Hook for resuming execution *)
let abstract_http_coroutine_hooks_yield = field abstract_http_coroutine_hooks "yield" (Foreign.funptr (void @-> returning c_abstract_http_error_t))

(** < Hook for yielding execution *)
let abstract_http_coroutine_hooks_is_done = field abstract_http_coroutine_hooks "is_done" (Foreign.funptr ((ptr abstract_http_coroutine) @-> (ptr int32_t) @-> returning c_abstract_http_error_t))

(** Seals the abstract_http_coroutine_hooks layout. *)
let () = seal abstract_http_coroutine_hooks

(**  Register external coroutine hooks. *)
let abstract_http_coroutine_set_hooks = foreign ~from:_lib "abstract_http_coroutine_set_hooks" ((ptr abstract_http_coroutine_hooks) @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for abstract_http_coroutine_init. *)
let _raw_abstract_http_coroutine_init = foreign ~from:_lib "abstract_http_coroutine_init" ((ptr (ptr abstract_http_coroutine)) @-> size_t @-> abstract_http_coroutine_cb @-> (ptr void) @-> returning c_abstract_http_error_t)

(**  Initialize a new coroutine.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
let abstract_http_coroutine_init _arg_1 _arg_2 _arg_3 =
  let _out_0 = Ctypes.allocate (ptr abstract_http_coroutine) (from_voidp abstract_http_coroutine null) in
  let _ret = _raw_abstract_http_coroutine_init _out_0 _arg_1 _arg_2 _arg_3 in
  (_ret, (!@ _out_0))

(**  Free resources associated with a coroutine.   Must be called after the coroutine finishes. *)
let abstract_http_coroutine_free = foreign ~from:_lib "abstract_http_coroutine_free" ((ptr abstract_http_coroutine) @-> returning c_abstract_http_error_t)

(**  Transfer execution to the coroutine.   The caller will block until the coroutine calls   `abstract_http_coroutine_yield` or finishes. *)
let abstract_http_coroutine_resume = foreign ~from:_lib "abstract_http_coroutine_resume" ((ptr abstract_http_coroutine) @-> returning c_abstract_http_error_t)

(**  Yield execution back to the resumer.   MUST be called from within the currently active coroutine. *)
let abstract_http_coroutine_yield = foreign ~from:_lib "abstract_http_coroutine_yield" (void @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for abstract_http_coroutine_is_done. *)
let _raw_abstract_http_coroutine_is_done = foreign ~from:_lib "abstract_http_coroutine_is_done" ((ptr abstract_http_coroutine) @-> (ptr int32_t) @-> returning c_abstract_http_error_t)

(**  Check if the coroutine has finished executing.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let abstract_http_coroutine_is_done _arg_0 =
  let _out_1 = Ctypes.allocate int32_t 0l in
  let _ret = _raw_abstract_http_coroutine_is_done _arg_0 _out_1 in
  (_ret, (!@ _out_1))

(** Foreign C declaration. *)
module AbstractHttpMessageType = struct
  (** Enumerator constant. *)
  let abstract_http_msg_http_send = 1

  (** Enumerator constant. *)
  let abstract_http_msg_http_response = 2

  (** Enumerator constant. *)
  let abstract_http_msg_shutdown = 3

  (** Enumerator constant. *)
  let abstract_http_msg_custom = 1000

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
  let of_int v =
    if v = abstract_http_msg_http_send then `ABSTRACT_HTTP_MSG_HTTP_SEND
    else if v = abstract_http_msg_http_response then `ABSTRACT_HTTP_MSG_HTTP_RESPONSE
    else if v = abstract_http_msg_shutdown then `ABSTRACT_HTTP_MSG_SHUTDOWN
    else if v = abstract_http_msg_custom then `ABSTRACT_HTTP_MSG_CUSTOM
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `ABSTRACT_HTTP_MSG_HTTP_SEND -> abstract_http_msg_http_send
    | `ABSTRACT_HTTP_MSG_HTTP_RESPONSE -> abstract_http_msg_http_response
    | `ABSTRACT_HTTP_MSG_SHUTDOWN -> abstract_http_msg_shutdown
    | `ABSTRACT_HTTP_MSG_CUSTOM -> abstract_http_msg_custom
    | `Unknown v -> v

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type abstract_http_message_type = AbstractHttpMessageType.t

(** Ctypes view for abstract_http_message_type. *)
let abstract_http_message_type : abstract_http_message_type typ = AbstractHttpMessageType.t_view

(**  Opaque Actor type. *)
type abstract_http_actor

(** Ctypes structure descriptor for abstract_http_actor. *)
let abstract_http_actor : abstract_http_actor structure typ = structure "AbstractHttpActor"

(** Foreign C declaration. *)
type abstract_http_message

(** Ctypes structure descriptor for abstract_http_message. *)
let abstract_http_message : abstract_http_message structure typ = structure "AbstractHttpMessage"

(** Struct field descriptor. *)
let abstract_http_message_type_ = field abstract_http_message "type" int32_t

(** < The message type from AbstractHttpMessageType or custom *)
let abstract_http_message_payload = field abstract_http_message "payload" (ptr void)

(** < Owned by the sender until freed by the receiver *)
let abstract_http_message_sender = field abstract_http_message "sender" (ptr abstract_http_actor)

(** < The actor that sent this message *)
let abstract_http_message_receiver = field abstract_http_message "receiver" (ptr abstract_http_actor)

(** Seals the abstract_http_message layout. *)
let () = seal abstract_http_message

(** Foreign C declaration. *)
type abstract_http_actor_handler_cb = (abstract_http_actor structure ptr -> abstract_http_message structure ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for abstract_http_actor_handler_cb. *)
let abstract_http_actor_handler_cb : abstract_http_actor_handler_cb typ = (Foreign.funptr ((ptr abstract_http_actor) @-> (ptr abstract_http_message) @-> returning c_abstract_http_error_t))

(** Foreign C declaration. *)
type abstract_http_actor_hooks

(** Ctypes structure descriptor for abstract_http_actor_hooks. *)
let abstract_http_actor_hooks : abstract_http_actor_hooks structure typ = structure "AbstractHttpActorHooks"

(** Struct field descriptor. *)
let abstract_http_actor_hooks_bus_init = field abstract_http_actor_hooks "bus_init" (Foreign.funptr ((ptr (ptr abstract_http_message_bus)) @-> returning c_abstract_http_error_t))

(** < Hook for bus initialization *)
let abstract_http_actor_hooks_bus_free = field abstract_http_actor_hooks "bus_free" (Foreign.funptr ((ptr abstract_http_message_bus) @-> returning c_abstract_http_error_t))

(** < Hook for bus destruction *)
let abstract_http_actor_hooks_bus_process = field abstract_http_actor_hooks "bus_process" (Foreign.funptr ((ptr abstract_http_message_bus) @-> (ptr int32_t) @-> returning c_abstract_http_error_t))

(** < Hook to process messages *)
let abstract_http_actor_hooks_actor_spawn = field abstract_http_actor_hooks "actor_spawn" (Foreign.funptr ((ptr abstract_http_message_bus) @-> string @-> abstract_http_actor_handler_cb @-> (ptr void) @-> (ptr (ptr abstract_http_actor)) @-> returning c_abstract_http_error_t))

(** < Hook for spawning actors *)
let abstract_http_actor_hooks_actor_send = field abstract_http_actor_hooks "actor_send" (Foreign.funptr ((ptr abstract_http_message_bus) @-> (ptr abstract_http_message) @-> returning c_abstract_http_error_t))

(** < Hook for sending messages *)
let abstract_http_actor_hooks_actor_get_state = field abstract_http_actor_hooks "actor_get_state" (Foreign.funptr ((ptr abstract_http_actor) @-> (ptr (ptr void)) @-> returning c_abstract_http_error_t))

(** < Hook for retrieving state *)
let abstract_http_actor_hooks_actor_get_name = field abstract_http_actor_hooks "actor_get_name" (Foreign.funptr ((ptr abstract_http_actor) @-> (ptr (ptr char)) @-> returning c_abstract_http_error_t))

(** Seals the abstract_http_actor_hooks layout. *)
let () = seal abstract_http_actor_hooks

(**  Register external actor hooks. *)
let abstract_http_actor_set_hooks = foreign ~from:_lib "abstract_http_actor_set_hooks" ((ptr abstract_http_actor_hooks) @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for abstract_http_message_bus_init. *)
let _raw_abstract_http_message_bus_init = foreign ~from:_lib "abstract_http_message_bus_init" ((ptr (ptr abstract_http_message_bus)) @-> returning c_abstract_http_error_t)

(**  Initialize a new global message bus.
    @param () Unit argument.
    @return Wrapped call result. *)
let abstract_http_message_bus_init () =
  let _out_0 = Ctypes.allocate (ptr abstract_http_message_bus) (from_voidp abstract_http_message_bus null) in
  let _ret = _raw_abstract_http_message_bus_init _out_0 in
  (_ret, (!@ _out_0))

(**  Free a message bus. *)
let abstract_http_message_bus_free = foreign ~from:_lib "abstract_http_message_bus_free" ((ptr abstract_http_message_bus) @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for abstract_http_message_bus_process. *)
let _raw_abstract_http_message_bus_process = foreign ~from:_lib "abstract_http_message_bus_process" ((ptr abstract_http_message_bus) @-> (ptr int32_t) @-> returning c_abstract_http_error_t)

(**  Process all pending messages in the bus queue (run the event loop).   Non-blocking if the queue is empty unless blocked explicitly by the   implementation.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let abstract_http_message_bus_process _arg_0 =
  let _out_1 = Ctypes.allocate int32_t 0l in
  let _ret = _raw_abstract_http_message_bus_process _arg_0 _out_1 in
  (_ret, (!@ _out_1))

(** Raw Ctypes foreign binding for abstract_http_actor_spawn. *)
let _raw_abstract_http_actor_spawn = foreign ~from:_lib "abstract_http_actor_spawn" ((ptr abstract_http_message_bus) @-> string @-> abstract_http_actor_handler_cb @-> (ptr void) @-> (ptr (ptr abstract_http_actor)) @-> returning c_abstract_http_error_t)

(**  Spawn a new Actor and register it to the bus.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
let abstract_http_actor_spawn _arg_0 _arg_1 _arg_2 _arg_3 =
  let _out_4 = Ctypes.allocate (ptr abstract_http_actor) (from_voidp abstract_http_actor null) in
  let _ret = _raw_abstract_http_actor_spawn _arg_0 _arg_1 _arg_2 _arg_3 _out_4 in
  (_ret, (!@ _out_4))

(**  Send a message directly to a target Actor asynchronously. *)
let abstract_http_actor_send = foreign ~from:_lib ~release_runtime_lock:true "abstract_http_actor_send" ((ptr abstract_http_message_bus) @-> (ptr abstract_http_message) @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for abstract_http_actor_get_state. *)
let _raw_abstract_http_actor_get_state = foreign ~from:_lib "abstract_http_actor_get_state" ((ptr abstract_http_actor) @-> (ptr (ptr void)) @-> returning c_abstract_http_error_t)

(**  Retrieve the state of an actor.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let abstract_http_actor_get_state _arg_0 =
  let _out_1 = Ctypes.allocate (ptr void) null in
  let _ret = _raw_abstract_http_actor_get_state _arg_0 _out_1 in
  (_ret, (!@ _out_1))

(** Raw Ctypes foreign binding for abstract_http_actor_get_name. *)
let _raw_abstract_http_actor_get_name = foreign ~from:_lib "abstract_http_actor_get_name" ((ptr abstract_http_actor) @-> (ptr (ptr char)) @-> returning c_abstract_http_error_t)

(**  Retrieve the name of an actor.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let abstract_http_actor_get_name _arg_0 =
  let _out_1 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_abstract_http_actor_get_name _arg_0 _out_1 in
  (_ret, (!@ _out_1))

(** Foreign C declaration. *)
type abstract_http_ipc_pipe

(** Ctypes structure descriptor for abstract_http_ipc_pipe. *)
let abstract_http_ipc_pipe : abstract_http_ipc_pipe structure typ = structure "AbstractHttpIpcPipe"

(** Struct field descriptor. *)
let abstract_http_ipc_pipe_read_handle = field abstract_http_ipc_pipe "read_handle" (ptr void)

(** < Platform-specific read handle (e.g. fd or HANDLE) *)
let abstract_http_ipc_pipe_write_handle = field abstract_http_ipc_pipe "write_handle" (ptr void)

(** Seals the abstract_http_ipc_pipe layout. *)
let () = seal abstract_http_ipc_pipe

(**  Opaque process handle. *)
type abstract_http_process

(** Ctypes structure descriptor for abstract_http_process. *)
let abstract_http_process : abstract_http_process structure typ = structure "AbstractHttpProcess"

(** Foreign C declaration. *)
type abstract_http_process_hooks

(** Ctypes structure descriptor for abstract_http_process_hooks. *)
let abstract_http_process_hooks : abstract_http_process_hooks structure typ = structure "AbstractHttpProcessHooks"

(**  Hook for spawning a process *)
let abstract_http_process_hooks_spawn = field abstract_http_process_hooks "spawn" (Foreign.funptr ((ptr (ptr abstract_http_process)) @-> (ptr abstract_http_ipc_pipe) @-> (ptr abstract_http_ipc_pipe) @-> returning (ptr void)))

(**  Hook for waiting and freeing a process *)
let abstract_http_process_hooks_wait_and_free = field abstract_http_process_hooks "wait_and_free" (Foreign.funptr ((ptr abstract_http_process) @-> (ptr int32_t) @-> returning (ptr void)))

(**  Hook for IPC write *)
let abstract_http_process_hooks_ipc_write = field abstract_http_process_hooks "ipc_write" (Foreign.funptr ((ptr void) @-> (ptr void) @-> size_t @-> returning c_abstract_http_error_t))

(**  Hook for IPC read *)
let abstract_http_process_hooks_ipc_read = field abstract_http_process_hooks "ipc_read" (Foreign.funptr ((ptr void) @-> (ptr void) @-> size_t @-> returning c_abstract_http_error_t))

(** Seals the abstract_http_process_hooks layout. *)
let () = seal abstract_http_process_hooks

(**  Register external process hooks. *)
let abstract_http_process_set_hooks = foreign ~from:_lib "abstract_http_process_set_hooks" ((ptr abstract_http_process_hooks) @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for abstract_http_ipc_pipe_init. *)
let _raw_abstract_http_ipc_pipe_init = foreign ~from:_lib "abstract_http_ipc_pipe_init" ((ptr abstract_http_ipc_pipe) @-> returning c_abstract_http_error_t)

(**  Initialize an IPC pipe pair.
    @param () Unit argument.
    @return Wrapped call result. *)
let abstract_http_ipc_pipe_init () =
  let _out_0 = Ctypes.allocate abstract_http_ipc_pipe (make abstract_http_ipc_pipe) in
  let _ret = _raw_abstract_http_ipc_pipe_init _out_0 in
  (_ret, (!@ _out_0))

(**  Close an IPC pipe. *)
let abstract_http_ipc_pipe_free = foreign ~from:_lib "abstract_http_ipc_pipe_free" ((ptr abstract_http_ipc_pipe) @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for abstract_http_process_spawn. *)
let _raw_abstract_http_process_spawn = foreign ~from:_lib ~release_runtime_lock:true "abstract_http_process_spawn" ((ptr (ptr abstract_http_process)) @-> (ptr abstract_http_ipc_pipe) @-> (ptr abstract_http_ipc_pipe) @-> returning c_abstract_http_error_t)

(**  Spawn a child process.   The child process will execute the current executable but with a specific   internal argument flag that routes it to the worker main.
    @param () Unit argument.
    @return Wrapped call result. *)
let abstract_http_process_spawn () =
  let _out_0 = Ctypes.allocate (ptr abstract_http_process) (from_voidp abstract_http_process null) in
  let _out_1 = Ctypes.allocate abstract_http_ipc_pipe (make abstract_http_ipc_pipe) in
  let _out_2 = Ctypes.allocate abstract_http_ipc_pipe (make abstract_http_ipc_pipe) in
  let _ret = _raw_abstract_http_process_spawn _out_0 _out_1 _out_2 in
  (_ret, (!@ _out_0), (!@ _out_1), (!@ _out_2))

(** Raw Ctypes foreign binding for abstract_http_process_wait_and_free. *)
let _raw_abstract_http_process_wait_and_free = foreign ~from:_lib ~release_runtime_lock:true "abstract_http_process_wait_and_free" ((ptr abstract_http_process) @-> (ptr int32_t) @-> returning c_abstract_http_error_t)

(**  Wait for a process to exit and free its handle.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let abstract_http_process_wait_and_free _arg_0 =
  let _out_1 = Ctypes.allocate int32_t 0l in
  let _ret = _raw_abstract_http_process_wait_and_free _arg_0 _out_1 in
  (_ret, (!@ _out_1))

(** Raw Ctypes foreign binding for abstract_http_ipc_serialize_request. *)
let _raw_abstract_http_ipc_serialize_request = foreign ~from:_lib "abstract_http_ipc_serialize_request" ((ptr http_request) @-> (ptr (ptr char)) @-> (ptr size_t) @-> returning c_abstract_http_error_t)

(**  Serialize an HttpRequest into a buffer.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let abstract_http_ipc_serialize_request _arg_0 =
  let _out_1 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _out_2 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _ret = _raw_abstract_http_ipc_serialize_request _arg_0 _out_1 _out_2 in
  (_ret, (!@ _out_1), (!@ _out_2))

(** Raw Ctypes foreign binding for abstract_http_ipc_deserialize_request. *)
let _raw_abstract_http_ipc_deserialize_request = foreign ~from:_lib "abstract_http_ipc_deserialize_request" (string @-> size_t @-> (ptr http_request) @-> returning c_abstract_http_error_t)

(**  Deserialize a buffer into an HttpRequest.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let abstract_http_ipc_deserialize_request _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate http_request (make http_request) in
  let _ret = _raw_abstract_http_ipc_deserialize_request _arg_0 _arg_1 _out_2 in
  (_ret, (!@ _out_2))

(** Raw Ctypes foreign binding for abstract_http_ipc_serialize_response. *)
let _raw_abstract_http_ipc_serialize_response = foreign ~from:_lib "abstract_http_ipc_serialize_response" ((ptr http_response) @-> (ptr (ptr char)) @-> (ptr size_t) @-> returning c_abstract_http_error_t)

(**  Serialize an HttpResponse into a buffer.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let abstract_http_ipc_serialize_response _arg_0 =
  let _out_1 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _out_2 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _ret = _raw_abstract_http_ipc_serialize_response _arg_0 _out_1 _out_2 in
  (_ret, (!@ _out_1), (!@ _out_2))

(** Raw Ctypes foreign binding for abstract_http_ipc_deserialize_response. *)
let _raw_abstract_http_ipc_deserialize_response = foreign ~from:_lib "abstract_http_ipc_deserialize_response" (string @-> size_t @-> (ptr http_response) @-> returning c_abstract_http_error_t)

(**  Deserialize a buffer into an HttpResponse.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let abstract_http_ipc_deserialize_response _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate http_response (make http_response) in
  let _ret = _raw_abstract_http_ipc_deserialize_response _arg_0 _arg_1 _out_2 in
  (_ret, (!@ _out_2))

(**  Write data to an IPC pipe endpoint securely. *)
let abstract_http_ipc_write = foreign ~from:_lib ~release_runtime_lock:true "abstract_http_ipc_write" ((ptr void) @-> (ptr void) @-> size_t @-> returning c_abstract_http_error_t)

(**  Read data from an IPC pipe endpoint securely. *)
let abstract_http_ipc_read = foreign ~from:_lib ~release_runtime_lock:true "abstract_http_ipc_read" ((ptr void) @-> (ptr void) @-> size_t @-> returning c_abstract_http_error_t)

(**  Initialize the global transport layer. *)
let transport_global_init = foreign ~from:_lib "transport_global_init" (void @-> returning c_abstract_http_error_t)

(**  Clean up the global transport layer. *)
let transport_global_cleanup = foreign ~from:_lib "transport_global_cleanup" (void @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for transport_factory_init_client. *)
let _raw_transport_factory_init_client = foreign ~from:_lib "transport_factory_init_client" ((ptr http_client) @-> returning c_abstract_http_error_t)

(**  Initialize a new HTTP client transport.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let transport_factory_init_client _arg_0 =
  let _out_0 = Ctypes.allocate http_client _arg_0 in
  let _ret = _raw_transport_factory_init_client _out_0 in
  (_ret, (!@ _out_0))

(**  Clean up an HTTP client transport. *)
let transport_factory_cleanup_client = foreign ~from:_lib "transport_factory_cleanup_client" ((ptr http_client) @-> returning c_abstract_http_error_t)

(** Foreign C declaration. *)
type http_raw_tls_hooks

(** Ctypes structure descriptor for http_raw_tls_hooks. *)
let http_raw_tls_hooks : http_raw_tls_hooks structure typ = structure "HttpRawTlsHooks"

(**  Opaque provider context passed to `open` *)
let http_raw_tls_hooks_provider_data = field http_raw_tls_hooks "provider_data" (ptr void)

(**  Allocate and attach a TLS session to connected `sock_fd` *)
let http_raw_tls_hooks_open_ = field http_raw_tls_hooks "open" (Foreign.funptr ((ptr void) @-> int32_t @-> string @-> (ptr http_config) @-> (ptr (ptr void)) @-> returning c_abstract_http_error_t))

(**  Drive TLS client handshake (` out_want`: 0=done, 1=read, 2=write) *)
let http_raw_tls_hooks_handshake = field http_raw_tls_hooks "handshake" (Foreign.funptr ((ptr void) @-> (ptr int32_t) @-> returning c_abstract_http_error_t))

(**  Read decrypted bytes (` out_want`: 0=ok/eof, 1=read, 2=write) *)
let http_raw_tls_hooks_read = field http_raw_tls_hooks "read" (Foreign.funptr ((ptr void) @-> (ptr void) @-> size_t @-> (ptr size_t) @-> (ptr int32_t) @-> returning c_abstract_http_error_t))

(**  Write plaintext bytes (` out_want`: 0=ok, 1=read, 2=write) *)
let http_raw_tls_hooks_write = field http_raw_tls_hooks "write" (Foreign.funptr ((ptr void) @-> (ptr void) @-> size_t @-> (ptr size_t) @-> (ptr int32_t) @-> returning c_abstract_http_error_t))

(**  Shut down and free a TLS session *)
let http_raw_tls_hooks_close = field http_raw_tls_hooks "close" (Foreign.funptr ((ptr void) @-> returning c_abstract_http_error_t))

(** Seals the http_raw_tls_hooks layout. *)
let () = seal http_raw_tls_hooks

(**  Initialize the global raw socket environment. *)
let http_raw_global_init = foreign ~from:_lib "http_raw_global_init" (void @-> returning c_abstract_http_error_t)

(**  Cleanup the global raw socket environment. *)
let http_raw_global_cleanup = foreign ~from:_lib "http_raw_global_cleanup" (void @-> returning c_abstract_http_error_t)

(**  Initialize a new raw socket transport context. *)
let http_raw_context_init = foreign ~from:_lib "http_raw_context_init" ((ptr (ptr http_transport_context)) @-> returning c_abstract_http_error_t)

(**  Free a raw socket transport context. *)
let http_raw_context_free = foreign ~from:_lib "http_raw_context_free" ((ptr http_transport_context) @-> returning c_abstract_http_error_t)

(**  Apply configuration to a raw socket transport context. *)
let http_raw_config_apply = foreign ~from:_lib "http_raw_config_apply" ((ptr http_transport_context) @-> (ptr http_config) @-> returning c_abstract_http_error_t)

(**  Register or clear custom TLS hooks on a raw socket transport context. *)
let http_raw_set_tls_hooks = foreign ~from:_lib "http_raw_set_tls_hooks" ((ptr http_transport_context) @-> (ptr http_raw_tls_hooks) @-> returning c_abstract_http_error_t)

(**  Send an HTTP request synchronously using raw sockets. *)
let http_raw_send = foreign ~from:_lib ~release_runtime_lock:true "http_raw_send" ((ptr http_transport_context) @-> (ptr http_request) @-> (ptr (ptr http_response)) @-> returning c_abstract_http_error_t)

(**  Send multiple HTTP requests asynchronously using raw sockets. *)
let http_raw_send_multi = foreign ~from:_lib ~release_runtime_lock:true "http_raw_send_multi" ((ptr http_transport_context) @-> (ptr modality_event_loop) @-> (ptr http_multi_request) @-> (ptr (ptr http_future)) @-> returning c_abstract_http_error_t)

(** Foreign C declaration. *)
module C_abstract_http_ws_opcode = struct
  (** Enumerator constant. *)
  let c_abstract_http_ws_opcode_continuation = 0

  (** Enumerator constant. *)
  let c_abstract_http_ws_opcode_text = 1

  (** Enumerator constant. *)
  let c_abstract_http_ws_opcode_binary = 2

  (** Enumerator constant. *)
  let c_abstract_http_ws_opcode_close = 8

  (** Enumerator constant. *)
  let c_abstract_http_ws_opcode_ping = 9

  (** Enumerator constant. *)
  let c_abstract_http_ws_opcode_pong = 10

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
  let of_int v =
    if v = c_abstract_http_ws_opcode_continuation then `C_ABSTRACT_HTTP_WS_OPCODE_CONTINUATION
    else if v = c_abstract_http_ws_opcode_text then `C_ABSTRACT_HTTP_WS_OPCODE_TEXT
    else if v = c_abstract_http_ws_opcode_binary then `C_ABSTRACT_HTTP_WS_OPCODE_BINARY
    else if v = c_abstract_http_ws_opcode_close then `C_ABSTRACT_HTTP_WS_OPCODE_CLOSE
    else if v = c_abstract_http_ws_opcode_ping then `C_ABSTRACT_HTTP_WS_OPCODE_PING
    else if v = c_abstract_http_ws_opcode_pong then `C_ABSTRACT_HTTP_WS_OPCODE_PONG
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `C_ABSTRACT_HTTP_WS_OPCODE_CONTINUATION -> c_abstract_http_ws_opcode_continuation
    | `C_ABSTRACT_HTTP_WS_OPCODE_TEXT -> c_abstract_http_ws_opcode_text
    | `C_ABSTRACT_HTTP_WS_OPCODE_BINARY -> c_abstract_http_ws_opcode_binary
    | `C_ABSTRACT_HTTP_WS_OPCODE_CLOSE -> c_abstract_http_ws_opcode_close
    | `C_ABSTRACT_HTTP_WS_OPCODE_PING -> c_abstract_http_ws_opcode_ping
    | `C_ABSTRACT_HTTP_WS_OPCODE_PONG -> c_abstract_http_ws_opcode_pong
    | `Unknown v -> v

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type c_abstract_http_ws_opcode = C_abstract_http_ws_opcode.t

(** Ctypes view for c_abstract_http_ws_opcode. *)
let c_abstract_http_ws_opcode : c_abstract_http_ws_opcode typ = C_abstract_http_ws_opcode.t_view

(** Foreign C declaration. *)
module C_abstract_http_ws_state = struct
  (** Enumerator constant. *)
  let c_abstract_http_ws_state_connecting = 0

  (** Enumerator constant. *)
  let c_abstract_http_ws_state_open = 1

  (** Enumerator constant. *)
  let c_abstract_http_ws_state_closing = 2

  (** Enumerator constant. *)
  let c_abstract_http_ws_state_closed = 3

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
  let of_int v =
    if v = c_abstract_http_ws_state_connecting then `C_ABSTRACT_HTTP_WS_STATE_CONNECTING
    else if v = c_abstract_http_ws_state_open then `C_ABSTRACT_HTTP_WS_STATE_OPEN
    else if v = c_abstract_http_ws_state_closing then `C_ABSTRACT_HTTP_WS_STATE_CLOSING
    else if v = c_abstract_http_ws_state_closed then `C_ABSTRACT_HTTP_WS_STATE_CLOSED
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `C_ABSTRACT_HTTP_WS_STATE_CONNECTING -> c_abstract_http_ws_state_connecting
    | `C_ABSTRACT_HTTP_WS_STATE_OPEN -> c_abstract_http_ws_state_open
    | `C_ABSTRACT_HTTP_WS_STATE_CLOSING -> c_abstract_http_ws_state_closing
    | `C_ABSTRACT_HTTP_WS_STATE_CLOSED -> c_abstract_http_ws_state_closed
    | `Unknown v -> v

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type c_abstract_http_ws_state = C_abstract_http_ws_state.t

(** Ctypes view for c_abstract_http_ws_state. *)
let c_abstract_http_ws_state : c_abstract_http_ws_state typ = C_abstract_http_ws_state.t_view

(** Foreign C declaration. *)
type c_abstract_http_ws_event

(** Ctypes structure descriptor for c_abstract_http_ws_event. *)
let c_abstract_http_ws_event : c_abstract_http_ws_event structure typ = structure "c_abstract_http_ws_event"

(** Struct field descriptor. *)
let c_abstract_http_ws_event_opcode = field c_abstract_http_ws_event "opcode" c_abstract_http_ws_opcode

(** < Frame opcode *)
let c_abstract_http_ws_event_payload = field c_abstract_http_ws_event "payload" string

(** < Pointer to payload data *)
let c_abstract_http_ws_event_payload_len = field c_abstract_http_ws_event "payload_len" size_t

(** < Length of payload data *)
let c_abstract_http_ws_event_is_fin = field c_abstract_http_ws_event "is_fin" int32_t

(** Seals the c_abstract_http_ws_event layout. *)
let () = seal c_abstract_http_ws_event

(** Foreign C declaration. *)
type c_abstract_http_ws_config

(** Ctypes structure descriptor for c_abstract_http_ws_config. *)
let c_abstract_http_ws_config : c_abstract_http_ws_config structure typ = structure "c_abstract_http_ws_config"

(** Struct field descriptor. *)
let c_abstract_http_ws_config_custom_headers = field c_abstract_http_ws_config "custom_headers" (ptr (ptr char))

(** < Null-terminated array of custom headers *)
let c_abstract_http_ws_config_subprotocols = field c_abstract_http_ws_config "subprotocols" string

(** < Comma-separated list of subprotocols *)
let c_abstract_http_ws_config_masking_preference = field c_abstract_http_ws_config "masking_preference" int32_t

(** Seals the c_abstract_http_ws_config layout. *)
let () = seal c_abstract_http_ws_config

(** Foreign C declaration. *)
type c_abstract_http_ws_on_message = (c_abstract_http_ws_event structure ptr -> unit ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for c_abstract_http_ws_on_message. *)
let c_abstract_http_ws_on_message : c_abstract_http_ws_on_message typ = (Foreign.funptr ((ptr c_abstract_http_ws_event) @-> (ptr void) @-> returning c_abstract_http_error_t))

(** Foreign C declaration. *)
type c_abstract_http_ws_on_error = (int32 -> unit ptr -> unit ptr)

(** Ctypes descriptor for c_abstract_http_ws_on_error. *)
let c_abstract_http_ws_on_error : c_abstract_http_ws_on_error typ = (Foreign.funptr (int32_t @-> (ptr void) @-> returning (ptr void)))

(** Foreign C declaration. *)
type c_abstract_http_ws_on_close = (int32 -> unit ptr -> unit ptr)

(** Ctypes descriptor for c_abstract_http_ws_on_close. *)
let c_abstract_http_ws_on_close : c_abstract_http_ws_on_close typ = (Foreign.funptr (int32_t @-> (ptr void) @-> returning (ptr void)))

(**  Initialize a WebSocket request. *)
let c_abstract_http_ws_init = foreign ~from:_lib "c_abstract_http_ws_init" ((ptr http_request) @-> (ptr c_abstract_http_ws_config) @-> returning c_abstract_http_error_t)

(**  Run a blocking loop to read WebSocket frames for the given connection. *)
let c_abstract_http_ws_sync_read_loop = foreign ~from:_lib ~release_runtime_lock:true "c_abstract_http_ws_sync_read_loop" ((ptr http_client) @-> (ptr http_request) @-> c_abstract_http_ws_on_message @-> c_abstract_http_ws_on_error @-> c_abstract_http_ws_on_close @-> (ptr void) @-> (ptr int32_t) @-> returning c_abstract_http_error_t)

(**  Perform an HTTP/1.1 `101 Switching Protocols` WebSocket handshake,   detach persistent ownership of the upgraded non-blocking socket, and   register full-duplex frame read/write handlers on `client->loop`. *)
let c_abstract_http_ws_async_connect = foreign ~from:_lib ~release_runtime_lock:true "c_abstract_http_ws_async_connect" ((ptr http_client) @-> (ptr http_request) @-> c_abstract_http_ws_on_message @-> c_abstract_http_ws_on_error @-> c_abstract_http_ws_on_close @-> (ptr void) @-> returning c_abstract_http_error_t)

(**  Register a WebSocket connection with the underlying transport's   asynchronous event loop (or thread pool fallback). *)
let c_abstract_http_ws_async_register = foreign ~from:_lib "c_abstract_http_ws_async_register" ((ptr http_client) @-> (ptr http_request) @-> c_abstract_http_ws_on_message @-> c_abstract_http_ws_on_error @-> c_abstract_http_ws_on_close @-> (ptr void) @-> returning c_abstract_http_error_t)

(**  Queue a WebSocket frame to be sent asynchronously or from a thread   pool. *)
let c_abstract_http_ws_send_async = foreign ~from:_lib ~release_runtime_lock:true "c_abstract_http_ws_send_async" ((ptr http_request) @-> c_abstract_http_ws_opcode @-> string @-> size_t @-> returning c_abstract_http_error_t)

(**  Send a WebSocket frame. *)
let c_abstract_http_ws_send = foreign ~from:_lib ~release_runtime_lock:true "c_abstract_http_ws_send" ((ptr http_request) @-> c_abstract_http_ws_opcode @-> string @-> size_t @-> returning c_abstract_http_error_t)

(**  Close a WebSocket connection. *)
let c_abstract_http_ws_close = foreign ~from:_lib "c_abstract_http_ws_close" ((ptr http_request) @-> int32_t @-> returning c_abstract_http_error_t)

(**  Register or clear custom TLS hooks on a WebSocket request for `wss://`   connections.    When (@)p hooks is NULL, `wss://` connections fall back to the library's   default TLS provider (`c_abstract_http_get_default_tls_hooks`). *)
let c_abstract_http_ws_set_tls_hooks = foreign ~from:_lib "c_abstract_http_ws_set_tls_hooks" ((ptr http_request) @-> (ptr http_raw_tls_hooks) @-> returning c_abstract_http_error_t)

(**  Free WebSocket stream resources attached to an HTTP request. *)
let c_abstract_http_ws_free = foreign ~from:_lib "c_abstract_http_ws_free" ((ptr http_request) @-> returning c_abstract_http_error_t)

(** Foreign C declaration. *)
let snprintf = 0

(** Foreign C declaration. *)
let size_t_fmt = "Iu"

(** Foreign C declaration. *)
module C_abstract_http_sse_state = struct
  (** Enumerator constant. *)
  let c_abstract_http_sse_state_connecting = 0

  (** Enumerator constant. *)
  let c_abstract_http_sse_state_connected = 1

  (** Enumerator constant. *)
  let c_abstract_http_sse_state_reconnecting = 2

  (** Enumerator constant. *)
  let c_abstract_http_sse_state_closed = 3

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
  let of_int v =
    if v = c_abstract_http_sse_state_connecting then `C_ABSTRACT_HTTP_SSE_STATE_CONNECTING
    else if v = c_abstract_http_sse_state_connected then `C_ABSTRACT_HTTP_SSE_STATE_CONNECTED
    else if v = c_abstract_http_sse_state_reconnecting then `C_ABSTRACT_HTTP_SSE_STATE_RECONNECTING
    else if v = c_abstract_http_sse_state_closed then `C_ABSTRACT_HTTP_SSE_STATE_CLOSED
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `C_ABSTRACT_HTTP_SSE_STATE_CONNECTING -> c_abstract_http_sse_state_connecting
    | `C_ABSTRACT_HTTP_SSE_STATE_CONNECTED -> c_abstract_http_sse_state_connected
    | `C_ABSTRACT_HTTP_SSE_STATE_RECONNECTING -> c_abstract_http_sse_state_reconnecting
    | `C_ABSTRACT_HTTP_SSE_STATE_CLOSED -> c_abstract_http_sse_state_closed
    | `Unknown v -> v

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type c_abstract_http_sse_state = C_abstract_http_sse_state.t

(** Ctypes view for c_abstract_http_sse_state. *)
let c_abstract_http_sse_state : c_abstract_http_sse_state typ = C_abstract_http_sse_state.t_view

(** Foreign C declaration. *)
type c_abstract_http_sse_event

(** Ctypes structure descriptor for c_abstract_http_sse_event. *)
let c_abstract_http_sse_event : c_abstract_http_sse_event structure typ = structure "c_abstract_http_sse_event"

(** Struct field descriptor. *)
let c_abstract_http_sse_event_id = field c_abstract_http_sse_event "id" string

(** < Event ID, or NULL if none *)
let c_abstract_http_sse_event_event = field c_abstract_http_sse_event "event" string

(** < Event type (e.g., "message") *)
let c_abstract_http_sse_event_data = field c_abstract_http_sse_event "data" string

(** < Event data payload *)
let c_abstract_http_sse_event_data_len = field c_abstract_http_sse_event "data_len" size_t

(** Seals the c_abstract_http_sse_event layout. *)
let () = seal c_abstract_http_sse_event

(** Foreign C declaration. *)
type c_abstract_http_sse_config

(** Ctypes structure descriptor for c_abstract_http_sse_config. *)
let c_abstract_http_sse_config : c_abstract_http_sse_config structure typ = structure "c_abstract_http_sse_config"

(** Struct field descriptor. *)
let c_abstract_http_sse_config_last_event_id = field c_abstract_http_sse_config "last_event_id" string

(** < Optional Last-Event-ID for resuming streams *)
let c_abstract_http_sse_config_retry_timeout_ms = field c_abstract_http_sse_config "retry_timeout_ms" int32_t

(** Seals the c_abstract_http_sse_config layout. *)
let () = seal c_abstract_http_sse_config

(** Foreign C declaration. *)
type c_abstract_http_sse_on_event = (c_abstract_http_sse_event structure ptr -> unit ptr -> c_abstract_http_error_t)

(** Ctypes descriptor for c_abstract_http_sse_on_event. *)
let c_abstract_http_sse_on_event : c_abstract_http_sse_on_event typ = (Foreign.funptr ((ptr c_abstract_http_sse_event) @-> (ptr void) @-> returning c_abstract_http_error_t))

(** Foreign C declaration. *)
type c_abstract_http_sse_on_error = (int32 -> unit ptr -> unit ptr)

(** Ctypes descriptor for c_abstract_http_sse_on_error. *)
let c_abstract_http_sse_on_error : c_abstract_http_sse_on_error typ = (Foreign.funptr (int32_t @-> (ptr void) @-> returning (ptr void)))

(** Foreign C declaration. *)
type c_abstract_http_sse_on_close = (unit ptr -> unit ptr)

(** Ctypes descriptor for c_abstract_http_sse_on_close. *)
let c_abstract_http_sse_on_close : c_abstract_http_sse_on_close typ = (Foreign.funptr ((ptr void) @-> returning (ptr void)))

(**  Initialize an SSE stream request. *)
let c_abstract_http_sse_init = foreign ~from:_lib "c_abstract_http_sse_init" ((ptr http_request) @-> (ptr c_abstract_http_sse_config) @-> returning c_abstract_http_error_t)

(**  Run a blocking loop to read SSE events for the given connection. *)
let c_abstract_http_sse_sync_read_loop = foreign ~from:_lib ~release_runtime_lock:true "c_abstract_http_sse_sync_read_loop" ((ptr http_client) @-> (ptr http_request) @-> c_abstract_http_sse_on_event @-> c_abstract_http_sse_on_error @-> c_abstract_http_sse_on_close @-> (ptr void) @-> (ptr int32_t) @-> returning c_abstract_http_error_t)

(**  Register an SSE connection with the underlying transport's   asynchronous event loop. *)
let c_abstract_http_sse_async_register = foreign ~from:_lib "c_abstract_http_sse_async_register" ((ptr http_client) @-> (ptr http_request) @-> c_abstract_http_sse_on_event @-> c_abstract_http_sse_on_error @-> c_abstract_http_sse_on_close @-> (ptr void) @-> returning c_abstract_http_error_t)

(**  Clean up internal SSE resources attached to an HttpRequest. *)
let c_abstract_http_sse_free = foreign ~from:_lib "c_abstract_http_sse_free" ((ptr http_request) @-> returning c_abstract_http_error_t)

(**  Initialize global Apple networking environment. *)
let http_apple_global_init = foreign ~from:_lib "http_apple_global_init" (void @-> returning c_abstract_http_error_t)

(**  Cleanup global Apple networking environment. *)
let http_apple_global_cleanup = foreign ~from:_lib "http_apple_global_cleanup" (void @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for http_apple_context_init. *)
let _raw_http_apple_context_init = foreign ~from:_lib "http_apple_context_init" ((ptr (ptr http_transport_context)) @-> returning c_abstract_http_error_t)

(**  Create a new Apple-backed transport context.
    @param () Unit argument.
    @return Wrapped call result. *)
let http_apple_context_init () =
  let _out_0 = Ctypes.allocate (ptr http_transport_context) (from_voidp http_transport_context null) in
  let _ret = _raw_http_apple_context_init _out_0 in
  (_ret, (!@ _out_0))

(**  Free the transport context. *)
let http_apple_context_free = foreign ~from:_lib "http_apple_context_free" ((ptr http_transport_context) @-> returning c_abstract_http_error_t)

(**  Apply configuration settings to the Apple session. *)
let http_apple_config_apply = foreign ~from:_lib "http_apple_config_apply" ((ptr http_transport_context) @-> (ptr http_config) @-> returning c_abstract_http_error_t)

(**  Select between the modern NSURLSession C-bridge and legacy CFStream.    When compiled with `MACOSX_DEPLOYMENT_TARGET >= 10.11`, deprecated   `CFReadStreamCreateForHTTPRequest` APIs are omitted at compile time and   attempting to disable `NSURLSession` returns `C_ABSTRACT_HTTP_ERR_NOTSUP`. *)
let http_apple_set_use_nsurlsession = foreign ~from:_lib "http_apple_set_use_nsurlsession" ((ptr http_transport_context) @-> int32_t @-> returning c_abstract_http_error_t)

(** Raw Ctypes foreign binding for http_apple_send. *)
let _raw_http_apple_send = foreign ~from:_lib ~release_runtime_lock:true "http_apple_send" ((ptr http_transport_context) @-> (ptr http_request) @-> (ptr (ptr http_response)) @-> returning c_abstract_http_error_t)

(**  The send implementation for Apple.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let http_apple_send _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr http_response) (from_voidp http_response null) in
  let _ret = _raw_http_apple_send _arg_0 _arg_1 _out_2 in
  (_ret, (!@ _out_2))

(** Raw Ctypes foreign binding for http_apple_send_multi. *)
let _raw_http_apple_send_multi = foreign ~from:_lib ~release_runtime_lock:true "http_apple_send_multi" ((ptr http_transport_context) @-> (ptr modality_event_loop) @-> (ptr http_multi_request) @-> (ptr (ptr http_future)) @-> returning c_abstract_http_error_t)

(**  The send_multi implementation for Apple.   Matches `http_send_multi_fn` signature.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let http_apple_send_multi _arg_0 _arg_1 _arg_2 =
  let _out_3 = Ctypes.allocate (ptr http_future) (from_voidp http_future null) in
  let _ret = _raw_http_apple_send_multi _arg_0 _arg_1 _arg_2 _out_3 in
  (_ret, (!@ _out_3))

(** Lifts a Ctypes [c_abstract_http_error_t] status value into the unified
    [Ocaml_abstract_http.Error.t] result algebra.
    @param detail Optional diagnostic context string.
    @param operation Name of the C function returning [rc].
    @param rc Decoded Ctypes [c_abstract_http_error_t] status variant.
    @return [Ok ()] when [`C_abstract_http_success], or [Error err] mapped to host OS `errno`. *)
let check_rc ?detail ~operation rc =
  Ocaml_abstract_http.Error.check_c_rc ?detail ~operation
    (C_abstract_http_error.to_int rc)
