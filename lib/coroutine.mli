(** Cooperative C stackful/pthread coroutines and custom runtime hooks wrapping
    [coroutine.h]. *)

(** Pluggable global coroutine runtime hooks (`struct AbstractHttpCoroutineHooks`). *)
module Hooks : sig
  (** Custom coroutine backend callback table. *)
  type t = {
    init : stack_size:int -> (int, Error.t) result;  (** Allocate external coroutine returning integer ID. *)
    free : int -> (unit, Error.t) result;  (** Destroy external coroutine by ID. *)
    resume : int -> (bool, Error.t) result;  (** Resume external coroutine (`true` runs C entry callback). *)
    yield : unit -> (unit, Error.t) result;  (** Suspend active external coroutine. *)
    is_done : int -> (bool, Error.t) result;  (** Query completion of external coroutine by ID. *)
  }
end

(** Installs or clears custom global coroutine hooks
    (`abstract_http_coroutine_set_hooks`).
    @param hooks_opt [Some hooks] to install custom hooks, or [None] to restore
    native C coroutines.
    @return [Ok ()] or [Error err]. *)
val set_hooks : Hooks.t option -> (unit, Error.t) result

(** Abstract handle to a C [AbstractHttpCoroutine]. *)
type t

(** Allocates and initializes a coroutine (`abstract_http_coroutine_init`).
    @param stack_size Optional stack size in bytes (`0` uses platform default).
    @param entry Entry-point closure executed when resumed.
    @return [Ok coro] or [Error err]. *)
val init :
  ?stack_size:int -> (unit -> (unit, Error.t) result) -> (t, Error.t) result

(** Idempotently closes and releases [co] (`abstract_http_coroutine_free`).
    @param co Coroutine handle to close.
    @return [Ok ()] or [Error err]. *)
val close : t -> (unit, Error.t) result

(** Checks whether [co] has been closed.
    @param co Coroutine handle to inspect.
    @return [true] when closed. *)
val is_closed : t -> bool

(** Resumes execution of [co] with the OCaml 5.5 runtime lock released
    (`abstract_http_coroutine_resume`).
    @param co Coroutine handle to resume.
    @return [Ok ()] or [Error err]. *)
val resume : t -> (unit, Error.t) result

(** Cooperatively yields control from the currently executing coroutine back to
    its caller (`abstract_http_coroutine_yield`).
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
val yield : unit -> (unit, Error.t) result

(** Queries whether [co] has completed execution
    (`abstract_http_coroutine_is_done`).
    @param co Coroutine handle to inspect.
    @return [Ok true] when finished, [Ok false] when suspended, or [Error err]. *)
val is_done : t -> (bool, Error.t) result

(** Bracketed helper allocating a [Coroutine.t], running [f], and closing
    unconditionally.
    @param stack_size Optional stack size in bytes.
    @param entry Coroutine entry closure.
    @param f Computation receiving the open [Coroutine.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
val with_coroutine :
  ?stack_size:int ->
  (unit -> (unit, Error.t) result) ->
  (t -> ('a, Error.t) result) ->
  ('a, Error.t) result
