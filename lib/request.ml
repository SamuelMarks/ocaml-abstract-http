(** Implementation of [Request] over [struct HttpRequest]. *)

open Result_syntax

(** Boxed C [HttpRequest] paired with retained OCaml [Cancel_token.t] root. *)
type t = {
  box : Ffi_bridge.request_box;  (** Underlying C [HttpRequest *] custom block. *)
  mutable cancel_ref : Cancel_token.t option;  (** Prevents GC of attached token. *)
}

(** Idempotently closes and releases [req].
    @param req Request handle to close.
    @return [Ok ()] or [Error err]. *)
let close req =
  ignore (Sys.opaque_identity req.cancel_ref);
  req.cancel_ref <- None;
  Ffi_bridge.close_box ~operation:"Request.close" req.box

(** Checks whether [req] has been closed.
    @param req Request handle to inspect.
    @return [true] when closed. *)
let is_closed req = Ffi_bridge.box_is_closed req.box

(** Replaces the destination URL on [req].
    @param url Destination URL string.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let set_url url req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request" ~operation:"Request.set_url"
      req.box
  in
  let* () =
    Result_syntax.guard
      (String.length url > 0)
      (fun () ->
        Error.make ~operation:"Request.set_url"
          (Error.Invalid_value { field = "url"; reason = "URL must be non-empty" }))
  in
  let* () =
    Ffi_bridge.ensure_no_crlf_nul ~field:"url" ~operation:"Request.set_url" url
  in
  Error.check_c_rc ~operation:"Request.set_url"
    (Ffi_bridge.request_set_url req.box url)

(** Reads the destination URL configured on [req].
    @param req Request handle to inspect.
    @return [Ok (Some url)], [Ok None], or [Error Closed_handle]. *)
let url req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request" ~operation:"Request.url" req.box
  in
  let _rc, u = Ffi_bridge.request_get_url req.box in
  Ok u

(** Sets the HTTP verb on [req].
    @param m HTTP method variant.
    @param req Target request handle.
    @return [Ok ()] or [Error Closed_handle]. *)
let set_method m req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request" ~operation:"Request.set_method"
      req.box
  in
  Error.check_c_rc ~operation:"Request.set_method"
    (Ffi_bridge.request_set_method req.box (Types.Method.to_c_int m))

(** Queries the HTTP verb configured on [req].
    @param req Request handle to inspect.
    @return [Ok method_] or [Error err]. *)
let method_ req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request" ~operation:"Request.method_"
      req.box
  in
  let _rc, code = Ffi_bridge.request_get_method req.box in
  Types.Method.of_c_int code

(** Appends a validated [(name, value)] header onto [req].
    @param name Validated [Types.Header_name.t].
    @param value Header value string.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let add_header name value req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request" ~operation:"Request.add_header"
      req.box
  in
  let* () =
    Ffi_bridge.ensure_no_crlf_nul ~field:"header_value"
      ~operation:"Request.add_header" value
  in
  Error.check_c_rc ~operation:"http_headers_add"
    (Ffi_bridge.request_add_header req.box
       (Types.Header_name.to_string name)
       value)

(** Validates a raw header [key] and appends [(key, value)] onto [req].
    @param key Raw header key string.
    @param value Header value string.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let add_header_raw key value req =
  let* name = Types.Header_name.of_string key in
  add_header name value req

(** Looks up a header case-insensitively on [req].
    @param name Validated header field name.
    @param req Request handle to inspect.
    @return [Ok (Some value)], [Ok None], or [Error Closed_handle]. *)
let header name req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request" ~operation:"Request.header"
      req.box
  in
  let _rc, found =
    Ffi_bridge.request_get_header req.box (Types.Header_name.to_string name)
  in
  Ok found

(** Materializes all request headers on [req] in insertion order.
    @param req Request handle to snapshot.
    @return [Ok pairs] or [Error Closed_handle]. *)
let headers req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request" ~operation:"Request.headers"
      req.box
  in
  let _rc, pairs = Ffi_bridge.request_headers_list req.box in
  Ok pairs

(** Replaces the binary request body on [req].
    @param payload Binary payload specification.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let set_body payload req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request" ~operation:"Request.set_body"
      req.box
  in
  let rc =
    match payload with
    | Payload.Empty -> Ffi_bridge.request_set_body_string req.box ""
    | Payload.String s -> Ffi_bridge.request_set_body_string req.box s
    | Payload.Bytes_slice { buf; offset; length } ->
        Ffi_bridge.request_set_body_bytes req.box buf offset length
    | Payload.Bigstring_slice { buf; offset; length } ->
        Ffi_bridge.request_set_body_bigstring req.box buf offset length
  in
  Error.check_c_rc ~operation:"Request.set_body" rc

(** Queries the current byte length of [req]'s raw body.
    @param req Request handle to inspect.
    @return [Ok length] or [Error Closed_handle]. *)
let body_length req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request" ~operation:"Request.body_length"
      req.box
  in
  let _rc, len = Ffi_bridge.request_body_length req.box in
  Ok len

(** Allocates and configures an [HttpRequest] targeting [url].
    @param method_ Optional HTTP verb (defaults to [Types.Method.Get]).
    @param headers Optional [(Header_name.t * string)] header list.
    @param body Optional binary-safe [Payload.t] body.
    @param url Destination absolute or relative URL string.
    @return [Ok request] or [Error err]. *)
let create ?(method_ = Types.Method.Get) ?(headers = []) ?body target_url =
  let* box =
    Ffi_bridge.unwrap_created ~operation:"Request.create"
      (Ffi_bridge.request_create (Ffi_bridge.current_domain_id ()))
  in
  let req = { box; cancel_ref = None } in
  let setup () =
    let* () = set_url target_url req in
    let* () = set_method method_ req in
    let* () =
      Result_syntax.iter_list (fun (k, v) -> add_header k v req) headers
    in
    match body with None -> Ok () | Some b -> set_body b req
  in
  match setup () with
  | Ok () -> Ok req
  | Error e ->
      let _ = close req in
      Error e

(** Bracketed helper creating a [Request.t], running [f], and closing
    unconditionally.
    @param method_ Optional HTTP verb.
    @param headers Optional initial headers.
    @param body Optional initial payload.
    @param url Target URL string.
    @param f Computation receiving the open [Request.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
let with_request ?method_ ?headers ?body target_url f =
  Result_syntax.protect
    ~acquire:(fun () -> create ?method_ ?headers ?body target_url)
    ~release:close f

(** Appends a [Multipart.Part_spec.t] segment to [req].
    @param part Multipart segment specification.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let add_part part req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request" ~operation:"Request.add_part"
      req.box
  in
  Multipart.apply_part_to_request_box part req.box

(** Appends a plain text multipart field to [req].
    @param content_type Optional MIME content type.
    @param name Form field name.
    @param text Field string content.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let add_text_part ?content_type ~name text req =
  add_part (Multipart.Part_spec.text ?content_type ~name text) req

(** Appends a binary file multipart segment to [req].
    @param content_type Optional MIME content type.
    @param name Form field name.
    @param filename Upload filename attribute.
    @param data Binary file payload.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let add_file_part ?content_type ~name ~filename data req =
  add_part (Multipart.Part_spec.file ?content_type ~name ~filename data) req

(** Appends an extra header onto the most recently added multipart segment.
    @param name Validated header field name.
    @param value Header value string.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let add_part_header_last name value req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request"
      ~operation:"Request.add_part_header_last" req.box
  in
  let* () =
    Ffi_bridge.ensure_no_crlf_nul ~field:"part_header_value"
      ~operation:"Request.add_part_header_last" value
  in
  Error.check_c_rc ~operation:"http_request_add_part_header_last"
    (Ffi_bridge.request_add_part_header_last req.box
       (Types.Header_name.to_string name)
       value)

(** Flattens all multipart parts on [req] into [req->body].
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let flatten_parts req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request"
      ~operation:"Request.flatten_parts" req.box
  in
  Error.check_c_rc ~operation:"http_request_flatten_parts"
    (Ffi_bridge.request_flatten_parts req.box)

(** Queries the number of multipart segments currently attached to [req].
    @param req Request handle to inspect.
    @return [Ok count] or [Error Closed_handle]. *)
let parts_count req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request" ~operation:"Request.parts_count"
      req.box
  in
  let _rc, n = Ffi_bridge.request_parts_count req.box in
  Ok n

(** Registers or clears a streaming response-body chunk callback on [req].
    @param cb Optional chunk consumer.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let set_on_chunk cb req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request" ~operation:"Request.set_on_chunk"
      req.box
  in
  let wrapped =
    Option.map
      (fun fn chunk -> Ffi_bridge.encode_cb_result (fun () -> 0) (fn chunk))
      cb
  in
  Error.check_c_rc ~operation:"Request.set_on_chunk"
    (Ffi_bridge.request_set_on_chunk req.box wrapped)

(** Registers or clears a streaming request-body upload producer on [req].
    @param expected_body_len Expected total upload bytes (`0` for chunked/unknown).
    @param cb Optional producer.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let set_read_chunk ?(expected_body_len = 0) cb req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request"
      ~operation:"Request.set_read_chunk" req.box
  in
  let* () =
    Result_syntax.guard (expected_body_len >= 0) (fun () ->
        Error.make ~operation:"Request.set_read_chunk"
          (Error.Invalid_value
             { field = "expected_body_len"; reason = "must be >= 0" }))
  in
  let wrapped =
    Option.map
      (fun fn buf cap ->
        Ffi_bridge.encode_cb_result (fun n -> n) (fn buf cap))
      cb
  in
  Error.check_c_rc ~operation:"Request.set_read_chunk"
    (Ffi_bridge.request_set_read_chunk req.box expected_body_len wrapped)

(** Registers or clears a transfer progress callback on [req].
    @param cb Optional progress callback.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let set_on_progress cb req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request"
      ~operation:"Request.set_on_progress" req.box
  in
  let wrapped =
    Option.map
      (fun fn cur tot ->
        Ffi_bridge.encode_cb_result (fun () -> 0) (fn cur tot))
      cb
  in
  Error.check_c_rc ~operation:"Request.set_on_progress"
    (Ffi_bridge.request_set_on_progress req.box wrapped)

(** Attaches or detaches a cooperative [Cancel_token.t] on [req].
    @param tok_opt Optional cancellation token.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let set_cancel_token tok_opt req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request"
      ~operation:"Request.set_cancel_token" req.box
  in
  let* raw_opt =
    match tok_opt with
    | None -> Ok None
    | Some tok ->
        let+ fb = Cancel_token.to_raw_box tok in
        Some fb
  in
  let* () =
    Error.check_c_rc ~operation:"Request.set_cancel_token"
      (Ffi_bridge.request_set_cancel_flag req.box raw_opt)
  in
  req.cancel_ref <- tok_opt;
  Ok ()

(** Internal helper consuming any callback failure recorded during transfer.
    @param req Request handle.
    @return Optional [(callback_name, detail)] pair. *)
let take_callback_error req = Ffi_bridge.request_take_cb_error req.box

(** Internal accessor returning the underlying [Ffi_bridge.request_box] when open.
    @param req Request handle.
    @return [Ok request_box] or [Error Closed_handle]. *)
let to_raw_box req =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Request" ~operation:"Request.to_raw_box"
      req.box
  in
  Ok req.box
