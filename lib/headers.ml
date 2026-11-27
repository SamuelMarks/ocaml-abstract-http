(** Implementation of RFC 9110 validated [Headers] over [struct HttpHeaders]. *)

open Result_syntax

(** Boxed C [HttpHeaders] handle. *)
type t = Ffi_bridge.headers_box

(** Allocates an empty [Headers.t] collection.
    @param () Unit argument.
    @return [Ok headers] or [Error Out_of_memory]. *)
let create () =
  Ffi_bridge.unwrap_created ~operation:"Headers.create"
    (Ffi_bridge.headers_create (Ffi_bridge.current_domain_id ()))

(** Idempotently releases the C memory backing [h].
    @param h Headers handle to close.
    @return [Ok ()] or [Error err]. *)
let close h = Ffi_bridge.close_box ~operation:"Headers.close" h

(** Checks whether [h] has already been closed.
    @param h Headers handle to inspect.
    @return [true] if closed, [false] if open. *)
let is_closed h = Ffi_bridge.box_is_closed h

(** Bracketed helper allocating a fresh [Headers.t], running [f], and closing
    unconditionally.
    @param f Computation receiving the open [Headers.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
let with_headers f = Result_syntax.protect ~acquire:create ~release:close f

(** Appends a validated [(name, value)] header pair (rejecting CR/LF/NUL).
    @param name Validated RFC 9110 [Types.Header_name.t].
    @param value Header field value.
    @param h Target headers handle.
    @return [Ok ()] or [Error err]. *)
let add name value h =
  let* () = Ffi_bridge.ensure_open ~resource:"Headers" ~operation:"Headers.add" h in
  let* () =
    Ffi_bridge.ensure_no_crlf_nul ~field:"header_value" ~operation:"Headers.add"
      value
  in
  let rc = Ffi_bridge.headers_add h (Types.Header_name.to_string name) value in
  Error.check_c_rc ~operation:"http_headers_add" rc

(** Validates a raw header [key] and appends [(key, value)] to [h].
    @param key Raw candidate header key string.
    @param value Header field value.
    @param h Target headers handle.
    @return [Ok ()] or [Error err]. *)
let add_raw_checked key value h =
  let* name = Types.Header_name.of_string key in
  add name value h

(** Looks up [name] case-insensitively (`Ok None` when absent).
    @param name Validated header field name.
    @param h Headers handle to search.
    @return [Ok (Some v)] if present, [Ok None] if absent, or [Error Closed_handle]. *)
let get name h =
  let* () = Ffi_bridge.ensure_open ~resource:"Headers" ~operation:"Headers.get" h in
  let _rc, found = Ffi_bridge.headers_get h (Types.Header_name.to_string name) in
  Ok found

(** Looks up [name] case-insensitively, failing when missing.
    @param name Validated header field name.
    @param h Headers handle to search.
    @return [Ok v] if present, or [Error] when missing or closed. *)
let get_required name h =
  let* opt = get name h in
  match opt with
  | Some v -> Ok v
  | None ->
      Error
        (Error.make ~operation:"Headers.get_required"
           (Error.Invalid_value
              {
                field = Types.Header_name.to_string name;
                reason = "required header is missing";
              }))

(** Removes [name] case-insensitively from [h].
    @param name Validated header field name to remove.
    @param h Target headers handle.
    @return [Ok ()] or [Error] if missing or closed. *)
let remove name h =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Headers" ~operation:"Headers.remove" h
  in
  let rc = Ffi_bridge.headers_remove h (Types.Header_name.to_string name) in
  Error.check_c_rc ~operation:"http_headers_remove" rc

(** Queries the number of stored headers in [h].
    @param h Headers handle to inspect.
    @return [Ok count] or [Error Closed_handle]. *)
let count h =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Headers" ~operation:"Headers.count" h
  in
  let _rc, n = Ffi_bridge.headers_count h in
  Ok n

(** Retrieves the [(key, value)] pair at zero-based index [idx].
    @param idx Zero-based entry index.
    @param h Headers handle to inspect.
    @return [Ok (Some (key, value))], [Ok None], or [Error Closed_handle]. *)
let nth idx h =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Headers" ~operation:"Headers.nth" h
  in
  let _rc, item = Ffi_bridge.headers_nth h idx in
  Ok item

(** Materializes [h] into an association list in insertion order.
    @param h Headers handle to snapshot.
    @return [Ok pairs] or [Error Closed_handle]. *)
let to_list h =
  let* n = count h in
  let rec loop i acc =
    if i < 0 then Ok acc
    else
      let _rc, item = Ffi_bridge.headers_nth h i in
      match item with
      | Some pair -> loop (i - 1) (pair :: acc)
      | None -> loop (i - 1) acc
  in
  loop (n - 1) []

(** Allocates a new [Headers.t] populated from [(key, value)] string pairs.
    @param pairs List of raw [(key, value)] header pairs.
    @return [Ok headers] or [Error err]. *)
let of_list pairs =
  let* h = create () in
  let res =
    Result_syntax.iter_list (fun (k, v) -> add_raw_checked k v h) pairs
  in
  match res with
  | Ok () -> Ok h
  | Error e ->
      let _ = close h in
      Error e

(** Iterates a fallible function across all [(key, value)] entries in [h].
    @param f Consumer invoked on each [(key, value)] pair.
    @param h Headers handle to traverse.
    @return [Ok ()] or first [Error] encountered. *)
let iter f h =
  let* pairs = to_list h in
  Result_syntax.iter_list f pairs

(** Folds a fallible accumulator across all [(key, value)] entries in [h].
    @param f Fold step.
    @param init Initial accumulator value.
    @param h Headers handle to traverse.
    @return [Ok final_acc] or first [Error] encountered. *)
let fold f init h =
  let* pairs = to_list h in
  Result_syntax.fold_list f init pairs
