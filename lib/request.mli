(** Outgoing HTTP request builder, binary body & multipart attachment,
    streaming callbacks, and cooperative cancellation over [struct HttpRequest]. *)

(** Abstract handle to a C [HttpRequest] structure. *)
type t

(** Allocates and configures an [HttpRequest] targeting [url].
    @param method_ Optional HTTP verb (defaults to [Types.Method.Get]).
    @param headers Optional [(Header_name.t * string)] header list.
    @param body Optional binary-safe [Payload.t] body.
    @param url Destination absolute or relative URL string.
    @return [Ok request] or [Error err]. *)
val create :
  ?method_:Types.Method.t ->
  ?headers:(Types.Header_name.t * string) list ->
  ?body:Payload.t ->
  string ->
  (t, Error.t) result

(** Idempotently closes and releases [req] (including any attached WebSocket,
    SSE, or callback roots).
    @param req Request handle to close.
    @return [Ok ()] or [Error err]. *)
val close : t -> (unit, Error.t) result

(** Checks whether [req] has been closed.
    @param req Request handle to inspect.
    @return [true] when closed. *)
val is_closed : t -> bool

(** Bracketed helper creating a [Request.t], running [f], and closing
    unconditionally.
    @param method_ Optional HTTP verb.
    @param headers Optional initial headers.
    @param body Optional initial payload.
    @param url Target URL string.
    @param f Computation receiving the open [Request.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
val with_request :
  ?method_:Types.Method.t ->
  ?headers:(Types.Header_name.t * string) list ->
  ?body:Payload.t ->
  string ->
  (t -> ('a, Error.t) result) ->
  ('a, Error.t) result

(** Replaces the destination URL on [req].
    @param url Destination URL string (NUL-free).
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val set_url : string -> t -> (unit, Error.t) result

(** Reads the destination URL configured on [req].
    @param req Request handle to inspect.
    @return [Ok (Some url)], [Ok None], or [Error Closed_handle]. *)
val url : t -> (string option, Error.t) result

(** Sets the HTTP verb on [req].
    @param m HTTP method variant.
    @param req Target request handle.
    @return [Ok ()] or [Error Closed_handle]. *)
val set_method : Types.Method.t -> t -> (unit, Error.t) result

(** Queries the HTTP verb configured on [req].
    @param req Request handle to inspect.
    @return [Ok method_] or [Error err]. *)
val method_ : t -> (Types.Method.t, Error.t) result

(** Appends a validated [(name, value)] header onto [req].
    @param name Validated [Types.Header_name.t].
    @param value Header value string (CR/LF/NUL-free).
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val add_header : Types.Header_name.t -> string -> t -> (unit, Error.t) result

(** Validates a raw header [key] and appends [(key, value)] onto [req].
    @param key Raw header key string.
    @param value Header value string.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val add_header_raw : string -> string -> t -> (unit, Error.t) result

(** Looks up a header case-insensitively on [req] (`Ok None` when absent).
    @param name Validated header field name.
    @param req Request handle to inspect.
    @return [Ok (Some value)], [Ok None], or [Error Closed_handle]. *)
val header : Types.Header_name.t -> t -> (string option, Error.t) result

(** Materializes all request headers on [req] in insertion order.
    @param req Request handle to snapshot.
    @return [Ok pairs] or [Error Closed_handle]. *)
val headers : t -> ((string * string) list, Error.t) result

(** Replaces the binary request body on [req] (preserving embedded `\x00` bytes
    across [String], [Bytes_slice], and [Bigstring_slice]).
    @param payload Binary payload specification.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val set_body : Payload.t -> t -> (unit, Error.t) result

(** Queries the current byte length of [req]'s raw body.
    @param req Request handle to inspect.
    @return [Ok length] or [Error Closed_handle]. *)
val body_length : t -> (int, Error.t) result

(** Appends a [Multipart.Part_spec.t] segment (and any per-part headers) to [req].
    @param part Multipart segment specification.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val add_part : Multipart.Part_spec.t -> t -> (unit, Error.t) result

(** Appends a plain text multipart field to [req].
    @param content_type Optional MIME content type.
    @param name Form field name.
    @param text Field string content.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val add_text_part :
  ?content_type:string -> name:string -> string -> t -> (unit, Error.t) result

(** Appends a binary file multipart segment to [req].
    @param content_type Optional MIME content type.
    @param name Form field name.
    @param filename Upload filename attribute.
    @param data Binary file payload.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val add_file_part :
  ?content_type:string ->
  name:string ->
  filename:string ->
  Payload.t ->
  t ->
  (unit, Error.t) result

(** Appends an extra header onto the most recently added multipart segment.
    @param name Validated header field name.
    @param value Header value string.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val add_part_header_last :
  Types.Header_name.t -> string -> t -> (unit, Error.t) result

(** Flattens all multipart parts on [req] into an RFC 7578 [multipart/form-data]
    body buffer and sets the boundary [Content-Type] header.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val flatten_parts : t -> (unit, Error.t) result

(** Queries the number of multipart segments currently attached to [req].
    @param req Request handle to inspect.
    @return [Ok count] or [Error Closed_handle]. *)
val parts_count : t -> (int, Error.t) result

(** Registers or clears a streaming response-body chunk callback on [req].
    @param cb Optional chunk consumer (`None` clears).
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val set_on_chunk :
  (bytes -> (unit, Error.t) result) option -> t -> (unit, Error.t) result

(** Registers or clears a streaming request-body upload producer on [req].
    @param expected_body_len Expected total upload bytes (`0` for chunked/unknown).
    @param cb Optional producer `(buf -> max_len -> (bytes_written, Error.t) result)`.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val set_read_chunk :
  ?expected_body_len:int ->
  (bytes -> int -> (int, Error.t) result) option ->
  t ->
  (unit, Error.t) result

(** Registers or clears a transfer progress callback on [req].
    @param cb Optional callback `(current_bytes -> total_bytes -> (unit, Error.t) result)`.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val set_on_progress :
  (int64 -> int64 -> (unit, Error.t) result) option ->
  t ->
  (unit, Error.t) result

(** Attaches or detaches a cooperative [Cancel_token.t] on [req].
    @param tok_opt Optional cancellation token (`None` detaches).
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val set_cancel_token : Cancel_token.t option -> t -> (unit, Error.t) result

(** Internal helper consuming any callback failure recorded during transfer.
    @param req Request handle.
    @return Optional [(callback_name, detail)] pair. *)
val take_callback_error : t -> (string * string) option

(** Internal accessor returning the underlying [Ffi_bridge.request_box] when open.
    @param req Request handle.
    @return [Ok request_box] or [Error Closed_handle]. *)
val to_raw_box : t -> (Ffi_bridge.request_box, Error.t) result
