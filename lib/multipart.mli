(** RFC 7578 [multipart/form-data] segment specifications and [HttpParts]
    containers. *)

(** Strongly-typed specification of a single multipart form segment. *)
module Part_spec : sig
  (** Immutable description of one [multipart/form-data] part. *)
  type t = {
    name : string;  (** Form field name (`Content-Disposition: form-data; name="..."`). *)
    filename : string option;  (** Optional upload filename (`filename="..."`). *)
    content_type : string option;  (** Optional MIME media type (e.g. ["application/octet-stream"]). *)
    headers : (Types.Header_name.t * string) list;  (** Optional per-part extra headers. *)
    data : Payload.t;  (** Binary-safe part body payload. *)
  }

  (** Constructs a plain text form field [Part_spec.t].
      @param content_type Optional MIME type override.
      @param headers Optional per-part extra headers.
      @param name Form field name.
      @param text UTF-8 or binary string value.
      @return Constructed [Part_spec.t] record. *)
  val text :
    ?content_type:string ->
    ?headers:(Types.Header_name.t * string) list ->
    name:string ->
    string ->
    t

  (** Constructs a file upload [Part_spec.t].
      @param content_type Optional MIME type override.
      @param headers Optional per-part extra headers.
      @param name Form field name.
      @param filename Upload filename attribute.
      @param data Binary file payload.
      @return Constructed [Part_spec.t] record. *)
  val file :
    ?content_type:string ->
    ?headers:(Types.Header_name.t * string) list ->
    name:string ->
    filename:string ->
    Payload.t ->
    t
end

(** Standalone boxed C [HttpParts] container (`http_parts_init` /
    `http_parts_free`). *)
module Parts : sig
  (** Abstract handle to a standalone C [HttpParts] container. *)
  type t

  (** Allocates an empty [Parts.t] container.
      @param () Unit argument.
      @return [Ok parts] or [Error Out_of_memory]. *)
  val create : unit -> (t, Error.t) result

  (** Idempotently closes and releases [parts].
      @param parts Handle to close.
      @return [Ok ()] or [Error err]. *)
  val close : t -> (unit, Error.t) result

  (** Checks whether [parts] is closed.
      @param parts Handle to inspect.
      @return [true] when closed. *)
  val is_closed : t -> bool

  (** Bracketed helper allocating [Parts.t], running [f], and closing
      unconditionally.
      @param f Computation using [Parts.t].
      @return Result of [f] combined with cleanup. *)
  val with_parts : (t -> ('a, Error.t) result) -> ('a, Error.t) result

  (** Queries the number of parts in [parts].
      @param parts Handle to inspect.
      @return [Ok count] or [Error Closed_handle]. *)
  val count : t -> (int, Error.t) result
end

(** Internal helper applying a [Part_spec.t] onto an open [Ffi_bridge.request_box].
    @param spec Validated or candidate [Part_spec.t].
    @param req_box Open request custom-block handle.
    @return [Ok ()] or [Error err]. *)
val apply_part_to_request_box :
  Part_spec.t -> Ffi_bridge.request_box -> (unit, Error.t) result
