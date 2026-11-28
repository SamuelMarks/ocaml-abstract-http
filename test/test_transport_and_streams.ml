(** End-to-end integration tests for [Client], [Raw_transport], [Multi], [Ws],
    [Sse], [Oauth2.localhost_intercept], [Domains], [Effects], and [Classes]
    against the deterministic loopback server. *)

open Ocaml_abstract_http
open Ocaml_abstract_http.Result_syntax

(** Alias for {!Test_support}. *)
module T = Test_support

(** Custom unhandled algebraic effect used to verify [Effects.run] passthrough. *)
type _ Effect.t +=
  | Unhandled_ping : unit Effect.t  (** Custom effect outside [Effects.run]. *)

(** Pure-OCaml simulated TLS session state for testing [Raw_transport.Tls_hooks]. *)
type sim_tls = {
  mutable hs_step : int;  (** Handshake state counter. *)
  mutable wr_step : int;  (** Write readiness step counter. *)
  mutable rd_step : int;  (** Read readiness step counter. *)
}

(** Spawns a one-shot loopback TCP listener that immediately sends 1 byte on
    accept so client `poll(POLLIN | POLLOUT)` wakes immediately.
    @param () Unit argument.
    @return `(port, join_fn)` pair. *)
let start_ready_byte_server () =
  let lsock = Unix.socket Unix.PF_INET Unix.SOCK_STREAM 0 in
  Unix.setsockopt lsock Unix.SO_REUSEADDR true;
  Unix.bind lsock (Unix.ADDR_INET (Unix.inet_addr_loopback, 0));
  Unix.listen lsock 4;
  let port =
    match Unix.getsockname lsock with
    | Unix.ADDR_INET (_, p) -> p
    | Unix.ADDR_UNIX _ -> 19090
  in
  let th =
    Thread.create
      (fun () ->
        (try
           let csock, _ = Unix.accept lsock in
           ignore (Unix.write_substring csock "X" 0 1);
           Thread.delay 0.05;
           Unix.close csock
         with Unix.Unix_error _ -> ());
        Unix.close lsock)
      ()
  in
  (port, fun () -> Thread.join th)

(** Tests [Client] lifecycle, global init/cleanup refcounting, all HTTP verbs,
    cookies, redirects, retries, multipart, streaming hooks, cancellation, and
    cross-domain safety.
    @param srv Running loopback server.
    @return [Ok ()] or [Error err]. *)
let test_client_verbs_and_streaming srv =
  let* () = Client.global_init () in
  let* () = Client.global_init () in
  let* () = Client.global_cleanup () in
  let* () = Client.global_cleanup () in
  let* () = Client.global_cleanup () in
  let* () =
    Client.with_global (fun () ->
        let* _ = T.check_err ~msg:"bad base_url" (Client.create ~base_url:"http://a\r\n" ()) in
        let* cli_plain = Client.create () in
        let* () = T.check_true ~msg:"cli open" (not (Client.is_closed cli_plain)) in
        let _ = Client.set_apple_use_nsurlsession false cli_plain in
        let* bu0 = Client.base_url cli_plain in
        let* () = T.check_none ~msg:"no base_url" bu0 in
        let base = Loopback_server.url "" srv in
        let* () = Client.set_base_url (Some base) cli_plain in
        let* bu1 = Client.base_url cli_plain in
        let* () = T.check_true ~msg:"base set" (bu1 = Some base) in
        let* _ = T.check_err ~msg:"crlf base" (Client.set_base_url (Some "a\nb") cli_plain) in
        let* () = Client.set_base_url None cli_plain in
        let* () =
          Event_loop.with_loop (fun lp ->
              let* () = Client.attach_loop (Some lp) cli_plain in
              Client.attach_loop None cli_plain)
        in
        let* closed_lp = Event_loop.init () in
        let* () = Event_loop.close closed_lp in
        let* _ = T.check_err ~msg:"attach closed loop" (Client.attach_loop (Some closed_lp) cli_plain) in
        let cross =
          Domain.join (Domain.spawn (fun () -> Client.base_url cli_plain))
        in
        let* _ = T.check_err ~msg:"cross domain client" cross in
        let* () = Client.close cli_plain in
        let* () = T.check_true ~msg:"cli closed" (Client.is_closed cli_plain) in
        let* _ = T.check_err ~msg:"closed base_url" (Client.base_url cli_plain) in
        let* _ = T.check_err ~msg:"closed set_base" (Client.set_base_url None cli_plain) in
        let* _ = T.check_err ~msg:"closed attach" (Client.attach_loop None cli_plain) in
        let* _ = T.check_err ~msg:"closed apple" (Client.set_apple_use_nsurlsession false cli_plain) in
        Cookie_jar.with_jar (fun jar ->
            let cfg_spec =
              {
                (Config.default
                |> Config.with_retries ~count:2 ~policy:Types.Retry_policy.Linear)
                with
                cookie_jar = Some jar;
              }
            in
            Client.with_client ~base_url:base ~config:cfg_spec (fun cli ->
                let _ = Client.set_apple_use_nsurlsession false cli in
                let* s_get = Client.get "/hello" cli in
                let* () =
                  T.check_true ~msg:"GET /hello"
                    (Types.Status_code.to_int s_get.status = 200
                    && String.equal (Bytes.to_string s_get.body) "GET /hello")
                in
                let* s_post =
                  Client.post ~body:(Payload.of_string "ping") "/echo" cli
                in
                let* () =
                  T.check_true ~msg:"POST /echo"
                    (String.equal (Bytes.to_string s_post.body) "ping")
                in
                let* s_put = Client.put ~body:(Payload.of_string "u") "/echo" cli in
                let* s_del = Client.delete "/hello" cli in
                let* s_pat = Client.patch ~body:(Payload.of_string "p") "/echo" cli in
                let* s_hd = Client.head "/hello" cli in
                let* s_opt = Client.options "/hello" cli in
                let* s_tr = Client.trace "/hello" cli in
                let _ = Client.query ~body:(Payload.of_string "q") "/echo" cli in
                let* () =
                  T.check_true ~msg:"all verbs 200"
                    (Types.Status_code.is_success s_put.status
                    && Types.Status_code.is_success s_del.status
                    && Types.Status_code.is_success s_pat.status
                    && Types.Status_code.is_success s_hd.status
                    && Types.Status_code.is_success s_opt.status
                    && Types.Status_code.is_success s_tr.status)
                in
                let* _ = Client.get "/cookies/set" cli in
                let* s_ck = Client.get "/cookies/check" cli in
                let* () =
                  T.check_true ~msg:"cookie roundtrip"
                    (String.includes ~affix:"sid=xyz789"
                       (Bytes.to_string s_ck.body))
                in
                let* s_redir = Client.get "/redirect/1" cli in
                let* () =
                  T.check_true ~msg:"redirect followed"
                    (Types.Status_code.to_int s_redir.status = 200)
                in
                Loopback_server.reset_flaky srv;
                let* s_flaky = Client.get "/flaky/1" cli in
                let* () =
                  T.check_true ~msg:"flaky retried"
                    (String.equal (Bytes.to_string s_flaky.body) "recovered")
                in
                let* () =
                  Raw_transport.with_transport (fun rctx_noredir ->
                      let* () =
                        Config.with_config
                          { Config.default with follow_redirects = false }
                          (fun cfg_nr ->
                            Raw_transport.apply_config cfg_nr rctx_noredir)
                      in
                      let* empty_r = Response.create () in
                      let* _ = T.check_err ~msg:"0 is_success" (Response.is_success empty_r) in
                      let* _ = T.check_err ~msg:"0 is_redirect" (Response.is_redirect empty_r) in
                      let* () = Response.close empty_r in
                      Request.with_request (Loopback_server.url "/redirect/1" srv)
                        (fun rq ->
                          let* resp = Raw_transport.send rq rctx_noredir in
                          Response.with_response resp (fun r ->
                              let* ok2 = Response.is_success r in
                              let* rd3 = Response.is_redirect r in
                              T.check_true ~msg:"302 redirect" ((not ok2) && rd3))))
                in
                let chunks = Buffer.create 32 in
                let* () =
                  Request.with_request (Loopback_server.url "/chunked" srv) (fun rq ->
                      let* () =
                        Request.set_on_chunk
                          (Some
                             (fun b ->
                               Buffer.add_bytes chunks b;
                               Ok ()))
                          rq
                      in
                      let* () =
                        Request.set_on_progress (Some (fun _ _ -> Ok ())) rq
                      in
                      let* _ = Client.send_snapshot rq cli in
                      T.check_true ~msg:"chunked assembled"
                        (String.equal (Buffer.contents chunks) "hello world"))
                in
                let* () =
                  Request.with_request (Loopback_server.url "/chunked" srv) (fun rq ->
                      let* () =
                        Request.set_on_chunk
                          (Some
                             (fun _ ->
                               Error (Error.make ~operation:"on_chunk" Error.Canceled)))
                          rq
                      in
                      let* e = T.check_err ~msg:"chunk abort" (Client.send rq cli) in
                      T.check_true ~msg:"cb failed"
                        (Error.equal_category (Error.category e) Error.Concurrency))
                in
                let sent_once = ref false in
                let* () =
                  Request.with_request ~method_:Types.Method.Post
                    (Loopback_server.url "/echo" srv)
                    (fun rq ->
                      let* () =
                        Request.set_read_chunk ~expected_body_len:6
                          (Some
                             (fun buf cap ->
                               if !sent_once || cap < 6 then Ok 0
                               else (
                                 sent_once := true;
                                 Bytes.blit_string "stream" 0 buf 0 6;
                                 Ok 6)))
                          rq
                      in
                      let* snap = Client.send_snapshot rq cli in
                      T.check_true ~msg:"upload stream"
                        (String.equal (Bytes.to_string snap.body) "stream"))
                in
                Cancel_token.with_token (fun tok ->
                    let* () = Cancel_token.cancel tok in
                    let* _ =
                      T.check_err ~msg:"pre-canceled get"
                        (Client.get ~cancel_token:tok "/hello" cli)
                    in
                    Ok ()))))
  in
  Ok ()

(** Tests [Raw_transport], custom [Tls_hooks], and [Multi.send_multi].
    @param srv Running loopback server.
    @return [Ok ()] or [Error err]. *)
let test_raw_transport_and_multi srv =
  let* () = Raw_transport.global_init () in
  let* () =
    Raw_transport.with_transport (fun ctx ->
        let* () = T.check_true ~msg:"raw open" (not (Raw_transport.is_closed ctx)) in
        let* () =
          Config.with_config Config.default (fun cfg ->
              Raw_transport.apply_config cfg ctx)
        in
        let* () =
          Request.with_request (Loopback_server.url "/hello" srv) (fun rq ->
              let* () = Request.set_on_progress (Some (fun _ _ -> Ok ())) rq in
              let* resp = Raw_transport.send rq ctx in
              Response.with_response resp (fun r ->
                  let* rd = Response.is_redirect r in
                  let* s = Response.body_string r in
                  T.check_true ~msg:"raw hello" ((not rd) && String.equal s "GET /hello")))
        in
        let* () =
          Request.with_request (Loopback_server.url "/chunked" srv) (fun rq ->
              let* () =
                Request.set_on_chunk
                  (Some (fun _ -> Error (Error.make ~operation:"raw_cb" Error.Canceled)))
                  rq
              in
              let* _ = T.check_err ~msg:"raw cb err" (Raw_transport.send rq ctx) in
              Ok ())
        in
        let tls_port, join_tls = start_ready_byte_server () in
        let sess_id : sim_tls Type.Id.t = Type.Id.make () in
        let hooks_ok : sim_tls Raw_transport.Tls_hooks.t =
          {
            session_id = sess_id;
            open_session =
              (fun ~sock_fd:_ ~host:_ ->
                Ok { hs_step = 0; wr_step = 0; rd_step = 0 });
            handshake =
              (fun st ->
                if st.hs_step = 0 then (
                  st.hs_step <- 1;
                  Ok Raw_transport.Tls_hooks.Want_read)
                else if st.hs_step = 1 then (
                  st.hs_step <- 2;
                  Ok Raw_transport.Tls_hooks.Want_write)
                else Ok Raw_transport.Tls_hooks.Done);
            write =
              (fun st plain ->
                if st.wr_step = 0 then (
                  st.wr_step <- 1;
                  Ok (0, Raw_transport.Tls_hooks.Want_write))
                else Ok (String.length plain, Raw_transport.Tls_hooks.Done));
            read =
              (fun st _cap ->
                if st.rd_step = 0 then (
                  st.rd_step <- 1;
                  Ok ("", Raw_transport.Tls_hooks.Want_read))
                else if st.rd_step = 1 then (
                  st.rd_step <- 2;
                  Ok
                    ( "HTTP/1.1 200 OK\r\nContent-Length: 6\r\nConnection: close\r\n\r\ntls_ok",
                      Raw_transport.Tls_hooks.Done ))
                else Ok ("", Raw_transport.Tls_hooks.Done));
            close_session = (fun _st -> Ok ());
          }
        in
        let* () =
          Raw_transport.set_tls_hooks (Some (Raw_transport.Tls_hooks.Pack hooks_ok)) ctx
        in
        let tls_url = Printf.sprintf "https://127.0.0.1:%d/hello" tls_port in
        let* () =
          Request.with_request tls_url (fun rq ->
              let* resp = Raw_transport.send rq ctx in
              Response.with_response resp (fun r ->
                  let* s = Response.body_string r in
                  T.check_true ~msg:"sim tls ok" (String.equal s "tls_ok")))
        in
        join_tls ();
        let tls_port2, join_tls2 = start_ready_byte_server () in
        let probe_id : unit Type.Id.t = Type.Id.make () in
        let marker_slot = ref 0 in
        let hooks_missing : sim_tls Raw_transport.Tls_hooks.t =
          {
            hooks_ok with
            open_session =
              (fun ~sock_fd:_ ~host:_ ->
                let m = Registry.alloc probe_id () in
                Registry.remove m;
                marker_slot := m + 1;
                Ok { hs_step = 0; wr_step = 0; rd_step = 0 });
            handshake =
              (fun _st ->
                Registry.remove !marker_slot;
                Error (Error.make ~operation:"hs_abort" Error.Io));
          }
        in
        let* () =
          Raw_transport.set_tls_hooks
            (Some (Raw_transport.Tls_hooks.Pack hooks_missing))
            ctx
        in
        let* () =
          Request.with_request
            (Printf.sprintf "https://127.0.0.1:%d/hello" tls_port2)
            (fun rq ->
              let* _ = T.check_err ~msg:"missing tls slot" (Raw_transport.send rq ctx) in
              Ok ())
        in
        join_tls2 ();
        let* () = Raw_transport.set_tls_hooks None ctx in
        Event_loop.with_loop (fun lp ->
            let* _ = T.check_err ~msg:"raw send_multi empty" (Raw_transport.send_multi lp [] ctx) in
            Request.with_request (Loopback_server.url "/hello" srv) (fun rq ->
                let* futs = Raw_transport.send_multi lp [ rq ] ctx in
                let* () = Event_loop.run lp in
                match futs with
                | [ fut ] ->
                    let* p1 = Future.poll fut in
                    let* () =
                      match p1 with
                      | `Completed resp ->
                          Response.with_response resp (fun r ->
                              let* s = Response.body_string r in
                              T.check_true ~msg:"raw multi body"
                                (String.equal s "GET /hello"))
                      | `Pending ->
                          Error (Error.make ~operation:"raw_multi" Error.Timeout)
                    in
                    let* e_dup = T.check_err ~msg:"second poll null" (Future.poll fut) in
                    let* () = Future.close fut in
                    T.check_true ~msg:"null pointer kind"
                      (Error.equal_category (Error.category e_dup) Error.Validation)
                | _ -> Error (Error.make ~operation:"raw_multi" Error.Invalid_argument))))
  in
  let* ctx_c = Raw_transport.create () in
  let* () = Raw_transport.close ctx_c in
  let* () = T.check_true ~msg:"raw closed" (Raw_transport.is_closed ctx_c) in
  let* () =
    Config.with_config Config.default (fun cfg ->
        let* _ = T.check_err ~msg:"apply closed" (Raw_transport.apply_config cfg ctx_c) in
        Ok ())
  in
  let* _ = T.check_err ~msg:"tls closed" (Raw_transport.set_tls_hooks None ctx_c) in
  let* () =
    Request.with_request "http://example.com" (fun rq ->
        let* _ = T.check_err ~msg:"send closed" (Raw_transport.send rq ctx_c) in
        Event_loop.with_loop (fun lp ->
            let* _ =
              T.check_err ~msg:"send_multi closed"
                (Raw_transport.send_multi lp [ rq ] ctx_c)
            in
            Ok ()))
  in
  let* () = Raw_transport.global_cleanup () in
  let* () =
    Client.with_client
      ~config:(Config.default |> Config.with_modality Types.Modality.Async)
      (fun async_no_loop ->
        let* _ = T.check_err ~msg:"empty multi" (Multi.send_multi async_no_loop []) in
        Request.with_request (Loopback_server.url "/hello" srv) (fun rq ->
            let* _ =
              T.check_err ~msg:"async without loop"
                (Multi.send_multi async_no_loop [ rq ])
            in
            Ok ()))
  in
  Client.with_client (fun cli ->
      let _ = Client.set_apple_use_nsurlsession false cli in
      Request.with_request (Loopback_server.url "/hello" srv) (fun r1 ->
          Request.with_request (Loopback_server.url "/echo" srv) (fun r2 ->
              let* futs =
                Multi.send_multi
                  ~on_progress:(fun _ _ -> Ok ())
                  cli [ r1; r2 ]
              in
              let* () =
                iter_list
                  (fun f ->
                    let* resp = Future.await f in
                    let* () = Response.close resp in
                    Future.close f)
                  futs
              in
              let* _ =
                T.check_err ~msg:"multi progress err"
                  (Multi.send_multi
                     ~on_progress:(fun _ _ ->
                       Error (Error.make ~operation:"mprog" Error.Canceled))
                     cli [ r1 ])
              in
              Ok ())))

(** Tests [Ws], [Sse], and live [Oauth2.localhost_intercept].
    @param srv Running loopback server.
    @return [Ok ()] or [Error err]. *)
let test_ws_sse_and_oauth_intercept srv =
  let ws_ops =
    [
      Ws.Opcode.Continuation;
      Ws.Opcode.Text;
      Ws.Opcode.Binary;
      Ws.Opcode.Close;
      Ws.Opcode.Ping;
      Ws.Opcode.Pong;
    ]
  in
  let* () =
    iter_list
      (fun op ->
        let* op2 = T.check_ok ~msg:"ws op" (Ws.Opcode.of_c_int (Ws.Opcode.to_c_int op)) in
        T.check_true ~msg:"ws op eq"
          (Ws.Opcode.equal op op2
          && String.length (Format.asprintf "%a" Ws.Opcode.pp op) > 0))
      ws_ops
  in
  let* _ = T.check_err ~msg:"ws bad op" (Ws.Opcode.of_c_int 99) in
  let ws_states = [ Ws.State.Connecting; Ws.State.Open; Ws.State.Closing; Ws.State.Closed ] in
  let* () =
    iter_list
      (fun st ->
        let* st2 = T.check_ok ~msg:"ws st" (Ws.State.of_c_int (Ws.State.to_c_int st)) in
        T.check_true ~msg:"ws st eq"
          (Ws.State.equal st st2
          && String.length (Format.asprintf "%a" Ws.State.pp st) > 0))
      ws_states
  in
  let* _ = T.check_err ~msg:"ws bad st" (Ws.State.of_c_int 99) in
  let sse_states =
    [ Sse.State.Connecting; Sse.State.Connected; Sse.State.Reconnecting; Sse.State.Closed ]
  in
  let* () =
    iter_list
      (fun st ->
        let* st2 = T.check_ok ~msg:"sse st" (Sse.State.of_c_int (Sse.State.to_c_int st)) in
        T.check_true ~msg:"sse st eq"
          (Sse.State.equal st st2
          && String.length (Format.asprintf "%a" Sse.State.pp st) > 0))
      sse_states
  in
  let* _ = T.check_err ~msg:"sse bad st" (Sse.State.of_c_int 99) in
  let* h_ws = Types.Header_name.of_string "X-Ws" in
  let* () =
    Request.with_request (Loopback_server.ws_url "/ws" srv) (fun rq ->
        let* _ =
          T.check_err ~msg:"ws bad hdr"
            (Ws.init
               ~config:
                 { Ws.Config.default with custom_headers = [ (h_ws, "a\nb") ] }
               rq)
        in
        let* _ =
          T.check_err ~msg:"ws bad subproto"
            (Ws.init
               ~config:{ Ws.Config.default with subprotocols = [ "a\rb" ] }
               rq)
        in
        let* () = Ws.set_tls_hooks None rq in
        let* () =
          Ws.init
            ~config:
              {
                custom_headers = [ (h_ws, "1") ];
                subprotocols = [ "chat"; "v2" ];
                masking_preference = true;
              }
            rq
        in
        Ws.free rq)
  in
  let ws_msgs = ref [] in
  let ws_closed_code = ref 0 in
  let ws_errs = ref 0 in
  let* () =
    Event_loop.with_loop (fun lp ->
        Client.with_client (fun cli ->
            let _ = Client.set_apple_use_nsurlsession false cli in
            let* () = Client.attach_loop (Some lp) cli in
            Request.with_request (Loopback_server.ws_url "/ws" srv) (fun rq ->
                let* () = Ws.init rq in
                let ws_sent_close = ref false in
                let handlers : Ws.Handlers.t =
                  {
                    on_message =
                      (fun ev ->
                        ws_msgs := Bytes.to_string ev.payload :: !ws_msgs;
                        if not !ws_sent_close then (
                          ws_sent_close := true;
                          let _ =
                            Ws.send ~opcode:Ws.Opcode.Close
                              (Payload.of_string "\x03\xe8")
                              rq
                          in
                          ());
                        Ok ());
                    on_error =
                      (fun _ ->
                        incr ws_errs;
                        Ok ());
                    on_close =
                      (fun code ->
                        ws_closed_code := code;
                        let _ = Event_loop.stop lp in
                        Ok ());
                  }
                in
                let* () = Ws.async_connect ~handlers cli rq in
                let* () = Ws.send_text "hello_ws" rq in
                let* () = Ws.send_binary (Payload.of_string "bin_ws") rq in
                let* () =
                  Ws.send_async ~opcode:Ws.Opcode.Text (Payload.of_string "async_ws") rq
                in
                let rec spin n =
                  if n <= 0 || !ws_closed_code <> 0 then Ok ()
                  else (
                    Thread.delay 0.01;
                    let* () = Event_loop.tick lp in
                    spin (n - 1))
                in
                let* () = spin 30 in
                let* () = Ws.free rq in
                T.check_true ~msg:"ws async echoed & closed"
                  (!ws_msgs <> [] && !ws_closed_code = 1000))))
  in
  let* () =
    Client.with_client (fun cli_reg ->
        let _ = Client.set_apple_use_nsurlsession false cli_reg in
        Request.with_request "ws://127.0.0.1:1/ws" (fun rq_reg ->
            let* () = Ws.init rq_reg in
            let _ =
              Ws.async_register
                ~handlers:
                  {
                    on_message = (fun _ -> Ok ());
                    on_error = (fun _ -> incr ws_errs; Ok ());
                    on_close = (fun _ -> Ok ());
                  }
                cli_reg rq_reg
            in
            Ws.free rq_reg))
  in
  let* () =
    Client.with_client (fun cli ->
        let _ = Client.set_apple_use_nsurlsession false cli in
        Cancel_token.with_token (fun tok ->
            let* () = Cancel_token.cancel tok in
            Request.with_request "ws://127.0.0.1:1/ws" (fun rq_err ->
                let* rbox_err = Request.to_raw_box rq_err in
                let _ = Ffi_bridge.request_set_url rbox_err "" in
                let _ =
                  Ws.sync_read_loop
                    ~handlers:
                      {
                        on_message = (fun _ -> Ok ());
                        on_error = (fun _ -> incr ws_errs; Ok ());
                        on_close = (fun _ -> Ok ());
                      }
                    cli rq_err
                in
                let _ =
                  Ws.sync_read_loop ~cancel_token:tok
                    ~handlers:
                      {
                        on_message = (fun _ -> Ok ());
                        on_error = (fun _ -> incr ws_errs; Ok ());
                        on_close = (fun _ -> Ok ());
                      }
                    cli rq_err
                in
                let* () = Ws.init rq_err in
                let _ = Ws.close_frame rq_err in
                Ws.free rq_err)))
  in
  let sse_events = ref [] in
  let sse_closed = ref false in
  let sse_errs = ref 0 in
  let* () =
    Client.with_client (fun cli ->
        let _ = Client.set_apple_use_nsurlsession false cli in
        let* () =
          Request.with_request (Loopback_server.url "/sse" srv) (fun rq ->
              let* _ =
                T.check_err ~msg:"sse crlf id"
                  (Sse.init
                     ~config:{ Sse.Config.default with last_event_id = Some "a\nb" }
                     rq)
              in
              let* () =
                Sse.init
                  ~config:{ Sse.Config.default with last_event_id = Some "0" }
                  rq
              in
              Cancel_token.with_token (fun tok ->
                  let handlers : Sse.Handlers.t =
                    {
                      on_event =
                        (fun ev ->
                          sse_events := ev.data :: !sse_events;
                          let _ = Cancel_token.cancel tok in
                          Ok ());
                      on_error =
                        (fun _ ->
                          incr sse_errs;
                          Ok ());
                      on_close =
                        (fun () ->
                          sse_closed := true;
                          Ok ());
                    }
                  in
                  let* () = Sse.sync_read_loop ~cancel_token:tok ~handlers cli rq in
                  Sse.free rq))
        in
        let* () =
          Request.with_request "http://127.0.0.1:1/sse" (fun rq_bad ->
              let* () = Sse.init rq_bad in
              let _ =
                Sse.sync_read_loop
                  ~handlers:
                    {
                      on_event = (fun _ -> Ok ());
                      on_error = (fun _ -> incr sse_errs; Ok ());
                      on_close = (fun () -> Ok ());
                    }
                  cli rq_bad
              in
              Sse.free rq_bad)
        in
        Event_loop.with_loop (fun lp ->
            let* () = Client.attach_loop (Some lp) cli in
            Request.with_request (Loopback_server.url "/sse" srv) (fun rq_a ->
                let* () = Sse.init rq_a in
                let* () =
                  Sse.async_register
                    ~handlers:
                      {
                        on_event = (fun ev -> sse_events := ev.data :: !sse_events; Ok ());
                        on_error = (fun _ -> incr sse_errs; Ok ());
                        on_close = (fun () -> sse_closed := true; Ok ());
                      }
                    cli rq_a
                in
                let* () = Event_loop.run lp in
                Sse.free rq_a)))
  in
  let* () = T.check_true ~msg:"sse received" (!sse_events <> []) in
  let sock = Unix.socket Unix.PF_INET Unix.SOCK_STREAM 0 in
  Unix.setsockopt sock Unix.SO_REUSEADDR true;
  Unix.bind sock (Unix.ADDR_INET (Unix.inet_addr_loopback, 0));
  let port_int =
    match Unix.getsockname sock with
    | Unix.ADDR_INET (_, p) -> p
    | Unix.ADDR_UNIX _ -> 18991
  in
  Unix.close sock;
  let* oauth_port = Types.Port.of_int port_int in
  let bth =
    Thread.create
      (fun p ->
        let rec loop_conn left =
          if left <= 0 then ()
          else
            let cs = Unix.socket Unix.PF_INET Unix.SOCK_STREAM 0 in
            try
              Unix.connect cs (Unix.ADDR_INET (Unix.inet_addr_loopback, p));
              let msg =
                "GET /cb?code=auth77&state=st88 HTTP/1.1\r\nHost: 127.0.0.1\r\nConnection: close\r\n\r\n"
              in
              ignore (Unix.write_substring cs msg 0 (String.length msg));
              let rbuf = Bytes.create 256 in
              ignore (Unix.read cs rbuf 0 256);
              Unix.close cs
            with Unix.Unix_error _ ->
              Unix.close cs;
              Thread.delay 0.01;
              loop_conn (left - 1)
        in
        loop_conn 50)
      port_int
  in
  let* intercepted = Oauth2.localhost_intercept oauth_port in
  Thread.join bth;
  T.check_true ~msg:"intercepted code/state"
    (intercepted.code = Some "auth77" && intercepted.state = Some "st88")

(** Tests [Domains], [Effects], and all object-oriented [Classes].
    @param srv Running loopback server.
    @return [Ok ()] or [Error err]. *)
let test_domains_effects_and_classes srv =
  let rec_doms = Domains.recommended_domains () in
  let* () = T.check_true ~msg:"rec_doms >= 1" (rec_doms >= 1) in
  let* _ =
    T.check_err ~msg:"domains 0"
      (Domains.run_pool ~domains:0 [ (fun _ -> Ok 1) ])
  in
  let* emp_d = Domains.run_pool [] in
  let* () = T.check_true ~msg:"domains empty" (emp_d = []) in
  let* _ =
    T.check_err ~msg:"domains bad base_url"
      (Domains.run_pool ~domains:1 ~base_url:"bad\r\n" [ (fun _ -> Ok 1) ])
  in
  let* _ =
    T.check_err ~msg:"domains task exn"
      (Domains.run_pool ~domains:1 [ (fun _ -> failwith "task_exn") ])
  in
  let specs : Domains.request_spec list =
    [
      {
        method_ = Types.Method.Get;
        url = "/hello";
        headers = [];
        body = Payload.empty;
      };
      {
        method_ = Types.Method.Post;
        url = "/echo";
        headers = [];
        body = Payload.of_string "dom_payload";
      };
    ]
  in
  let* snaps =
    Domains.send_batch ~domains:2 ~base_url:(Loopback_server.url "" srv) specs
  in
  let* () = T.check_true ~msg:"2 domain snaps" (List.length snaps = 2) in
  let* closed_lp = Event_loop.init () in
  let* () = Event_loop.close closed_lp in
  let* _ = T.check_err ~msg:"effects closed loop" (Effects.run closed_lp []) in
  let* () =
    Event_loop.with_loop (fun lp ->
        let* emp_e = Effects.run lp [] in
        let* () = T.check_true ~msg:"effects empty" (emp_e = []) in
        let* t1 = Types.Timeout_ms.of_int 5 in
        Raw_transport.with_transport (fun rctx ->
            Request.with_request (Loopback_server.url "/hello" srv) (fun rq ->
                let* futs = Raw_transport.send_multi lp [ rq ] rctx in
                match futs with
                | [ fut ] ->
                    let* outs =
                      Effects.run lp
                        [
                          (fun () ->
                            Effects.yield_fiber ();
                            let* () = Effects.sleep t1 in
                            let+ snap = Effects.await_future fut in
                            Bytes.to_string snap.body);
                          (fun () ->
                            Effects.yield_fiber ();
                            Ok "peer_ok");
                        ]
                    in
                    let* () = Future.close fut in
                    T.check_true ~msg:"effects fiber results"
                      (outs = [ "GET /hello"; "peer_ok" ])
                | _ -> Error (Error.make ~operation:"eff" Error.Invalid_argument))))
  in
  let* () =
    Event_loop.with_loop (fun lp ->
        let* t1 = Types.Timeout_ms.of_int 5 in
        let* fut_pend = Future.create () in
        let* pend_res =
          Effects.run lp
            [
              (fun () ->
                let* _ =
                  T.check_err ~msg:"await pend canceled"
                    (Effects.await_future fut_pend)
                in
                Ok 11);
              (fun () ->
                let* () = Effects.sleep t1 in
                let* () = Future.cancel fut_pend in
                Ok 22);
            ]
        in
        let* () = Future.close fut_pend in
        let* () = T.check_true ~msg:"pend_res" (pend_res = [ 11; 22 ]) in
        let* fut_c = Future.create () in
        let* () = Future.cancel fut_c in
        let* res_err =
          Effects.run lp
            [
              (fun () ->
                let* _ = T.check_err ~msg:"await canceled" (Effects.await_future fut_c) in
                Ok 1);
            ]
        in
        let* () = Future.close fut_c in
        let* () = T.check_true ~msg:"handled err fut" (res_err = [ 1 ]) in
        let* _ =
          T.check_err ~msg:"fiber exn"
            (Effects.run lp [ (fun () -> failwith "fiber_boom") ])
        in
        let outer_pings = ref 0 in
        let passthrough_res =
          Effect.Deep.try_with
            (fun () ->
              Effects.run lp
                [
                  (fun () ->
                    Effect.perform Unhandled_ping;
                    Ok 55);
                ])
            ()
            {
              effc =
                (fun (type b) (eff : b Effect.t) ->
                  match eff with
                  | Unhandled_ping ->
                      Some
                        (fun (k : (b, _) Effect.Deep.continuation) ->
                          incr outer_pings;
                          Effect.Deep.continue k ())
                  | _ -> None);
            }
        in
        T.check_true ~msg:"unhandled passthrough"
          (passthrough_res = Ok [ 55 ] && !outer_pings = 1))
  in
  let ext_fail_hooks : Event_loop.External_hooks.t =
    {
      add_fd = (fun _ _ -> Ok ());
      mod_fd = (fun _ _ -> Ok ());
      remove_fd = (fun _ -> Ok ());
      add_timer = (fun _ -> Error (Error.make ~operation:"ext_tm" Error.Not_supported));
      cancel_timer = (fun _ -> Ok ());
      wakeup = (fun () -> Ok ());
    }
  in
  let* lp_ext = Event_loop.init_external ext_fail_hooks in
  let* sleep_err_res =
    Effects.run lp_ext
      [
        (fun () ->
          let* _ = T.check_err ~msg:"sleep err" (Effects.sleep Types.Timeout_ms.seconds_3) in
          Ok 7);
      ]
  in
  let* () = Event_loop.close lp_ext in
  let* () = T.check_true ~msg:"sleep err resumed" (sleep_err_res = [ 7 ]) in
  let* h_raw = Headers.create () in
  let h_obj = new Classes.headers_obj h_raw in
  let* k_h = Types.Header_name.of_string "X-Obj" in
  let _ = h_obj#raw_handle in
  let* () = h_obj#add k_h "1" in
  let* () = h_obj#add_raw "X-Obj2" "2" in
  let* _ = h_obj#get k_h in
  let* _ = h_obj#count in
  let* _ = h_obj#to_list in
  let* () = h_obj#remove k_h in
  let _ = h_obj#is_closed in
  let* () = h_obj#close in
  let* j_raw = Cookie_jar.create () in
  let j_obj = new Classes.cookie_jar_obj j_raw in
  let _ = j_obj#raw_handle in
  let* () = j_obj#set "k" "v" in
  let* _ = j_obj#get "k" in
  let* () = j_obj#parse_set_cookie "k2=v2; Path=/" in
  let* _ = j_obj#build_header () in
  let* _ = j_obj#count in
  let* _ = j_obj#cookies in
  let _ = j_obj#is_closed in
  let* () = j_obj#close in
  let* l_raw = Event_loop.init () in
  let l_obj = new Classes.event_loop_obj l_raw in
  let _ = l_obj#raw_handle in
  let* _ = l_obj#backend in
  let* tid = l_obj#add_timer ~timeout:Types.Timeout_ms.seconds_3 (fun _ -> Ok ()) in
  let* () = l_obj#cancel_timer tid in
  let* () = l_obj#wakeup in
  let* () = l_obj#tick in
  let* () = l_obj#stop in
  let* () = l_obj#run in
  let _ = l_obj#is_closed in
  let* c_raw = Client.create () in
  let _ = Client.set_apple_use_nsurlsession false c_raw in
  let c_obj = new Classes.client_obj c_raw in
  let _ = c_obj#raw_handle in
  let* () = c_obj#set_base_url (Some (Loopback_server.url "" srv)) in
  let* _ = c_obj#base_url in
  let* () = c_obj#attach_loop (Some l_obj) in
  let* () = c_obj#attach_loop None in
  let* _ = c_obj#get "/hello" in
  let* _ = c_obj#post ~body:(Payload.of_string "x") "/echo" in
  let* rq_raw = Request.create (Loopback_server.url "/hello" srv) in
  let rq_obj = new Classes.request_obj rq_raw in
  let* () = rq_obj#set_url (Loopback_server.url "/hello" srv) in
  let* _ = rq_obj#url in
  let* () = rq_obj#set_method Types.Method.Get in
  let* _ = rq_obj#method_ in
  let* () = rq_obj#add_header k_h "v" in
  let* _ = rq_obj#header k_h in
  let* _ = rq_obj#headers in
  let* () = rq_obj#set_body Payload.empty in
  let* _ = rq_obj#body_length in
  let* rs_obj = c_obj#send_obj rq_obj in
  let _ = rs_obj#raw_handle in
  let* _ = rs_obj#status in
  let* _ = rs_obj#is_success in
  let* _ = rs_obj#header k_h in
  let* _ = rs_obj#headers_list in
  let* _ = rs_obj#body_string in
  let* _ = rs_obj#body_bytes in
  let* _ = rs_obj#to_snapshot in
  let _ = rs_obj#is_closed in
  let* () = rs_obj#close in
  let _ = rq_obj#is_closed in
  let* () = rq_obj#close in
  let* ws_rq = Request.create (Loopback_server.ws_url "/ws" srv) in
  let ws_obj = new Classes.ws_session_obj c_raw ws_rq in
  let* () =
    Cancel_token.with_token (fun tok ->
        let* () = Cancel_token.cancel tok in
        let _ =
          ws_obj#sync_read_loop ~cancel_token:tok
            ~handlers:
              {
                on_message = (fun _ -> Ok ());
                on_error = (fun _ -> Ok ());
                on_close = (fun _ -> Ok ());
              }
            ()
        in
        Ok ())
  in
  let* () = ws_obj#init () in
  let _ = ws_obj#send_text "x" in
  let _ = ws_obj#send_binary Payload.empty in
  let _ = ws_obj#close_frame () in
  let _ = ws_obj#is_closed in
  let* () = ws_obj#close in
  let* () = ws_obj#close in
  let* sse_rq = Request.create (Loopback_server.url "/sse" srv) in
  let sse_obj = new Classes.sse_session_obj c_raw sse_rq in
  let* () = sse_obj#init () in
  let* () = c_obj#attach_loop (Some l_obj) in
  let* () =
    sse_obj#async_register
      ~handlers:
        {
          on_event = (fun _ -> Ok ());
          on_error = (fun _ -> Ok ());
          on_close = (fun () -> Ok ());
        }
  in
  let* () =
    Cancel_token.with_token (fun tok ->
        let* () = Cancel_token.cancel tok in
        let _ =
          sse_obj#sync_read_loop ~cancel_token:tok
            ~handlers:
              {
                on_event = (fun _ -> Ok ());
                on_error = (fun _ -> Ok ());
                on_close = (fun () -> Ok ());
              }
            ()
        in
        Ok ())
  in
  let _ = sse_obj#is_closed in
  let* () = sse_obj#close in
  let* () = sse_obj#close in
  let _ = c_obj#is_closed in
  let* () = c_obj#close in
  l_obj#close

(** Suite entrypoint running all loopback transport and streaming test cases. *)
let () =
  T.run_suite "transport_and_streams"
    [
      T.test "client_verbs_and_streaming" (fun () ->
          Loopback_server.with_server test_client_verbs_and_streaming);
      T.test "raw_transport_and_multi" (fun () ->
          Loopback_server.with_server test_raw_transport_and_multi);
      T.test "ws_sse_and_oauth_intercept" (fun () ->
          Loopback_server.with_server test_ws_sse_and_oauth_intercept);
      T.test "domains_effects_and_classes" (fun () ->
          Loopback_server.with_server test_domains_effects_and_classes);
    ]
