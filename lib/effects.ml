(** OCaml 5.5 algebraic [Effect.Deep] fiber scheduler multiplexing cooperative
    HTTP futures and timers over [Event_loop.t] with zero external dependencies. *)

open Result_syntax

(** Algebraic effects handled by [Effects.run]. *)
type _ Effect.t +=
  | Await_future : Future.t -> (Response.snapshot, Error.t) result Effect.t  (** Suspend current fiber until [Future.t] completes and yield its [Response.snapshot]. *)
  | Sleep : Types.Timeout_ms.t -> (unit, Error.t) result Effect.t  (** Suspend current fiber for [Timeout_ms.t] via [Event_loop.add_timer]. *)
  | Yield_fiber : unit Effect.t  (** Cooperatively yield execution to other ready fibers. *)

(** Performs [Await_future fut] inside a fiber scheduled by [Effects.run].
    @param fut Open deferred [Future.t] handle.
    @return [Ok snapshot] or [Error err]. *)
let await_future fut = Effect.perform (Await_future fut)

(** Performs [Sleep timeout] inside a fiber scheduled by [Effects.run].
    @param timeout Validated sleep duration in milliseconds.
    @return [Ok ()] or [Error err]. *)
let sleep timeout = Effect.perform (Sleep timeout)

(** Performs [Yield_fiber] inside a fiber scheduled by [Effects.run].
    @param () Unit argument.
    @return [()]. *)
let yield_fiber () = Effect.perform Yield_fiber

(** Runs [fibers] cooperatively on [loop] using OCaml 5.5 deep effect handlers.
    @param loop Open [Event_loop.t] reactor.
    @param fibers Ordered list of fiber thunks `(unit -> ('a, Error.t) result)`.
    @return [Ok ordered_results] or first [Error]. *)
let run (type a) loop (fibers : (unit -> (a, Error.t) result) list) :
    (a list, Error.t) result =
  if Event_loop.is_closed loop then
    Error
      (Error.make ~operation:"Effects.run"
         (Closed_handle { resource = "Event_loop" }))
  else
    match fibers with
    | [] -> Ok []
    | _ ->
        let n = List.length fibers in
        let default_err : (a, Error.t) result =
          Error (Error.make ~operation:"Effects.run" Error.Canceled)
        in
        let outcomes = Array.make n default_err in
        let ready : (unit -> unit) Queue.t = Queue.create () in
        let waiting_futures :
            (Future.t * ((Response.snapshot, Error.t) result -> unit)) list ref
            =
          ref []
        in
        let pending_timers = ref 0 in
        let spawn_fiber idx thunk =
          let handler : ((a, Error.t) result, unit) Effect.Deep.handler =
            {
              retc = (fun r -> outcomes.(idx) <- r);
              exnc =
                (fun exn ->
                  outcomes.(idx) <-
                    Error
                      (Error.make ~operation:"Effects.run"
                         (Callback_failed
                            {
                              callback = "fiber";
                              detail = Printexc.to_string exn;
                            })));
              effc =
                (fun (type b) (eff : b Effect.t) ->
                  match eff with
                  | Yield_fiber ->
                      Some
                        (fun (k : (b, unit) Effect.Deep.continuation) ->
                          Queue.add (fun () -> Effect.Deep.continue k ()) ready)
                  | Sleep timeout ->
                      Some
                        (fun (k : (b, unit) Effect.Deep.continuation) ->
                          incr pending_timers;
                          match
                            Event_loop.add_timer ~timeout
                              (fun _tid ->
                                decr pending_timers;
                                Queue.add
                                  (fun () -> Effect.Deep.continue k (Ok ()))
                                  ready;
                                Ok ())
                              loop
                          with
                          | Ok _tid -> ()
                          | Error e ->
                              decr pending_timers;
                              Queue.add
                                (fun () -> Effect.Deep.continue k (Error e))
                                ready)
                  | Await_future fut ->
                      Some
                        (fun (k : (b, unit) Effect.Deep.continuation) ->
                          waiting_futures :=
                            (fut, fun res -> Effect.Deep.continue k res)
                            :: !waiting_futures)
                  | _ -> None);
            }
          in
          Queue.add
            (fun () -> Effect.Deep.match_with thunk () handler)
            ready
        in
        List.iteri spawn_fiber fibers;
        let poll_waiting_futures () =
          let current = List.rev !waiting_futures in
          waiting_futures := [];
          List.iter
            (fun (fut, resume) ->
              match Future.poll fut with
              | Ok `Pending -> waiting_futures := (fut, resume) :: !waiting_futures
              | Ok (`Completed resp) ->
                  let snap_res =
                    Response.with_response resp Response.to_snapshot
                  in
                  Queue.add (fun () -> resume snap_res) ready
              | Error e -> Queue.add (fun () -> resume (Error e)) ready)
            current
        in
        let rec drive () =
          while not (Queue.is_empty ready) do
            let step = Queue.take ready in
            step ()
          done;
          poll_waiting_futures ();
          if not (Queue.is_empty ready) then drive ()
          else if !waiting_futures = [] && !pending_timers = 0 then Ok ()
          else
            let* () = Event_loop.tick loop in
            drive ()
        in
        let* () = drive () in
        let rec collect i acc =
          if i < 0 then Ok acc
          else
            let* v = outcomes.(i) in
            collect (i - 1) (v :: acc)
        in
        collect (n - 1) []
