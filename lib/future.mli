(** Deferred asynchronous HTTP response handle wrapping [struct HttpFuture]. *)

(** Non-blocking poll result for a deferred [Future.t]. *)
type poll_state =
  [ `Pending  (** Transfer is still in flight on its modality reactor/pool. *)
  | `Completed of Response.t  (** Transfer succeeded and yielded [Response.t]. *)
  ]

(** Abstract handle to a C [HttpFuture] structure. *)
type t

(** Allocates an unscheduled [Future.t] handle.
    @param () Unit argument.
    @return [Ok future] or [Error Out_of_memory]. *)
val create : unit -> (t, Error.t) result

(** Idempotently closes and releases [fut].
    @param fut Future handle to close.
    @return [Ok ()] or [Error err]. *)
val close : t -> (unit, Error.t) result

(** Checks whether [fut] has been closed.
    @param fut Future handle to inspect.
    @return [true] when closed. *)
val is_closed : t -> bool

(** Bracketed helper running [f] on [fut] and closing it unconditionally.
    @param fut Acquired future handle.
    @param f Computation using [fut].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
val with_future : t -> (t -> ('a, Error.t) result) -> ('a, Error.t) result

(** Queries whether [fut] has completed (successfully or with an error).
    @param fut Future handle to inspect.
    @return [Ok true] when ready, [Ok false] when pending, or [Error Closed_handle]. *)
val is_ready : t -> (bool, Error.t) result

(** Polls [fut] without blocking; transfers ownership of the completed
    [Response.t] once ready.
    @param fut Future handle to poll.
    @return [Ok `Pending], [Ok (`Completed res)], or [Error err]. *)
val poll : t -> (poll_state, Error.t) result

(** Blocks (with the OCaml 5.5 runtime lock released) until [fut] completes and
    returns its owned [Response.t].
    @param fut Future handle to await.
    @return [Ok res] or [Error err]. *)
val await : t -> (Response.t, Error.t) result

(** Marks [fut] as canceled and wakes any waiting thread (`http_future_cancel`).
    @param fut Future handle to cancel.
    @return [Ok ()] or [Error err]. *)
val cancel : t -> (unit, Error.t) result

(** Internal constructor wrapping an [Ffi_bridge.future_box].
    @param box Raw future custom-block handle.
    @return Wrapped [Future.t]. *)
val of_raw_box : Ffi_bridge.future_box -> t
