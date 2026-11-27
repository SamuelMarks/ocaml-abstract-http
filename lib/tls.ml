(** Strongly-typed OS thread-local storage (`c_abstract_http_tls.h`) backed by
    [Stdlib.Type.Id] witnesses with zero [Obj.magic]. *)

open Result_syntax

(** Strongly-typed TLS key pairing a [Stdlib.Type.Id.t] witness with a boxed
    [AbstractHttpTlsKey]. *)
type 'a key = {
  id : 'a Type.Id.t;  (** Runtime GADT witness for ['a]. *)
  box : Ffi_bridge.tls_key_box;  (** Underlying C TLS key custom block. *)
}

(** Allocates a new OS thread-local storage key (`abstract_http_tls_key_create`).
    @param destructor Optional destructor invoked on thread exit.
    @param () Unit argument.
    @return [Ok key] or [Error err]. *)
let key_create (type a) ?destructor () : (a key, Error.t) result =
  let id : a Type.Id.t = Type.Id.make () in
  let dom = Ffi_bridge.current_domain_id () in
  let wire_dtor_opt =
    match destructor with
    | None -> None
    | Some dtor ->
        Some
          (fun slot_id ->
            let found =
              Ffi_bridge.Registry.find ~resource:"Tls" ~operation:"Tls.destructor"
                id slot_id
            in
            Ffi_bridge.Registry.remove slot_id;
            match found with Ok (Some v) -> dtor v | Ok None | Error _ -> ())
  in
  let+ box =
    Ffi_bridge.unwrap_created ~operation:"Tls.key_create"
      (Ffi_bridge.tls_key_create dom wire_dtor_opt)
  in
  { id; box }

(** Idempotently deletes and closes [k] (`abstract_http_tls_key_delete`).
    @param k TLS key handle to delete.
    @return [Ok ()] or [Error err]. *)
let key_delete k =
  let _, old_slot = Ffi_bridge.tls_get k.box in
  if old_slot > 0 then Ffi_bridge.Registry.remove old_slot;
  Ffi_bridge.close_box ~operation:"Tls.key_delete" k.box

(** Checks whether [k] has been deleted/closed.
    @param k TLS key handle to inspect.
    @return [true] when closed. *)
let is_closed k = Ffi_bridge.box_is_closed k.box

(** Stores [value] in the calling OS thread's slot for [k].
    @param k Target open ['a key].
    @param value Value of type ['a] to associate with the calling thread.
    @return [Ok ()] or [Error err]. *)
let set k value =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Tls" ~operation:"Tls.set" k.box
  in
  let _, prev_slot = Ffi_bridge.tls_get k.box in
  let new_slot = Ffi_bridge.Registry.alloc k.id value in
  let rc = Ffi_bridge.tls_set k.box new_slot in
  if rc <> 0 then (
    Ffi_bridge.Registry.remove new_slot;
    Error (Error.of_c_rc ~operation:"abstract_http_tls_set" rc))
  else (
    if prev_slot > 0 then Ffi_bridge.Registry.remove prev_slot;
    Ok ())

(** Clears the calling OS thread's slot for [k].
    @param k Target open ['a key].
    @return [Ok ()] or [Error err]. *)
let clear k =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Tls" ~operation:"Tls.clear" k.box
  in
  let _, prev_slot = Ffi_bridge.tls_get k.box in
  let* () =
    Error.check_c_rc ~operation:"abstract_http_tls_set"
      (Ffi_bridge.tls_set k.box 0)
  in
  if prev_slot > 0 then Ffi_bridge.Registry.remove prev_slot;
  Ok ()

(** Retrieves the calling OS thread's value for [k].
    @param k Target open ['a key].
    @return [Ok (Some v)] when set, [Ok None] when unset, or [Error err]. *)
let get k =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Tls" ~operation:"Tls.get" k.box
  in
  let rc, slot_id = Ffi_bridge.tls_get k.box in
  let* () = Error.check_c_rc ~operation:"abstract_http_tls_get" rc in
  if slot_id = 0 then Ok None
  else
    Ffi_bridge.Registry.find ~resource:"Tls" ~operation:"Tls.get" k.id slot_id

(** Bracketed helper creating a ['a key], running [f], and deleting [k]
    unconditionally.
    @param destructor Optional per-thread exit destructor.
    @param f Computation receiving the open ['a key].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
let with_key ?destructor f =
  protect ~acquire:(fun () -> key_create ?destructor ()) ~release:key_delete f

(** Diagnostic test helper binding a raw [Ffi_bridge.Registry] integer [slot_id]
    directly onto [k].
    @param slot_id Raw registry slot identifier (`>= 0`).
    @param k Target open ['a key].
    @return [Ok ()] or [Error err]. *)
let test_bind_raw_slot slot_id k =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Tls" ~operation:"Tls.test_bind_raw_slot"
      k.box
  in
  if slot_id < 0 then
    Error
      (Error.make ~operation:"Tls.test_bind_raw_slot"
         (Invalid_value { field = "slot_id"; reason = "must be non-negative" }))
  else
    Error.check_c_rc ~operation:"abstract_http_tls_set"
      (Ffi_bridge.tls_set k.box slot_id)
