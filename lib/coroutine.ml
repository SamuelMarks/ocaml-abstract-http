(** Cooperative C stackful/pthread coroutines and custom runtime hooks wrapping
    [coroutine.h]. *)

open Result_syntax

(** Pluggable global coroutine runtime hooks (`struct AbstractHttpCoroutineHooks`). *)
module Hooks = struct
  (** Custom coroutine backend callback table. *)
  type t = {
    init : stack_size:int -> (int, Error.t) result;  (** Allocate external coroutine returning integer ID. *)
    free : int -> (unit, Error.t) result;  (** Destroy external coroutine by ID. *)
    resume : int -> (bool, Error.t) result;  (** Resume external coroutine (`true` runs C entry callback). *)
    yield : unit -> (unit, Error.t) result;  (** Suspend active external coroutine. *)
    is_done : int -> (bool, Error.t) result;  (** Query completion of external coroutine by ID. *)
  }
end

(** Installs or clears custom global coroutine hooks.
    @param hooks_opt [Some hooks] to install, or [None] to reset.
    @return [Ok ()] or [Error err]. *)
let set_hooks hooks_opt =
  let wire_opt =
    match hooks_opt with
    | None -> None
    | Some (h : Hooks.t) ->
        let w_init sz =
          Ffi_bridge.encode_cb_result (fun id -> id) (h.init ~stack_size:sz)
        in
        let w_free id =
          Ffi_bridge.encode_cb_result (fun () -> 0) (h.free id)
        in
        let w_resume id =
          Ffi_bridge.encode_cb_result
            (fun run -> if run then 1 else 0)
            (h.resume id)
        in
        let w_yield () =
          Ffi_bridge.encode_cb_result (fun () -> 0) (h.yield ())
        in
        let w_done id =
          Ffi_bridge.encode_cb_result
            (fun d -> if d then 1 else 0)
            (h.is_done id)
        in
        Some (w_init, w_free, w_resume, w_yield, w_done)
  in
  Error.check_c_rc ~operation:"abstract_http_coroutine_set_hooks"
    (Ffi_bridge.coroutine_set_hooks wire_opt)

(** Boxed coroutine handle wrapper. *)
type t = {
  box : Ffi_bridge.coroutine_box;  (** Underlying C coroutine custom block. *)
}

(** Allocates and initializes a coroutine (`abstract_http_coroutine_init`).
    @param stack_size Optional stack size in bytes (`0` uses platform default).
    @param entry Entry-point closure executed when resumed.
    @return [Ok coro] or [Error err]. *)
let init ?(stack_size = 0) entry =
  if stack_size < 0 then
    Error
      (Error.make ~operation:"Coroutine.init"
         (Invalid_value
            { field = "stack_size"; reason = "must be non-negative" }))
  else
    let dom = Ffi_bridge.current_domain_id () in
    let wire () = Ffi_bridge.encode_cb_result (fun () -> 0) (entry ()) in
    let+ box =
      Ffi_bridge.unwrap_created ~operation:"Coroutine.init"
        (Ffi_bridge.coroutine_create dom stack_size wire)
    in
    { box }

(** Idempotently closes and releases [co].
    @param co Coroutine handle to close.
    @return [Ok ()] or [Error err]. *)
let close co = Ffi_bridge.close_box ~operation:"Coroutine.close" co.box

(** Checks whether [co] has been closed.
    @param co Coroutine handle to inspect.
    @return [true] when closed. *)
let is_closed co = Ffi_bridge.box_is_closed co.box

(** Resumes execution of [co] with the OCaml 5.5 runtime lock released.
    @param co Coroutine handle to resume.
    @return [Ok ()] or [Error err]. *)
let resume co =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Coroutine" ~operation:"Coroutine.resume"
      co.box
  in
  Error.check_c_rc ~operation:"abstract_http_coroutine_resume"
    (Ffi_bridge.coroutine_resume co.box)

(** Cooperatively yields control from the currently executing coroutine.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let yield () =
  Error.check_c_rc ~operation:"abstract_http_coroutine_yield"
    (Ffi_bridge.coroutine_yield ())

(** Queries whether [co] has completed execution.
    @param co Coroutine handle to inspect.
    @return [Ok true] when finished, [Ok false] when suspended, or [Error err]. *)
let is_done co =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Coroutine" ~operation:"Coroutine.is_done"
      co.box
  in
  let rc, flag = Ffi_bridge.coroutine_is_done co.box in
  let+ () = Error.check_c_rc ~operation:"abstract_http_coroutine_is_done" rc in
  flag

(** Bracketed helper allocating a [Coroutine.t], running [f], and closing
    unconditionally.
    @param stack_size Optional stack size in bytes.
    @param entry Coroutine entry closure.
    @param f Computation receiving the open [Coroutine.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
let with_coroutine ?stack_size entry f =
  protect ~acquire:(fun () -> init ?stack_size entry) ~release:close f
