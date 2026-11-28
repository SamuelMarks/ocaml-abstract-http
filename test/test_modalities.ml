(** Exhaustive tests for all 7 concurrency and framework modalities:
    [Event_loop], [Thread_pool], [Tls], [Coroutine], [Actor], [Process], and
    [Cmp]. *)

open Ocaml_abstract_http
open Ocaml_abstract_http.Result_syntax

(** Alias for {!Test_support}. *)
module T = Test_support

(** Tests [Event_loop] backends, flags, masks, timers, FD polling, external
    hooks, and closed-handle guards.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_event_loop () =
  let backends =
    [
      Event_loop.Backend.Auto;
      Event_loop.Backend.Select;
      Event_loop.Backend.Epoll;
      Event_loop.Backend.Kqueue;
      Event_loop.Backend.Iocp;
    ]
  in
  let* () =
    iter_list
      (fun b ->
        let* b2 =
          T.check_ok ~msg:"backend c"
            (Event_loop.Backend.of_c_int (Event_loop.Backend.to_c_int b))
        in
        T.check_true ~msg:"backend eq"
          (Event_loop.Backend.equal b b2
          && String.length (Format.asprintf "%a" Event_loop.Backend.pp b) > 0))
      backends
  in
  let* _ = T.check_err ~msg:"bad backend" (Event_loop.Backend.of_c_int 99) in
  let flags =
    [
      Event_loop.Event_flag.Read;
      Event_loop.Event_flag.Write;
      Event_loop.Event_flag.Error_ev;
    ]
  in
  let* () =
    iter_list
      (fun f ->
        T.check_true ~msg:"flag eq"
          (Event_loop.Event_flag.equal f f
          && String.length (Format.asprintf "%a" Event_loop.Event_flag.pp f) > 0))
      flags
  in
  let m_all =
    Event_loop.Event_mask.union
      (Event_loop.Event_mask.singleton Event_loop.Event_flag.Read)
      (Event_loop.Event_mask.of_list flags)
  in
  let* m_back =
    T.check_ok ~msg:"mask c"
      (Event_loop.Event_mask.of_c_mask (Event_loop.Event_mask.to_c_mask m_all))
  in
  let* _ = T.check_err ~msg:"mask -1" (Event_loop.Event_mask.of_c_mask (-1)) in
  let* _ = T.check_err ~msg:"mask 999" (Event_loop.Event_mask.of_c_mask 999) in
  let* () =
    T.check_true ~msg:"mask ops"
      (Event_loop.Event_mask.equal m_all m_back
      && (not
            (Event_loop.Event_mask.mem Event_loop.Event_flag.Read
               Event_loop.Event_mask.empty))
      && List.length (Event_loop.Event_mask.to_list m_back) = 3
      && String.length (Format.asprintf "%a" Event_loop.Event_mask.pp m_back) > 0)
  in
  let* _ = T.check_err ~msg:"tid -1" (Event_loop.Timer_id.of_int (-1)) in
  let* tid0 = T.check_ok ~msg:"tid 0" (Event_loop.Timer_id.of_int 0) in
  let* () =
    T.check_true ~msg:"tid ops"
      (Event_loop.Timer_id.equal tid0 tid0
      && Event_loop.Timer_id.compare tid0 tid0 = 0
      && Event_loop.Timer_id.to_int tid0 = 0
      && String.length (Format.asprintf "%a" Event_loop.Timer_id.pp tid0) > 0)
  in
  let* now = Event_loop.current_time_ms () in
  let* () = T.check_true ~msg:"time > 0" (Int64.compare now 0L > 0) in
  let* lp_sel = Event_loop.init_with_backend Event_loop.Backend.Select in
  let* b_sel = Event_loop.get_backend lp_sel in
  let* () =
    T.check_true ~msg:"select backend"
      (Event_loop.Backend.equal b_sel Event_loop.Backend.Select)
  in
  let* () = Event_loop.close lp_sel in
  let* () =
    Event_loop.with_loop (fun lp ->
        let* () = T.check_true ~msg:"lp open" (not (Event_loop.is_closed lp)) in
        let* _ =
          T.check_err ~msg:"neg fd"
            (Event_loop.add_fd ~fd:(-1) ~events:m_all (fun _ _ -> Ok ()) lp)
        in
        let rfd, wfd = Unix.pipe () in
        let fd_int = Ffi_bridge.unix_fd_to_int rfd in
        let fd_hits = ref 0 in
        let* () =
          Event_loop.add_unix_fd ~fd:rfd
            ~events:(Event_loop.Event_mask.singleton Event_loop.Event_flag.Read)
            (fun _fd _ev ->
              incr fd_hits;
              let b = Bytes.create 1 in
              ignore (Unix.read rfd b 0 1);
              Event_loop.stop lp)
            lp
        in
        ignore (Unix.write_substring wfd "!" 0 1);
        let* () = Event_loop.run lp in
        let* () = Event_loop.test_unstop lp in
        let* () =
          Event_loop.mod_fd ~fd:fd_int
            ~events:(Event_loop.Event_mask.singleton Event_loop.Event_flag.Read)
            lp
        in
        let* () = Event_loop.remove_fd ~fd:fd_int lp in
        Unix.close rfd;
        Unix.close wfd;
        let tm_fired = ref false in
        let* t_zero = Types.Timeout_ms.of_int 0 in
        let* _tid =
          Event_loop.add_timer ~timeout:t_zero
            (fun _ ->
              tm_fired := true;
              Ok ())
            lp
        in
        let* () = Event_loop.tick lp in
        let* tid2 =
          Event_loop.add_timer ~timeout:Types.Timeout_ms.seconds_30
            (fun _ -> Ok ())
            lp
        in
        let* () = Event_loop.cancel_timer tid2 lp in
        let* () = Event_loop.wakeup lp in
        let* _ = Event_loop.to_raw_box lp in
        T.check_true ~msg:"fd & timer fired" (!fd_hits >= 1 && !tm_fired))
  in
  let ext_calls = ref 0 in
  let* ext_lp =
    Event_loop.init_external
      {
        add_fd = (fun _ _ -> incr ext_calls; Ok ());
        mod_fd = (fun _ _ -> incr ext_calls; Ok ());
        remove_fd = (fun _ -> incr ext_calls; Ok ());
        add_timer =
          (fun _ ->
            incr ext_calls;
            Event_loop.Timer_id.of_int 7);
        cancel_timer = (fun _ -> incr ext_calls; Ok ());
        wakeup = (fun () -> incr ext_calls; Ok ());
      }
  in
  let rfd2, wfd2 = Unix.pipe () in
  let fd2 = Ffi_bridge.unix_fd_to_int rfd2 in
  let* () =
    Event_loop.add_fd ~fd:fd2
      ~events:(Event_loop.Event_mask.singleton Event_loop.Event_flag.Read)
      (fun _ _ -> Ok ())
      ext_lp
  in
  let* () = Event_loop.mod_fd ~fd:fd2 ~events:Event_loop.Event_mask.empty ext_lp in
  let* () = Event_loop.remove_fd ~fd:fd2 ext_lp in
  Unix.close rfd2;
  Unix.close wfd2;
  let* ext_tid =
    Event_loop.add_timer ~timeout:Types.Timeout_ms.default (fun _ -> Ok ()) ext_lp
  in
  let* () = Event_loop.cancel_timer ext_tid ext_lp in
  let* () = Event_loop.wakeup ext_lp in
  let* () = Event_loop.close ext_lp in
  let* () = T.check_true ~msg:"all 6 ext hooks called" (!ext_calls = 6) in
  let* _ = T.check_err ~msg:"closed backend" (Event_loop.get_backend ext_lp) in
  let* _ = T.check_err ~msg:"closed run" (Event_loop.run ext_lp) in
  let* _ = T.check_err ~msg:"closed tick" (Event_loop.tick ext_lp) in
  let* _ = T.check_err ~msg:"closed stop" (Event_loop.stop ext_lp) in
  let* _ = T.check_err ~msg:"closed unstop" (Event_loop.test_unstop ext_lp) in
  let* _ =
    T.check_err ~msg:"closed add_fd"
      (Event_loop.add_fd ~fd:0 ~events:Event_loop.Event_mask.empty (fun _ _ -> Ok ()) ext_lp)
  in
  let* _ =
    T.check_err ~msg:"closed mod_fd"
      (Event_loop.mod_fd ~fd:0 ~events:Event_loop.Event_mask.empty ext_lp)
  in
  let* _ = T.check_err ~msg:"closed remove_fd" (Event_loop.remove_fd ~fd:0 ext_lp) in
  let* _ =
    T.check_err ~msg:"closed add_timer"
      (Event_loop.add_timer ~timeout:Types.Timeout_ms.default (fun _ -> Ok ()) ext_lp)
  in
  let* _ = T.check_err ~msg:"closed cancel_timer" (Event_loop.cancel_timer tid0 ext_lp) in
  let* _ = T.check_err ~msg:"closed wakeup" (Event_loop.wakeup ext_lp) in
  let* _ = T.check_err ~msg:"closed raw" (Event_loop.to_raw_box ext_lp) in
  Ok ()

(** Tests [Thread_pool] mutexes, condition variables, native/external pools, and
    [Tls] thread-local storage with destructors and witness checks.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_thread_pool_and_tls () =
  let* () =
    Thread_pool.Mutex_handle.with_mutex (fun mtx ->
        let* () =
          T.check_true ~msg:"mtx open" (not (Thread_pool.Mutex_handle.is_closed mtx))
        in
        Thread_pool.Cond_handle.with_cond (fun cnd ->
            let* () =
              T.check_true ~msg:"cnd open"
                (not (Thread_pool.Cond_handle.is_closed cnd))
            in
            let ready = ref false in
            let th =
              Thread.create
                (fun () ->
                  Thread.delay 0.01;
                  ignore
                    (Thread_pool.Mutex_handle.with_lock mtx (fun () ->
                         ready := true;
                         let* () = Thread_pool.Cond_handle.signal cnd in
                         Thread_pool.Cond_handle.broadcast cnd)))
                ()
            in
            let* () =
              Thread_pool.Mutex_handle.with_lock mtx (fun () ->
                  let rec wait_ready () =
                    if !ready then Ok ()
                    else
                      let* () = Thread_pool.Cond_handle.wait mtx cnd in
                      wait_ready ()
                  in
                  wait_ready ())
            in
            Thread.join th;
            T.check_true ~msg:"cond woke" !ready))
  in
  let* mtx_c = Thread_pool.Mutex_handle.init () in
  let* () = Thread_pool.Mutex_handle.close mtx_c in
  let* () = T.check_true ~msg:"mtx closed" (Thread_pool.Mutex_handle.is_closed mtx_c) in
  let* _ = T.check_err ~msg:"lock c" (Thread_pool.Mutex_handle.lock mtx_c) in
  let* _ = T.check_err ~msg:"unlock c" (Thread_pool.Mutex_handle.unlock mtx_c) in
  let* cnd_c = Thread_pool.Cond_handle.init () in
  let* () =
    Thread_pool.Mutex_handle.with_mutex (fun m_open ->
        let* _ =
          T.check_err ~msg:"wait closed mtx"
            (Thread_pool.Cond_handle.wait mtx_c cnd_c)
        in
        let* () = Thread_pool.Cond_handle.close cnd_c in
        let* () =
          T.check_true ~msg:"cnd closed" (Thread_pool.Cond_handle.is_closed cnd_c)
        in
        let* _ =
          T.check_err ~msg:"wait closed cnd"
            (Thread_pool.Cond_handle.wait m_open cnd_c)
        in
        Ok ())
  in
  let* _ = T.check_err ~msg:"sig c" (Thread_pool.Cond_handle.signal cnd_c) in
  let* _ = T.check_err ~msg:"bcast c" (Thread_pool.Cond_handle.broadcast cnd_c) in
  let* _ = T.check_err ~msg:"pool 0" (Thread_pool.Pool.init ~num_threads:0) in
  let ran = Atomic.make 0 in
  let* () =
    Thread_pool.Pool.with_pool ~num_threads:2 (fun pool ->
        let* () = T.check_true ~msg:"pool open" (not (Thread_pool.Pool.is_closed pool)) in
        let* () =
          Thread_pool.Pool.push
            (fun () ->
              Atomic.incr ran;
              Ok ())
            pool
        in
        Client.with_client (fun cli ->
            let* () = Thread_pool.Pool.attach_to_client (Some pool) cli in
            Thread_pool.Pool.attach_to_client None cli))
  in
  let* () = T.check_true ~msg:"pool task ran" (Atomic.get ran = 1) in
  let gate_hits = ref 0 in
  let* ext_pool =
    Thread_pool.Pool.init_external ~push_gate:(fun () ->
        incr gate_hits;
        Ok ())
  in
  let* () = Thread_pool.Pool.push (fun () -> Ok ()) ext_pool in
  let* () = Thread_pool.Pool.close ext_pool in
  let* () = T.check_true ~msg:"ext pool closed & gated" (Thread_pool.Pool.is_closed ext_pool && !gate_hits = 1) in
  let* _ = T.check_err ~msg:"push closed" (Thread_pool.Pool.push (fun () -> Ok ()) ext_pool) in
  let* () =
    Client.with_client (fun cli ->
        let* _ =
          T.check_err ~msg:"attach closed pool"
            (Thread_pool.Pool.attach_to_client (Some ext_pool) cli)
        in
        Ok ())
  in
  let dtor_vals = Mutex.create () in
  let destroyed = ref [] in
  let* () =
    Tls.with_key (fun k_plain ->
        let* () = T.check_true ~msg:"tls open" (not (Tls.is_closed k_plain)) in
        let* g0 = Tls.get k_plain in
        let* () = T.check_none ~msg:"unset" g0 in
        let* () = Tls.clear k_plain in
        let* () = Tls.set k_plain 10 in
        let* () = Tls.set k_plain 20 in
        let* g1 = Tls.get k_plain in
        let* () = T.check_true ~msg:"g1=20" (g1 = Some 20) in
        let* () = Tls.clear k_plain in
        let* _ = T.check_err ~msg:"neg slot" (Tls.test_bind_raw_slot (-1) k_plain) in
        let other_id : string Type.Id.t = Type.Id.make () in
        let wrong_slot = Registry.alloc other_id "wrong" in
        let* () = Tls.test_bind_raw_slot wrong_slot k_plain in
        let* _ = T.check_err ~msg:"tls witness mismatch" (Tls.get k_plain) in
        Registry.remove wrong_slot;
        Tls.set k_plain 30)
  in
  let* () =
    Tls.with_key
      ~destructor:(fun s ->
        Mutex.protect dtor_vals (fun () -> destroyed := s :: !destroyed))
      (fun k_dtor ->
        let* () =
          Thread_pool.Pool.with_pool ~num_threads:1 (fun p1 ->
              Thread_pool.Pool.push
                (fun () -> Tls.set k_dtor "worker_val")
                p1)
        in
        let* () =
          Thread_pool.Pool.with_pool ~num_threads:1 (fun p2 ->
              Thread_pool.Pool.push
                (fun () -> Tls.test_bind_raw_slot 987654 k_dtor)
                p2)
        in
        let wrong_int_id : int Type.Id.t = Type.Id.make () in
        let* () =
          Thread_pool.Pool.with_pool ~num_threads:1 (fun p3 ->
              Thread_pool.Pool.push
                (fun () ->
                  let bad_slot = Registry.alloc wrong_int_id 77 in
                  Tls.test_bind_raw_slot bad_slot k_dtor)
                p3)
        in
        Ok ())
  in
  let* () = T.check_true ~msg:"tls dtor fired" (!destroyed = [ "worker_val" ]) in
  let* k_c = Tls.key_create () in
  let* () = Tls.key_delete k_c in
  let* () = T.check_true ~msg:"tls closed" (Tls.is_closed k_c) in
  let* _ = T.check_err ~msg:"set c" (Tls.set k_c 1) in
  let* _ = T.check_err ~msg:"clear c" (Tls.clear k_c) in
  let* _ = T.check_err ~msg:"get c" (Tls.get k_c) in
  let* _ = T.check_err ~msg:"bind c" (Tls.test_bind_raw_slot 1 k_c) in
  Ok ()

(** Tests [Coroutine], [Actor], [Process], and [Cmp] including custom hooks and
    registry edge branches.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_coroutine_actor_process_cmp () =
  let* _ =
    T.check_err ~msg:"coro neg stack"
      (Coroutine.init ~stack_size:(-1) (fun () -> Ok ()))
  in
  let co_steps = ref 0 in
  let* () =
    Coroutine.with_coroutine
      (fun () ->
        incr co_steps;
        let* () = Coroutine.yield () in
        incr co_steps;
        Ok ())
      (fun co ->
        let* () = T.check_true ~msg:"co open" (not (Coroutine.is_closed co)) in
        let* d0 = Coroutine.is_done co in
        let* () = T.check_true ~msg:"d0 false" (not d0) in
        let* () = Coroutine.resume co in
        let* d1 = Coroutine.is_done co in
        let* () = T.check_true ~msg:"d1 false" (not d1) in
        let* () = Coroutine.resume co in
        let* d2 = Coroutine.is_done co in
        T.check_true ~msg:"d2 true" (d2 && !co_steps = 2))
  in
  let hook_done = ref false in
  let hook_resumes = ref 0 in
  let* () =
    Coroutine.set_hooks
      (Some
         {
           init = (fun ~stack_size:_ -> Ok 55);
           free = (fun _ -> Ok ());
           resume =
             (fun _ ->
               incr hook_resumes;
               Ok (!hook_resumes = 1));
           yield = (fun () -> Ok ());
           is_done =
             (fun _ ->
               let cur = !hook_done in
               hook_done := true;
               Ok cur);
         })
  in
  let* co_h = Coroutine.init (fun () -> Coroutine.yield ()) in
  let* () = Coroutine.resume co_h in
  let* () = Coroutine.resume co_h in
  let* _ = Coroutine.is_done co_h in
  let* _ = Coroutine.is_done co_h in
  let* () = Coroutine.close co_h in
  let* () = Coroutine.set_hooks None in
  let* () = T.check_true ~msg:"co closed" (Coroutine.is_closed co_h) in
  let* _ = T.check_err ~msg:"co resume c" (Coroutine.resume co_h) in
  let* _ = T.check_err ~msg:"co done c" (Coroutine.is_done co_h) in
  let mkinds =
    [
      Actor.Message_kind.Http_send;
      Actor.Message_kind.Http_response;
      Actor.Message_kind.Shutdown;
      Actor.Message_kind.Custom 1007;
    ]
  in
  let* () =
    iter_list
      (fun k ->
        let k2 = Actor.Message_kind.of_c_int (Actor.Message_kind.to_c_int k) in
        T.check_true ~msg:"mkind eq"
          (Actor.Message_kind.equal k k2
          && String.length (Format.asprintf "%a" Actor.Message_kind.pp k) > 0))
      mkinds
  in
  let key_int : int Actor.Message.key = Actor.Message.create_key () in
  let key_str : string Actor.Message.key = Actor.Message.create_key () in
  let* () =
    Actor.Message_bus.with_bus (fun bus ->
        let* () = T.check_true ~msg:"bus open" (not (Actor.Message_bus.is_closed bus)) in
        let* () =
          Client.with_client (fun cli ->
              let* () = Actor.Message_bus.attach_to_client (Some bus) cli in
              Actor.Message_bus.attach_to_client None cli)
        in
        let* _ =
          T.check_err ~msg:"actor nul name"
            (Actor.spawn ~name:"a\x00b" ~state:0 ~handler:(fun s _ -> Ok s) bus)
        in
        let* sender_act =
          Actor.spawn ~name:"sender" ~state:0 ~handler:(fun s _ -> Ok s) bus
        in
        let* recv_act =
          Actor.spawn ~name:"worker" ~state:10
            ~handler:(fun st env ->
              let _k = Actor.Message.kind env in
              let* _ =
                match Actor.Message.unpack key_str env with
                | Ok None -> Ok ()
                | Error _ -> Ok ()
                | Ok (Some _) -> Ok ()
              in
              let+ v_opt = Actor.Message.unpack key_int env in
              match v_opt with Some d -> st + d | None -> st + 1)
            bus
        in
        let* () = T.check_true ~msg:"act open" (not (Actor.is_closed recv_act)) in
        let* nm = Actor.get_name recv_act in
        let* () = T.check_true ~msg:"name=worker" (String.equal nm "worker") in
        let* () = Actor.send bus recv_act (Actor.Message.make key_int 5) in
        let* () =
          Actor.send ~sender:sender_act bus recv_act
            (Actor.Message.control Actor.Message_kind.Shutdown)
        in
        let* n_proc = Actor.Message_bus.process bus in
        let* st_now = Actor.get_state recv_act in
        let* () = T.check_true ~msg:"processed=2, st=16" (n_proc = 2 && st_now = 16) in
        let* () = Actor.set_state 42 recv_act in
        let* st42 = Actor.get_state recv_act in
        let* () = T.check_true ~msg:"st=42" (st42 = 42) in
        let* () = Actor.close sender_act in
        let* _ =
          T.check_err ~msg:"send closed sender"
            (Actor.send ~sender:sender_act bus recv_act
               (Actor.Message.control Actor.Message_kind.Shutdown))
        in
        let* () = Actor.close recv_act in
        let* () = T.check_true ~msg:"act closed" (Actor.is_closed recv_act) in
        let* _ = T.check_err ~msg:"get_state c" (Actor.get_state recv_act) in
        let* _ = T.check_err ~msg:"set_state c" (Actor.set_state 0 recv_act) in
        let* _ = T.check_err ~msg:"get_name c" (Actor.get_name recv_act) in
        let* _ =
          T.check_err ~msg:"send closed recv"
            (Actor.send bus recv_act (Actor.Message.control Actor.Message_kind.Shutdown))
        in
        Ok ())
  in
  let spawn_fail = ref false in
  let send_fail = ref false in
  let saved_wire_slot = ref 0 in
  let* () =
    Actor.set_hooks
      (Some
         {
           bus_init = (fun () -> Ok 1);
           bus_free = (fun _ -> Ok ());
           bus_process = (fun _ -> Ok 0);
           actor_spawn =
             (fun _ _ sslot ->
               saved_wire_slot := sslot;
               if !spawn_fail then
                 Error (Error.make ~operation:"spawn_h" Error.Out_of_memory)
               else Ok 2);
           actor_send =
             (fun _ _ _ ->
               if !send_fail then Error (Error.make ~operation:"send_h" Error.Io)
               else Ok ());
           actor_get_state = (fun _ -> Ok 999999);
           actor_get_name = (fun _ -> Ok "hook_name");
         })
  in
  let* hbus = Actor.Message_bus.init () in
  let* hact = Actor.spawn ~name:"ha" ~state:1 ~handler:(fun s _ -> Ok s) hbus in
  let* _ = Actor.Message_bus.process hbus in
  let* _ = Actor.get_name hact in
  let* _ = T.check_err ~msg:"missing state slot" (Actor.get_state hact) in
  let* () = Actor.send hbus hact (Actor.Message.make key_int 8) in
  send_fail := true;
  let* _ =
    T.check_err ~msg:"hook send fail"
      (Actor.send hbus hact (Actor.Message.make key_int 9))
  in
  spawn_fail := true;
  let* _ =
    T.check_err ~msg:"hook spawn fail"
      (Actor.spawn ~name:"hb" ~state:1 ~handler:(fun s _ -> Ok s) hbus)
  in
  let* () = Actor.close hact in
  let* () = Actor.Message_bus.close hbus in
  let* () = Actor.set_hooks None in
  let* () =
    Actor.Message_bus.with_bus (fun b_miss ->
        let probe : unit Type.Id.t = Type.Id.make () in
        let m = Registry.alloc probe () in
        Registry.remove m;
        let expected_state_slot = m + 1 in
        let* a_miss =
          Actor.spawn ~name:"miss" ~state:1 ~handler:(fun s _ -> Ok s) b_miss
        in
        Registry.remove expected_state_slot;
        let* () =
          Actor.send b_miss a_miss
            (Actor.Message.control Actor.Message_kind.Shutdown)
        in
        let* _ = T.check_err ~msg:"handler missing state" (Actor.Message_bus.process b_miss) in
        Actor.close a_miss)
  in
  let* () = T.check_true ~msg:"bus closed" (Actor.Message_bus.is_closed hbus) in
  let* _ = T.check_err ~msg:"proc closed" (Actor.Message_bus.process hbus) in
  let* _ =
    T.check_err ~msg:"spawn closed"
      (Actor.spawn ~name:"x" ~state:0 ~handler:(fun s _ -> Ok s) hbus)
  in
  let* _ =
    T.check_err ~msg:"send closed bus"
      (Actor.send hbus hact (Actor.Message.control Actor.Message_kind.Shutdown))
  in
  let* () =
    Client.with_client (fun cli ->
        let* _ =
          T.check_err ~msg:"attach closed bus"
            (Actor.Message_bus.attach_to_client (Some hbus) cli)
        in
        Ok ())
  in
  let* () =
    Process.Ipc_pipe.with_pipe (fun pipe ->
        let* () = T.check_true ~msg:"pipe open" (not (Process.Ipc_pipe.is_closed pipe)) in
        let* _ = T.check_err ~msg:"neg read" (Process.Ipc_pipe.read ~len:(-1) pipe) in
        let* () = Process.Ipc_pipe.write (Payload.of_string "ipc_hi") pipe in
        let* got = Process.Ipc_pipe.read ~len:6 pipe in
        T.check_true ~msg:"ipc roundtrip" (String.equal (Bytes.to_string got) "ipc_hi"))
  in
  let* pipe_c = Process.Ipc_pipe.init () in
  let* () = Process.Ipc_pipe.close pipe_c in
  let* () = T.check_true ~msg:"pipe closed" (Process.Ipc_pipe.is_closed pipe_c) in
  let* _ = T.check_err ~msg:"write c" (Process.Ipc_pipe.write Payload.empty pipe_c) in
  let* _ = T.check_err ~msg:"read c" (Process.Ipc_pipe.read ~len:1 pipe_c) in
  let* () =
    Request.with_request ~method_:Types.Method.Post
      ~body:(Payload.of_string "b") "http://example.com/p"
      (fun rq1 ->
        let* frame = Process.Ipc_codec.serialize_request rq1 in
        Request.with_request "http://example.com" (fun rq2 ->
            let* () =
              Process.Ipc_codec.deserialize_request
                (Payload.of_string (Bytes.to_string frame))
                rq2
            in
            let* u = Request.url rq2 in
            T.check_true ~msg:"ipc req url" (u = Some "http://example.com/p")))
  in
  let* r1 = Response.create () in
  let* rframe = Process.Ipc_codec.serialize_response r1 in
  let* r2 = Response.create () in
  let* () =
    Process.Ipc_codec.deserialize_response
      (Payload.of_string (Bytes.to_string rframe))
      r2
  in
  let* () = Response.close r1 in
  let* () = Response.close r2 in
  let* () =
    Process.set_hooks
      (Some
         {
           spawn = (fun () -> Ok (11, 22, 33));
           wait_and_free = (fun _ -> Ok 0);
           ipc_write = (fun _ _ -> Ok ());
           ipc_read = (fun _ n -> Ok (String.make n 'z'));
         })
  in
  let* sp = Process.Child.spawn () in
  let* () = T.check_true ~msg:"child open" (not (Process.Child.is_closed sp.process)) in
  let* () = Process.Ipc_pipe.write (Payload.of_string "zz") sp.parent_to_child in
  let* r_zz = Process.Ipc_pipe.read ~len:2 sp.child_to_parent in
  let* () = T.check_true ~msg:"zz" (String.equal (Bytes.to_string r_zz) "zz") in
  let* ec = Process.Child.wait_and_free sp.process in
  let* () = T.check_true ~msg:"ec=0 & closed" (ec = 0 && Process.Child.is_closed sp.process) in
  let* _ = T.check_err ~msg:"wait closed" (Process.Child.wait_and_free sp.process) in
  let* () = Process.Child.close sp.process in
  let* () = Process.Ipc_pipe.close sp.parent_to_child in
  let* () = Process.Ipc_pipe.close sp.child_to_parent in
  let* () = Process.set_hooks None in
  let cmp_mods =
    [
      Cmp.Cmp_modality.Sync_single;
      Cmp.Cmp_modality.Sync_multi;
      Cmp.Cmp_modality.Async_single;
      Cmp.Cmp_modality.Async_multi;
      Cmp.Cmp_modality.Greenthreads;
      Cmp.Cmp_modality.Multiprocess_actor;
    ]
  in
  let* () =
    iter_list
      (fun cm ->
        let* cm2 =
          T.check_ok ~msg:"cmp c"
            (Cmp.Cmp_modality.of_c_int (Cmp.Cmp_modality.to_c_int cm))
        in
        let* _em = Cmp.modality_adapter cm in
        T.check_true ~msg:"cmp eq"
          (Cmp.Cmp_modality.equal cm cm2
          && String.length (Format.asprintf "%a" Cmp.Cmp_modality.pp cm) > 0))
      cmp_mods
  in
  let* _ = T.check_err ~msg:"bad cmp" (Cmp.Cmp_modality.of_c_int 99) in
  let* () =
    Config.with_config Config.default (fun cfg ->
        let* _ =
          T.check_err ~msg:"cmp neg min"
            (Cmp.inject_config
               { modality = Cmp.Cmp_modality.Sync_single; min_threads = -1; max_threads = 1 }
               cfg)
        in
        let* _ =
          T.check_err ~msg:"cmp neg max"
            (Cmp.inject_config
               { modality = Cmp.Cmp_modality.Sync_single; min_threads = 0; max_threads = -1 }
               cfg)
        in
        Cmp.inject_config
          { modality = Cmp.Cmp_modality.Async_multi; min_threads = 1; max_threads = 4 }
          cfg)
  in
  let* b_plain = Cmp.Progress_binding.create ~ui:"u" ~ctx:0 () in
  let* () = T.check_true ~msg:"cmp open" (not (Cmp.Progress_binding.is_closed b_plain)) in
  let* () = Cmp.Progress_binding.close b_plain in
  let* () = T.check_true ~msg:"cmp closed" (Cmp.Progress_binding.is_closed b_plain) in
  let* _ = T.check_err ~msg:"set_cancel c" (Cmp.Progress_binding.set_cancel true b_plain) in
  let* _ =
    T.check_err ~msg:"prog neg cur"
      (Cmp.Progress_binding.progress_adapter ~current_bytes:(-1L) ~total_bytes:1L None)
  in
  let* _ =
    T.check_err ~msg:"prog neg tot"
      (Cmp.Progress_binding.progress_adapter ~current_bytes:0L ~total_bytes:(-1L) None)
  in
  let* () =
    Cmp.Progress_binding.progress_adapter ~current_bytes:0L ~total_bytes:10L None
  in
  let* _ =
    T.check_err ~msg:"prog closed"
      (Cmp.Progress_binding.progress_adapter ~current_bytes:0L ~total_bytes:10L
         (Some b_plain))
  in
  let upd_seen = ref 0.0 in
  let fw_seen = ref 0.0 in
  let probe2 : unit Type.Id.t = Type.Id.make () in
  let pm = Registry.alloc probe2 () in
  Registry.remove pm;
  let ui_slot_guess = pm + 1 in
  let* () =
    Cmp.Progress_binding.with_binding
      ~update_progress:(fun _ui pct ->
        upd_seen := pct;
        Ok ())
      ~framework_hook:(fun _ctx _ui pct ->
        fw_seen := pct;
        Ok ())
      ~ui:"bar" ~ctx:99
      (fun b ->
        let* () = Cmp.Progress_binding.set_cancel false b in
        let* () =
          Cmp.Progress_binding.progress_adapter ~current_bytes:50L
            ~total_bytes:100L (Some b)
        in
        let* () =
          Request.with_request "http://example.com" (fun rq ->
              let* _ =
                T.check_err ~msg:"bind closed"
                  (Cmp.Progress_binding.bind_request (Some b_plain) rq)
              in
              let* () = Cmp.Progress_binding.bind_request (Some b) rq in
              Cmp.Progress_binding.bind_request None rq)
        in
        Registry.remove ui_slot_guess;
        let* _ =
          T.check_err ~msg:"missing ui slot"
            (Cmp.Progress_binding.progress_adapter ~current_bytes:10L
               ~total_bytes:100L (Some b))
        in
        Ok ())
  in
  let* b_fw_only =
    Cmp.Progress_binding.create
      ~framework_hook:(fun _ _ _ -> Ok ())
      ~ui:"u2" ~ctx:"c2" ()
  in
  let pm2 = Registry.alloc probe2 () in
  Registry.remove pm2;
  Registry.remove (pm2 - 2);
  let* _ =
    T.check_err ~msg:"missing ui slot in fw"
      (Cmp.Progress_binding.progress_adapter ~current_bytes:10L ~total_bytes:100L
         (Some b_fw_only))
  in
  let* () = Cmp.Progress_binding.close b_fw_only in
  T.check_true ~msg:"cmp callbacks ran" (!upd_seen > 0.0 && !fw_seen > 0.0)

(** Suite entrypoint executing all 7 concurrency modality test cases. *)
let () =
  T.run_suite "modalities"
    [
      T.test "event_loop" test_event_loop;
      T.test "thread_pool_and_tls" test_thread_pool_and_tls;
      T.test "coroutine_actor_process_cmp" test_coroutine_actor_process_cmp;
    ]
