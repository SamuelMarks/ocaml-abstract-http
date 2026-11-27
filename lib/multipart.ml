(** Implementation of RFC 7578 [Part_spec], [Parts], and request multipart
    attachment helpers. *)

open Result_syntax

(** Strongly-typed specification of a single multipart form segment. *)
module Part_spec = struct
  (** Immutable description of one [multipart/form-data] part. *)
  type t = {
    name : string;  (** Form field name. *)
    filename : string option;  (** Optional upload filename. *)
    content_type : string option;  (** Optional MIME media type. *)
    headers : (Types.Header_name.t * string) list;  (** Optional per-part headers. *)
    data : Payload.t;  (** Binary-safe part body payload. *)
  }

  (** Constructs a plain text form field [Part_spec.t].
      @param content_type Optional MIME type override.
      @param headers Optional per-part extra headers.
      @param name Form field name.
      @param text UTF-8 or binary string value.
      @return Constructed [Part_spec.t] record. *)
  let text ?content_type ?(headers = []) ~name text =
    {
      name;
      filename = None;
      content_type;
      headers;
      data = Payload.of_string text;
    }

  (** Constructs a file upload [Part_spec.t].
      @param content_type Optional MIME type override.
      @param headers Optional per-part extra headers.
      @param name Form field name.
      @param filename Upload filename attribute.
      @param data Binary file payload.
      @return Constructed [Part_spec.t] record. *)
  let file ?content_type ?(headers = []) ~name ~filename data =
    { name; filename = Some filename; content_type; headers; data }
end

(** Standalone boxed C [HttpParts] container. *)
module Parts = struct
  (** Boxed C [HttpParts] handle. *)
  type t = Ffi_bridge.parts_box

  (** Allocates an empty [Parts.t] container.
      @param () Unit argument.
      @return [Ok parts] or [Error Out_of_memory]. *)
  let create () =
    Ffi_bridge.unwrap_created ~operation:"Multipart.Parts.create"
      (Ffi_bridge.parts_create (Ffi_bridge.current_domain_id ()))

  (** Idempotently closes and releases [parts].
      @param parts Handle to close.
      @return [Ok ()] or [Error err]. *)
  let close parts = Ffi_bridge.close_box ~operation:"Multipart.Parts.close" parts

  (** Checks whether [parts] is closed.
      @param parts Handle to inspect.
      @return [true] when closed. *)
  let is_closed parts = Ffi_bridge.box_is_closed parts

  (** Bracketed helper allocating [Parts.t], running [f], and closing
      unconditionally.
      @param f Computation using [Parts.t].
      @return Result of [f] combined with cleanup. *)
  let with_parts f = Result_syntax.protect ~acquire:create ~release:close f

  (** Queries the number of parts in [parts].
      @param parts Handle to inspect.
      @return [Ok count] or [Error Closed_handle]. *)
  let count parts =
    let* () =
      Ffi_bridge.ensure_open ~resource:"Parts"
        ~operation:"Multipart.Parts.count" parts
    in
    let _rc, n = Ffi_bridge.parts_count parts in
    Ok n
end

(** Internal helper applying a [Part_spec.t] onto an open [Ffi_bridge.request_box].
    @param spec Candidate [Part_spec.t].
    @param req_box Open request custom-block handle.
    @return [Ok ()] or [Error err]. *)
let apply_part_to_request_box (spec : Part_spec.t) req_box =
  let* () =
    Result_syntax.guard
      (String.length spec.name > 0)
      (fun () ->
        Error.make ~operation:"Multipart.add_part"
          (Error.Invalid_value
             { field = "name"; reason = "part name must be non-empty" }))
  in
  let* () =
    Ffi_bridge.ensure_no_crlf_nul ~field:"name" ~operation:"Multipart.add_part"
      spec.name
  in
  let* () =
    match spec.filename with
    | None -> Ok ()
    | Some fn ->
        Ffi_bridge.ensure_no_crlf_nul ~field:"filename"
          ~operation:"Multipart.add_part" fn
  in
  let* () =
    match spec.content_type with
    | None -> Ok ()
    | Some ct ->
        Ffi_bridge.ensure_no_crlf_nul ~field:"content_type"
          ~operation:"Multipart.add_part" ct
  in
  let body_bytes = Payload.to_string spec.data in
  let rc =
    Ffi_bridge.request_add_part req_box spec.name spec.filename
      spec.content_type body_bytes
  in
  let* () = Error.check_c_rc ~operation:"http_request_add_part" rc in
  Result_syntax.iter_list
    (fun (hname, hval) ->
      let* () =
        Ffi_bridge.ensure_no_crlf_nul ~field:"part_header_value"
          ~operation:"Multipart.add_part_header_last" hval
      in
      Error.check_c_rc ~operation:"http_request_add_part_header_last"
        (Ffi_bridge.request_add_part_header_last req_box
           (Types.Header_name.to_string hname)
           hval))
    spec.headers
