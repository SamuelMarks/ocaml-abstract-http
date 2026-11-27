(** Platform-agnostic OS mutexes, condition variables, and worker thread pools
    wrapping [thread_pool.h]. *)

open Result_syntax

(** Native OS mutual-exclusion lock (`struct AbstractHttpMutex`). *)
module Mutex_handle = struct
  (** Boxed mutex handle wrapper. *)
  type t = {
    box : Ffi_bridge.mutex_box;  (** Underlying C mutex custom block. *)
  }

  (** Allocates and initializes an OS mutex (`abstract_http_mutex_init`).
      @param () Unit argument.
      @return [Ok mtx] or [Error err]. *)
  let init () =
    let dom = Ffi_bridge.current_domain_id () in
    let+ box =
      Ffi_bridge.unwrap_created ~operation:"Thread_pool.Mutex_handle.init"
        (Ffi_bridge.mutex_create dom)
    in
    { box }

  (** Idempotently destroys and closes [mtx].
      @param mtx Mutex handle to close.
      @return [Ok ()] or [Error err]. *)
  let close mtx =
    Ffi_bridge.close_box ~operation:"Thread_pool.Mutex_handle.close" mtx.box

  (** Checks whether [mtx] has been closed.
      @param mtx Mutex handle to inspect.
      @return [true] when closed. *)
  let is_closed mtx = Ffi_bridge.box_is_closed mtx.box

  (** Internal accessor returning the underlying [Ffi_bridge.mutex_box].
      @param mtx Mutex handle.
      @return [Ok mutex_box] or [Error Closed_handle]. *)
  let to_raw_box mtx =
    let+ () =
      Ffi_bridge.ensure_open ~resource:"Mutex_handle"
        ~operation:"Thread_pool.Mutex_handle.to_raw_box" mtx.box
    in
    mtx.box

  (** Acquires [mtx] with the OCaml 5.5 runtime lock released.
      @param mtx Mutex handle to lock.
      @return [Ok ()] or [Error err]. *)
  let lock mtx =
    let* () =
      Ffi_bridge.ensure_open ~resource:"Mutex_handle"
        ~operation:"Thread_pool.Mutex_handle.lock" mtx.box
    in
    Error.check_c_rc ~operation:"abstract_http_mutex_lock"
      (Ffi_bridge.mutex_lock mtx.box)

  (** Releases [mtx].
      @param mtx Mutex handle to unlock.
      @return [Ok ()] or [Error err]. *)
  let unlock mtx =
    let* () =
      Ffi_bridge.ensure_open ~resource:"Mutex_handle"
        ~operation:"Thread_pool.Mutex_handle.unlock" mtx.box
    in
    Error.check_c_rc ~operation:"abstract_http_mutex_unlock"
      (Ffi_bridge.mutex_unlock mtx.box)

  (** Acquires [mtx], runs [f ()], and unlocks [mtx] unconditionally.
      @param mtx Open mutex handle.
      @param f Critical-section computation.
      @return Result of [f] combined with [unlock] via [Error.keep_first]. *)
  let with_lock mtx f =
    let* () = lock mtx in
    let primary = f () in
    let cleanup = unlock mtx in
    Error.keep_first primary cleanup

  (** Bracketed helper allocating a [Mutex_handle.t], running [f], and closing
      unconditionally.
      @param f Computation receiving the open [Mutex_handle.t].
      @return Result of [f] combined with cleanup via [Error.keep_first]. *)
  let with_mutex f = protect ~acquire:init ~release:close f
end

(** Native OS condition variable (`struct AbstractHttpCond`). *)
module Cond_handle = struct
  (** Boxed condition variable handle wrapper. *)
  type t = {
    box : Ffi_bridge.cond_box;  (** Underlying C condition custom block. *)
  }

  (** Allocates and initializes an OS condition variable.
      @param () Unit argument.
      @return [Ok cond] or [Error err]. *)
  let init () =
    let dom = Ffi_bridge.current_domain_id () in
    let+ box =
      Ffi_bridge.unwrap_created ~operation:"Thread_pool.Cond_handle.init"
        (Ffi_bridge.cond_create dom)
    in
    { box }

  (** Idempotently destroys and closes [cond].
      @param cond Condition variable handle to close.
      @return [Ok ()] or [Error err]. *)
  let close cond =
    Ffi_bridge.close_box ~operation:"Thread_pool.Cond_handle.close" cond.box

  (** Checks whether [cond] has been closed.
      @param cond Condition variable handle to inspect.
      @return [true] when closed. *)
  let is_closed cond = Ffi_bridge.box_is_closed cond.box

  (** Atomically releases [mtx] and waits on [cond] with the OCaml 5.5 runtime
      lock released.
      @param mtx Locked [Mutex_handle.t] associated with [cond].
      @param cond Condition variable handle.
      @return [Ok ()] or [Error err]. *)
  let wait mtx cond =
    let* () =
      Ffi_bridge.ensure_open ~resource:"Cond_handle"
        ~operation:"Thread_pool.Cond_handle.wait" cond.box
    in
    let* mbox = Mutex_handle.to_raw_box mtx in
    Error.check_c_rc ~operation:"abstract_http_cond_wait"
      (Ffi_bridge.cond_wait cond.box mbox)

  (** Wakes at least one thread waiting on [cond].
      @param cond Condition variable handle.
      @return [Ok ()] or [Error err]. *)
  let signal cond =
    let* () =
      Ffi_bridge.ensure_open ~resource:"Cond_handle"
        ~operation:"Thread_pool.Cond_handle.signal" cond.box
    in
    Error.check_c_rc ~operation:"abstract_http_cond_signal"
      (Ffi_bridge.cond_signal cond.box)

  (** Wakes all threads waiting on [cond].
      @param cond Condition variable handle.
      @return [Ok ()] or [Error err]. *)
  let broadcast cond =
    let* () =
      Ffi_bridge.ensure_open ~resource:"Cond_handle"
        ~operation:"Thread_pool.Cond_handle.broadcast" cond.box
    in
    Error.check_c_rc ~operation:"abstract_http_cond_broadcast"
      (Ffi_bridge.cond_broadcast cond.box)

  (** Bracketed helper allocating a [Cond_handle.t], running [f], and closing
      unconditionally.
      @param f Computation receiving the open [Cond_handle.t].
      @return Result of [f] combined with cleanup via [Error.keep_first]. *)
  let with_cond f = protect ~acquire:init ~release:close f
end

(** Native OS or externally-backed worker thread pool
    (`struct AbstractHttpThreadPool`). *)
module Pool = struct
  (** Boxed worker thread pool handle wrapper. *)
  type t = {
    box : Ffi_bridge.thread_pool_box;  (** Underlying C thread pool custom block. *)
  }

  (** Allocates a worker thread pool with [num_threads] OS threads.
      @param num_threads Number of worker threads (`>= 1`).
      @return [Ok pool] or [Error err]. *)
  let init ~num_threads =
    if num_threads < 1 then
      Error
        (Error.make ~operation:"Thread_pool.Pool.init"
           (Invalid_value
              { field = "num_threads"; reason = "must be at least 1" }))
    else
      let dom = Ffi_bridge.current_domain_id () in
      let+ box =
        Ffi_bridge.unwrap_created ~operation:"Thread_pool.Pool.init"
          (Ffi_bridge.thread_pool_create dom num_threads)
      in
      { box }

  (** Allocates an externally-dispatched thread pool whose [push_gate] hook is
      invoked prior to executing each queued task.
      @param push_gate Gate callback `(unit -> (unit, Error.t) result)`.
      @return [Ok pool] or [Error err]. *)
  let init_external ~push_gate =
    let dom = Ffi_bridge.current_domain_id () in
    let wire () = Ffi_bridge.encode_cb_result (fun () -> 0) (push_gate ()) in
    let+ box =
      Ffi_bridge.unwrap_created ~operation:"Thread_pool.Pool.init_external"
        (Ffi_bridge.thread_pool_create_external dom wire)
    in
    { box }

  (** Idempotently joins worker threads and closes [pool].
      @param pool Thread pool handle to close.
      @return [Ok ()] or [Error err]. *)
  let close pool =
    Ffi_bridge.close_box ~operation:"Thread_pool.Pool.close" pool.box

  (** Checks whether [pool] has been closed.
      @param pool Thread pool handle to inspect.
      @return [true] when closed. *)
  let is_closed pool = Ffi_bridge.box_is_closed pool.box

  (** Enqueues an OCaml task closure onto [pool].
      @param task Task closure `(unit -> (unit, Error.t) result)`.
      @param pool Target thread pool handle.
      @return [Ok ()] or [Error err]. *)
  let push task pool =
    let* () =
      Ffi_bridge.ensure_open ~resource:"Thread_pool"
        ~operation:"Thread_pool.Pool.push" pool.box
    in
    let wire () = Ffi_bridge.encode_cb_result (fun () -> 0) (task ()) in
    Error.check_c_rc ~operation:"abstract_http_thread_pool_push"
      (Ffi_bridge.thread_pool_push pool.box wire)

  (** Attaches or detaches [pool_opt] on [client] (`client->thread_pool`).
      @param pool_opt Optional open [Pool.t] (`None` detaches).
      @param client Target [Client.t].
      @return [Ok ()] or [Error err]. *)
  let attach_to_client pool_opt client =
    let* cbox = Client.to_raw_box client in
    let* raw_opt =
      match pool_opt with
      | None -> Ok None
      | Some p ->
          let+ () =
            Ffi_bridge.ensure_open ~resource:"Thread_pool"
              ~operation:"Thread_pool.Pool.attach_to_client" p.box
          in
          Some p.box
    in
    Error.check_c_rc ~operation:"cah_ocaml_client_set_thread_pool"
      (Ffi_bridge.client_set_thread_pool cbox raw_opt)

  (** Bracketed helper allocating a [Pool.t], running [f], and closing
      unconditionally.
      @param num_threads Number of worker threads (`>= 1`).
      @param f Computation receiving the open [Pool.t].
      @return Result of [f] combined with cleanup via [Error.keep_first]. *)
  let with_pool ~num_threads f =
    protect ~acquire:(fun () -> init ~num_threads) ~release:close f
end
