(** Incoming HTTP response handle, binary-safe body readers, file persistence,
    and pure immutable [snapshot] values over [struct HttpResponse]. *)

(** Pure OCaml value snapshot of a completed HTTP response (independent of C
    memory lifetime). *)
type snapshot = {
  status : Types.Status_code.t;  (** Validated HTTP status code (`100..599`). *)
  headers : (string * string) list;  (** Response headers in wire order. *)
  body : bytes;  (** Binary response body payload (preserving `\x00` bytes). *)
}

(** Abstract handle to a C [HttpResponse] structure. *)
type t

(** Allocates an empty [Response.t] (used for IPC deserialization and testing).
    @param () Unit argument.
    @return [Ok response] or [Error Out_of_memory]. *)
val create : unit -> (t, Error.t) result

(** Idempotently closes and releases [res].
    @param res Response handle to close.
    @return [Ok ()] or [Error err]. *)
val close : t -> (unit, Error.t) result

(** Checks whether [res] has been closed.
    @param res Response handle to inspect.
    @return [true] when closed. *)
val is_closed : t -> bool

(** Bracketed helper running [f] on an acquired [Response.t] and closing it
    unconditionally afterwards.
    @param res Acquired response handle.
    @param f Computation inspecting [res].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
val with_response : t -> (t -> ('a, Error.t) result) -> ('a, Error.t) result

(** Queries the raw HTTP status integer (`status_code`) on [res].
    @param res Response handle to inspect.
    @return [Ok code] or [Error Closed_handle]. *)
val status_int : t -> (int, Error.t) result

(** Queries and validates the [Types.Status_code.t] on [res].
    @param res Response handle to inspect.
    @return [Ok status] or [Error err]. *)
val status : t -> (Types.Status_code.t, Error.t) result

(** Checks whether [res] carries a `2xx` [Success] status code.
    @param res Response handle to inspect.
    @return [Ok true] on `200..299`, [Ok false] otherwise, or [Error err]. *)
val is_success : t -> (bool, Error.t) result

(** Checks whether [res] carries a `3xx` [Redirection] status code.
    @param res Response handle to inspect.
    @return [Ok true] on `300..399`, [Ok false] otherwise, or [Error err]. *)
val is_redirect : t -> (bool, Error.t) result

(** Looks up a response header case-insensitively (`Ok None` when absent).
    @param name Validated [Types.Header_name.t].
    @param res Response handle to inspect.
    @return [Ok (Some value)], [Ok None], or [Error Closed_handle]. *)
val header : Types.Header_name.t -> t -> (string option, Error.t) result

(** Materializes all response headers on [res] as an association list.
    @param res Response handle to inspect.
    @return [Ok pairs] or [Error Closed_handle]. *)
val headers_list : t -> ((string * string) list, Error.t) result

(** Queries the exact byte length of [res]'s body.
    @param res Response handle to inspect.
    @return [Ok length] or [Error Closed_handle]. *)
val body_length : t -> (int, Error.t) result

(** Copies [res]'s binary body into an OCaml [string] (preserving all `\x00`
    bytes).
    @param res Response handle to read.
    @return [Ok body_str] or [Error Closed_handle]. *)
val body_string : t -> (string, Error.t) result

(** Copies [res]'s binary body into a fresh mutable [bytes] buffer.
    @param res Response handle to read.
    @return [Ok body_bytes] or [Error Closed_handle]. *)
val body_bytes : t -> (bytes, Error.t) result

(** Copies [res]'s binary body into a C-layout [Payload.Bigstring.t].
    @param res Response handle to read.
    @return [Ok bigstring] or [Error err]. *)
val body_bigstring : t -> (Payload.Bigstring.t, Error.t) result

(** Materializes [res] into an immutable OCaml [snapshot] record.
    @param res Response handle to snapshot.
    @return [Ok snapshot] or [Error err]. *)
val to_snapshot : t -> (snapshot, Error.t) result

(** Saves [res]'s body directly to [path] on disk with the OCaml 5.5 runtime
    lock released.
    @param path Destination filesystem path (NUL-free).
    @param res Response handle to persist.
    @return [Ok ()] or [Error err]. *)
val save_to_file : string -> t -> (unit, Error.t) result

(** Internal constructor wrapping an [Ffi_bridge.response_box].
    @param box Raw response custom-block handle.
    @return Wrapped [Response.t]. *)
val of_raw_box : Ffi_bridge.response_box -> t

(** Internal accessor returning the underlying [Ffi_bridge.response_box] when
    open.
    @param res Response handle.
    @return [Ok response_box] or [Error Closed_handle]. *)
val to_raw_box : t -> (Ffi_bridge.response_box, Error.t) result
