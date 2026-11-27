(** OCaml 5.5 algebraic [Effect.Deep] fiber scheduler multiplexing cooperative
    HTTP futures and timers over [Event_loop.t] with zero external dependencies. *)

(** Algebraic effects handled by [Effects.run]. *)
type _ Effect.t +=
  | Await_future : Future.t -> (Response.snapshot, Error.t) result Effect.t  (** Suspend current fiber until [Future.t] completes and yield its [Response.snapshot]. *)
  | Sleep : Types.Timeout_ms.t -> (unit, Error.t) result Effect.t  (** Suspend current fiber for [Timeout_ms.t] via [Event_loop.add_timer]. *)
  | Yield_fiber : unit Effect.t  (** Cooperatively yield execution to other ready fibers. *)

(** Performs [Await_future fut] inside a fiber scheduled by [Effects.run].
    @param fut Open deferred [Future.t] handle.
    @return [Ok snapshot] or [Error err]. *)
val await_future : Future.t -> (Response.snapshot, Error.t) result

(** Performs [Sleep timeout] inside a fiber scheduled by [Effects.run].
    @param timeout Validated sleep duration in milliseconds.
    @return [Ok ()] or [Error err]. *)
val sleep : Types.Timeout_ms.t -> (unit, Error.t) result

(** Performs [Yield_fiber] inside a fiber scheduled by [Effects.run].
    @param () Unit argument.
    @return [()]. *)
val yield_fiber : unit -> unit

(** Runs [fibers] cooperatively on [loop] using OCaml 5.5 deep effect handlers,
    driving [Event_loop.tick] until every fiber completes.
    @param loop Open [Event_loop.t] reactor.
    @param fibers Ordered list of fiber thunks `(unit -> ('a, Error.t) result)`.
    @return [Ok ordered_results] matching [fibers] order, or the first [Error]
    encountered. *)
val run :
  Event_loop.t ->
  (unit -> ('a, Error.t) result) list ->
  ('a list, Error.t) result
