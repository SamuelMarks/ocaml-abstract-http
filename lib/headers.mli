(** RFC 9110 validated HTTP header collection wrapping [struct HttpHeaders]. *)

(** Abstract handle to a C [HttpHeaders] collection. *)
type t

(** Allocates an empty [Headers.t] collection.
    @param () Unit argument.
    @return [Ok headers] or [Error Out_of_memory]. *)
val create : unit -> (t, Error.t) result

(** Idempotently releases the C memory backing [h].
    @param h Headers handle to close.
    @return [Ok ()] or [Error err]. *)
val close : t -> (unit, Error.t) result

(** Checks whether [h] has already been closed.
    @param h Headers handle to inspect.
    @return [true] if closed, [false] if open. *)
val is_closed : t -> bool

(** Bracketed helper allocating a fresh [Headers.t], running [f], and closing
    unconditionally.
    @param f Computation receiving the open [Headers.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
val with_headers : (t -> ('a, Error.t) result) -> ('a, Error.t) result

(** Appends a validated [(name, value)] header pair (rejecting CR/LF/NUL).
    @param name Validated RFC 9110 [Types.Header_name.t].
    @param value Header field value (must not contain CR, LF, or NUL).
    @param h Target headers handle.
    @return [Ok ()] or [Error err]. *)
val add : Types.Header_name.t -> string -> t -> (unit, Error.t) result

(** Validates a raw header [key] via [Types.Header_name.of_string] and appends
    [(key, value)] to [h].
    @param key Raw candidate header key string.
    @param value Header field value.
    @param h Target headers handle.
    @return [Ok ()] or [Error err]. *)
val add_raw_checked : string -> string -> t -> (unit, Error.t) result

(** Looks up [name] case-insensitively (`Ok None` when absent).
    @param name Validated header field name.
    @param h Headers handle to search.
    @return [Ok (Some v)] if present, [Ok None] if absent, or [Error Closed_handle]. *)
val get : Types.Header_name.t -> t -> (string option, Error.t) result

(** Looks up [name] case-insensitively, failing with [Error.Invalid_value] when
    missing.
    @param name Validated header field name.
    @param h Headers handle to search.
    @return [Ok v] if present, or [Error] when missing or closed. *)
val get_required : Types.Header_name.t -> t -> (string, Error.t) result

(** Removes all occurrences matching [name] case-insensitively.
    @param name Validated header field name to remove.
    @param h Target headers handle.
    @return [Ok ()] or [Error] if missing or closed. *)
val remove : Types.Header_name.t -> t -> (unit, Error.t) result

(** Queries the number of stored headers in [h].
    @param h Headers handle to inspect.
    @return [Ok count] or [Error Closed_handle]. *)
val count : t -> (int, Error.t) result

(** Retrieves the [(key, value)] pair at zero-based index [idx] (`Ok None` if
    out of bounds).
    @param idx Zero-based entry index.
    @param h Headers handle to inspect.
    @return [Ok (Some (key, value))], [Ok None], or [Error Closed_handle]. *)
val nth : int -> t -> ((string * string) option, Error.t) result

(** Materializes [h] into an association list in insertion order.
    @param h Headers handle to snapshot.
    @return [Ok pairs] or [Error Closed_handle]. *)
val to_list : t -> ((string * string) list, Error.t) result

(** Allocates a new [Headers.t] populated from [(key, value)] string pairs
    (automatically closing on validation error).
    @param pairs List of raw [(key, value)] header pairs.
    @return [Ok headers] or [Error err]. *)
val of_list : (string * string) list -> (t, Error.t) result

(** Iterates a fallible function across all [(key, value)] entries in [h].
    @param f Consumer invoked on each [(key, value)] pair.
    @param h Headers handle to traverse.
    @return [Ok ()] or first [Error] encountered. *)
val iter :
  (string * string -> (unit, Error.t) result) -> t -> (unit, Error.t) result

(** Folds a fallible accumulator across all [(key, value)] entries in [h].
    @param f Fold step [('acc -> string * string -> ('acc, Error.t) result)].
    @param init Initial accumulator value.
    @param h Headers handle to traverse.
    @return [Ok final_acc] or first [Error] encountered. *)
val fold :
  ('acc -> string * string -> ('acc, Error.t) result) ->
  'acc ->
  t ->
  ('acc, Error.t) result
