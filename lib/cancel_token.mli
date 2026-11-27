(** Lock-free cross-domain cooperative cancellation token pairing an OCaml 5.5
    [bool Atomic.t] with a C-pinned [volatile int] flag. *)

(** Abstract cross-domain cooperative cancellation token. *)
type t

(** Allocates an initially un-canceled [Cancel_token.t].
    @param () Unit argument.
    @return [Ok token] or [Error Out_of_memory]. *)
val create : unit -> (t, Error.t) result

(** Marks [tok] as canceled across both OCaml [Atomic] and C [volatile int]
    memory (safe to call from any OCaml 5.5 [Domain]).
    @param tok Cancellation token to trigger.
    @return [Ok ()] or [Error Closed_handle]. *)
val cancel : t -> (unit, Error.t) result

(** Resets [tok] back to the un-canceled state (`false` / `0`).
    @param tok Cancellation token to reset.
    @return [Ok ()] or [Error Closed_handle]. *)
val reset : t -> (unit, Error.t) result

(** Lock-free query checking whether [tok] has been canceled.
    @param tok Cancellation token to inspect.
    @return [true] if canceled, [false] otherwise. *)
val is_canceled : t -> bool

(** Checks whether [tok]'s C slot has been closed.
    @param tok Cancellation token to inspect.
    @return [true] if closed, [false] if open. *)
val is_closed : t -> bool

(** Idempotently releases the pinned C cancellation slot backing [tok].
    @param tok Cancellation token to close.
    @return [Ok ()] or [Error err]. *)
val close : t -> (unit, Error.t) result

(** Bracketed helper allocating a [Cancel_token.t], running [f], and closing
    unconditionally.
    @param f Computation receiving the open [Cancel_token.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
val with_token : (t -> ('a, Error.t) result) -> ('a, Error.t) result

(** Internal accessor returning the C [cancel_flag_box] when open.
    @param tok Cancellation token.
    @return [Ok flag_box] or [Error Closed_handle]. *)
val to_raw_box : t -> (Ffi_bridge.cancel_flag_box, Error.t) result
