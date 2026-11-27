(** Platform-agnostic OS mutexes, condition variables, and worker thread pools
    wrapping [thread_pool.h]. *)

(** Native OS mutual-exclusion lock (`struct AbstractHttpMutex`). *)
module Mutex_handle : sig
  (** Abstract handle to a C [AbstractHttpMutex]. *)
  type t

  (** Allocates and initializes an OS mutex (`abstract_http_mutex_init`).
      @param () Unit argument.
      @return [Ok mtx] or [Error err]. *)
  val init : unit -> (t, Error.t) result

  (** Idempotently destroys and closes [mtx].
      @param mtx Mutex handle to close.
      @return [Ok ()] or [Error err]. *)
  val close : t -> (unit, Error.t) result

  (** Checks whether [mtx] has been closed.
      @param mtx Mutex handle to inspect.
      @return [true] when closed. *)
  val is_closed : t -> bool

  (** Acquires [mtx] with the OCaml 5.5 runtime lock released
      (`abstract_http_mutex_lock`).
      @param mtx Mutex handle to lock.
      @return [Ok ()] or [Error err]. *)
  val lock : t -> (unit, Error.t) result

  (** Releases [mtx] (`abstract_http_mutex_unlock`).
      @param mtx Mutex handle to unlock.
      @return [Ok ()] or [Error err]. *)
  val unlock : t -> (unit, Error.t) result

  (** Acquires [mtx], runs [f ()], and unlocks [mtx] unconditionally.
      @param mtx Open mutex handle.
      @param f Critical-section computation.
      @return Result of [f] combined with [unlock] via [Error.keep_first]. *)
  val with_lock : t -> (unit -> ('a, Error.t) result) -> ('a, Error.t) result

  (** Bracketed helper allocating a [Mutex_handle.t], running [f], and closing
      unconditionally.
      @param f Computation receiving the open [Mutex_handle.t].
      @return Result of [f] combined with cleanup via [Error.keep_first]. *)
  val with_mutex : (t -> ('a, Error.t) result) -> ('a, Error.t) result

  (** Internal accessor returning the underlying [Ffi_bridge.mutex_box].
      @param mtx Mutex handle.
      @return [Ok mutex_box] or [Error Closed_handle]. *)
  val to_raw_box : t -> (Ffi_bridge.mutex_box, Error.t) result
end

(** Native OS condition variable (`struct AbstractHttpCond`). *)
module Cond_handle : sig
  (** Abstract handle to a C [AbstractHttpCond]. *)
  type t

  (** Allocates and initializes an OS condition variable
      (`abstract_http_cond_init`).
      @param () Unit argument.
      @return [Ok cond] or [Error err]. *)
  val init : unit -> (t, Error.t) result

  (** Idempotently destroys and closes [cond].
      @param cond Condition variable handle to close.
      @return [Ok ()] or [Error err]. *)
  val close : t -> (unit, Error.t) result

  (** Checks whether [cond] has been closed.
      @param cond Condition variable handle to inspect.
      @return [true] when closed. *)
  val is_closed : t -> bool

  (** Atomically releases [mtx] and waits on [cond] with the OCaml 5.5 runtime
      lock released (`abstract_http_cond_wait`).
      @param mtx Locked [Mutex_handle.t] associated with [cond].
      @param cond Condition variable handle.
      @return [Ok ()] or [Error err]. *)
  val wait : Mutex_handle.t -> t -> (unit, Error.t) result

  (** Wakes at least one thread waiting on [cond] (`abstract_http_cond_signal`).
      @param cond Condition variable handle.
      @return [Ok ()] or [Error err]. *)
  val signal : t -> (unit, Error.t) result

  (** Wakes all threads waiting on [cond] (`abstract_http_cond_broadcast`).
      @param cond Condition variable handle.
      @return [Ok ()] or [Error err]. *)
  val broadcast : t -> (unit, Error.t) result

  (** Bracketed helper allocating a [Cond_handle.t], running [f], and closing
      unconditionally.
      @param f Computation receiving the open [Cond_handle.t].
      @return Result of [f] combined with cleanup via [Error.keep_first]. *)
  val with_cond : (t -> ('a, Error.t) result) -> ('a, Error.t) result
end

(** Native OS or externally-backed worker thread pool
    (`struct AbstractHttpThreadPool`). *)
module Pool : sig
  (** Abstract handle to a C [AbstractHttpThreadPool]. *)
  type t

  (** Allocates a worker thread pool with [num_threads] OS threads
      (`abstract_http_thread_pool_init`).
      @param num_threads Number of worker threads (`>= 1`).
      @return [Ok pool] or [Error err]. *)
  val init : num_threads:int -> (t, Error.t) result

  (** Allocates an externally-dispatched thread pool whose [push_gate] hook is
      invoked prior to executing each queued task
      (`abstract_http_thread_pool_init_external`).
      @param push_gate Gate callback `(unit -> (unit, Error.t) result)`.
      @return [Ok pool] or [Error err]. *)
  val init_external :
    push_gate:(unit -> (unit, Error.t) result) -> (t, Error.t) result

  (** Idempotently joins worker threads and closes [pool]
      (`abstract_http_thread_pool_free`).
      @param pool Thread pool handle to close.
      @return [Ok ()] or [Error err]. *)
  val close : t -> (unit, Error.t) result

  (** Checks whether [pool] has been closed.
      @param pool Thread pool handle to inspect.
      @return [true] when closed. *)
  val is_closed : t -> bool

  (** Enqueues an OCaml task closure onto [pool]
      (`abstract_http_thread_pool_push`). Foreign worker threads automatically
      register with the OCaml 5.5 runtime before invoking [task].
      @param task Task closure `(unit -> (unit, Error.t) result)`.
      @param pool Target thread pool handle.
      @return [Ok ()] or [Error err]. *)
  val push : (unit -> (unit, Error.t) result) -> t -> (unit, Error.t) result

  (** Attaches or detaches [pool_opt] on [client] (`client->thread_pool`).
      @param pool_opt Optional open [Pool.t] (`None` detaches).
      @param client Target [Client.t].
      @return [Ok ()] or [Error err]. *)
  val attach_to_client : t option -> Client.t -> (unit, Error.t) result

  (** Bracketed helper allocating a [Pool.t], running [f], and closing
      unconditionally.
      @param num_threads Number of worker threads (`>= 1`).
      @param f Computation receiving the open [Pool.t].
      @return Result of [f] combined with cleanup via [Error.keep_first]. *)
  val with_pool :
    num_threads:int -> (t -> ('a, Error.t) result) -> ('a, Error.t) result
end
