(** Implementation of cross-domain [Cancel_token] over [Atomic.t] and a
    C-pinned [volatile int] flag. *)

open Result_syntax

(** Paired OCaml [Atomic.t] and boxed C [volatile int] slot. *)
type t = {
  flag_atomic : bool Atomic.t;  (** Lock-free OCaml 5.5 cancellation state. *)
  flag_box : Ffi_bridge.cancel_flag_box;  (** Pinned C [volatile int *] handle. *)
}

(** Allocates an initially un-canceled [Cancel_token.t].
    @param () Unit argument.
    @return [Ok token] or [Error Out_of_memory]. *)
let create () =
  let+ flag_box =
    Ffi_bridge.unwrap_created ~operation:"Cancel_token.create"
      (Ffi_bridge.cancel_flag_create (Ffi_bridge.current_domain_id ()))
  in
  { flag_atomic = Atomic.make false; flag_box }

(** Marks [tok] as canceled across both OCaml and C memory.
    @param tok Cancellation token to trigger.
    @return [Ok ()] or [Error Closed_handle]. *)
let cancel tok =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Cancel_token"
      ~operation:"Cancel_token.cancel" tok.flag_box
  in
  Atomic.set tok.flag_atomic true;
  Error.check_c_rc ~operation:"Cancel_token.cancel"
    (Ffi_bridge.cancel_flag_set tok.flag_box 1)

(** Resets [tok] back to the un-canceled state (`false` / `0`).
    @param tok Cancellation token to reset.
    @return [Ok ()] or [Error Closed_handle]. *)
let reset tok =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Cancel_token"
      ~operation:"Cancel_token.reset" tok.flag_box
  in
  Atomic.set tok.flag_atomic false;
  Error.check_c_rc ~operation:"Cancel_token.reset"
    (Ffi_bridge.cancel_flag_set tok.flag_box 0)

(** Lock-free query checking whether [tok] has been canceled.
    @param tok Cancellation token to inspect.
    @return [true] if canceled, [false] otherwise. *)
let is_canceled tok =
  if Atomic.get tok.flag_atomic then true
  else if Ffi_bridge.box_is_closed tok.flag_box then false
  else
    let _rc, v = Ffi_bridge.cancel_flag_get tok.flag_box in
    v <> 0

(** Checks whether [tok]'s C slot has been closed.
    @param tok Cancellation token to inspect.
    @return [true] if closed, [false] if open. *)
let is_closed tok = Ffi_bridge.box_is_closed tok.flag_box

(** Idempotently releases the pinned C cancellation slot backing [tok].
    @param tok Cancellation token to close.
    @return [Ok ()] or [Error err]. *)
let close tok =
  Ffi_bridge.close_box ~operation:"Cancel_token.close" tok.flag_box

(** Bracketed helper allocating a [Cancel_token.t], running [f], and closing
    unconditionally.
    @param f Computation receiving the open [Cancel_token.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
let with_token f = Result_syntax.protect ~acquire:create ~release:close f

(** Internal accessor returning the C [cancel_flag_box] when open.
    @param tok Cancellation token.
    @return [Ok flag_box] or [Error Closed_handle]. *)
let to_raw_box tok =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Cancel_token"
      ~operation:"Cancel_token.to_raw_box" tok.flag_box
  in
  Ok tok.flag_box
