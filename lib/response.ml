(** Implementation of [Response] over [struct HttpResponse]. *)

open Result_syntax

(** Pure OCaml value snapshot of a completed HTTP response. *)
type snapshot = {
  status : Types.Status_code.t;  (** Validated HTTP status code. *)
  headers : (string * string) list;  (** Response headers in wire order. *)
  body : bytes;  (** Binary response body payload. *)
}

(** Boxed C [HttpResponse] handle. *)
type t = Ffi_bridge.response_box

(** Internal constructor wrapping an [Ffi_bridge.response_box].
    @param box Raw response custom-block handle.
    @return Wrapped [Response.t]. *)
let of_raw_box box = box

(** Allocates an empty [Response.t].
    @param () Unit argument.
    @return [Ok response] or [Error Out_of_memory]. *)
let create () =
  Ffi_bridge.unwrap_created ~operation:"Response.create"
    (Ffi_bridge.response_create (Ffi_bridge.current_domain_id ()))

(** Idempotently closes and releases [res].
    @param res Response handle to close.
    @return [Ok ()] or [Error err]. *)
let close res = Ffi_bridge.close_box ~operation:"Response.close" res

(** Checks whether [res] has been closed.
    @param res Response handle to inspect.
    @return [true] when closed. *)
let is_closed res = Ffi_bridge.box_is_closed res

(** Bracketed helper running [f] on [res] and closing it unconditionally.
    @param res Acquired response handle.
    @param f Computation inspecting [res].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
let with_response res f =
  Result_syntax.protect ~acquire:(fun () -> Ok res) ~release:close f

(** Queries the raw HTTP status integer (`status_code`) on [res].
    @param res Response handle to inspect.
    @return [Ok code] or [Error Closed_handle]. *)
let status_int res =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Response" ~operation:"Response.status_int"
      res
  in
  let _rc, code = Ffi_bridge.response_status res in
  Ok code

(** Queries and validates the [Types.Status_code.t] on [res].
    @param res Response handle to inspect.
    @return [Ok status] or [Error err]. *)
let status res =
  let* code = status_int res in
  Types.Status_code.of_int code

(** Checks whether [res] carries a `2xx` [Success] status code.
    @param res Response handle to inspect.
    @return [Ok true] on `200..299`, [Ok false] otherwise, or [Error err]. *)
let is_success res =
  let+ st = status res in
  Types.Status_code.is_success st

(** Checks whether [res] carries a `3xx` [Redirection] status code.
    @param res Response handle to inspect.
    @return [Ok true] on `300..399`, [Ok false] otherwise, or [Error err]. *)
let is_redirect res =
  let+ st = status res in
  Types.Status_code.is_redirect st

(** Looks up a response header case-insensitively (`Ok None` when absent).
    @param name Validated [Types.Header_name.t].
    @param res Response handle to inspect.
    @return [Ok (Some value)], [Ok None], or [Error Closed_handle]. *)
let header name res =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Response" ~operation:"Response.header" res
  in
  let _rc, found =
    Ffi_bridge.response_header res (Types.Header_name.to_string name)
  in
  Ok found

(** Materializes all response headers on [res] as an association list.
    @param res Response handle to inspect.
    @return [Ok pairs] or [Error Closed_handle]. *)
let headers_list res =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Response"
      ~operation:"Response.headers_list" res
  in
  let _rc, pairs = Ffi_bridge.response_headers_list res in
  Ok pairs

(** Queries the exact byte length of [res]'s body.
    @param res Response handle to inspect.
    @return [Ok length] or [Error Closed_handle]. *)
let body_length res =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Response"
      ~operation:"Response.body_length" res
  in
  let _rc, len = Ffi_bridge.response_body_length res in
  Ok len

(** Copies [res]'s binary body into an OCaml [string].
    @param res Response handle to read.
    @return [Ok body_str] or [Error Closed_handle]. *)
let body_string res =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Response"
      ~operation:"Response.body_string" res
  in
  let _rc, s = Ffi_bridge.response_body_string res in
  Ok s

(** Copies [res]'s binary body into a fresh mutable [bytes] buffer.
    @param res Response handle to read.
    @return [Ok body_bytes] or [Error Closed_handle]. *)
let body_bytes res =
  let+ s = body_string res in
  Bytes.of_string s

(** Copies [res]'s binary body into a C-layout [Payload.Bigstring.t].
    @param res Response handle to read.
    @return [Ok bigstring] or [Error err]. *)
let body_bigstring res =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Response"
      ~operation:"Response.body_bigstring" res
  in
  Ffi_bridge.unwrap_created ~operation:"Response.body_bigstring"
    (Ffi_bridge.response_body_bigstring res)

(** Materializes [res] into an immutable OCaml [snapshot] record.
    @param res Response handle to snapshot.
    @return [Ok snapshot] or [Error err]. *)
let to_snapshot res =
  let* st = status res in
  let* hdrs = headers_list res in
  let+ body = body_bytes res in
  { status = st; headers = hdrs; body }

(** Saves [res]'s body directly to [path] on disk.
    @param path Destination filesystem path.
    @param res Response handle to persist.
    @return [Ok ()] or [Error err]. *)
let save_to_file path res =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Response"
      ~operation:"Response.save_to_file" res
  in
  let* () =
    Result_syntax.guard
      (String.length path > 0)
      (fun () ->
        Error.make ~operation:"Response.save_to_file"
          (Error.Invalid_value
             { field = "path"; reason = "file path must be non-empty" }))
  in
  let* () =
    Ffi_bridge.ensure_no_nul ~field:"path" ~operation:"Response.save_to_file"
      path
  in
  Error.check_c_rc ~operation:"http_response_save_to_file"
    (Ffi_bridge.response_save_to_file res path)

(** Internal accessor returning the underlying [Ffi_bridge.response_box].
    @param res Response handle.
    @return [Ok response_box] or [Error Closed_handle]. *)
let to_raw_box res =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Response" ~operation:"Response.to_raw_box"
      res
  in
  Ok res
