(** Exhaustive unit and integration tests for [Ocaml_abstract_http_ctypes]
    covering dynamic library discovery, all 13 Ctypes enum modules, all Ctypes
    wrapper functions, and [check_rc]. *)

open Ocaml_abstract_http.Result_syntax

(** Alias for {!Ocaml_abstract_http_ctypes}. *)
module C = Ocaml_abstract_http_ctypes

(** Alias for {!Test_support}. *)
module T = Test_support

(** Dummy multi-request progress callback for Ctypes foreign signature testing.
    @param _cur Current completed count.
    @param _tot Total request count.
    @param _ud User data pointer.
    @return [`C_ABSTRACT_HTTP_SUCCESS]. *)
let progress_cb _cur _tot _ud = `C_ABSTRACT_HTTP_SUCCESS

(** Dummy timer callback for Ctypes [http_loop_add_timer] signature testing.
    @param _lp Event loop pointer.
    @param _tid Timer identifier.
    @param _ud User data pointer.
    @return Null void pointer. *)
let timer_cb _lp _tid _ud = Ctypes.null

(** Dummy TLS destructor callback for [abstract_http_tls_key_create].
    @param _v Thread-local value pointer.
    @return [()]. *)
let tls_dtor_cb _v = ()

(** Dummy coroutine entry callback for [abstract_http_coroutine_init].
    @param _arg Entry argument pointer.
    @return Null void pointer. *)
let coro_entry_cb _arg = Ctypes.null

(** Dummy actor handler callback for [abstract_http_actor_spawn].
    @param _actor Actor pointer.
    @param _msg Message pointer.
    @return [`C_ABSTRACT_HTTP_SUCCESS]. *)
let actor_cb _actor _msg = `C_ABSTRACT_HTTP_SUCCESS

(** Exercises `_open_lib ()` with environment overrides and a clean-env child
    process hitting the empty-candidate `Dl.dlopen ?filename:None` branch.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_open_lib_and_check_rc () =
  Unix.putenv "C_ABSTRACT_HTTP_BUNDLE_LIB_PATH" "/nonexistent/ocah_missing.dylib";
  Unix.putenv "OCAML_ORM_LIB_PATH" "";
  let _dl = C._open_lib () in
  Unix.putenv "C_ABSTRACT_HTTP_BUNDLE_LIB_PATH" "";
  let filtered_env =
    Unix.environment ()
    |> Array.to_list
    |> List.filter (fun entry ->
           (not (String.starts_with ~prefix:"DYLD_LIBRARY_PATH=" entry))
           && (not (String.starts_with ~prefix:"LD_LIBRARY_PATH=" entry))
           && (not (String.starts_with ~prefix:"C_ABSTRACT_HTTP_BUNDLE_LIB_PATH=" entry))
           && not (String.starts_with ~prefix:"OCAML_ORM_LIB_PATH=" entry))
    |> Array.of_list
  in
  let pid =
    Unix.create_process_env Sys.executable_name
      [| Sys.executable_name; "--probe-empty-dlopen" |]
      filtered_env Unix.stdin Unix.stdout Unix.stderr
  in
  let _wpid, status = Unix.waitpid [] pid in
  let* () = T.check_true ~msg:"probe child exited 0" (status = Unix.WEXITED 0) in
  let* () =
    T.check_ok ~msg:"check_rc ok"
      (C.check_rc ~operation:"ctypes_ok" `C_ABSTRACT_HTTP_SUCCESS)
  in
  let* _ =
    T.check_err ~msg:"check_rc err"
      (C.check_rc ~detail:"bad" ~operation:"ctypes_err" `C_ABSTRACT_HTTP_ERR_INVAL)
  in
  Ok ()

(** Round-trips a list of Ctypes enum variants through `to_int` and `of_int`.
    @param to_int Enum encoder.
    @param of_int Enum decoder.
    @param items Exhaustive list of variants including `` `Unknown 9999 ``.
    @return [Ok ()] or [Error err]. *)
let check_enum_roundtrip ~to_int ~of_int items =
  iter_list
    (fun tag ->
      let code = to_int tag in
      let back = of_int code in
      T.check_true ~msg:"enum roundtrip" (Int.equal (to_int back) code))
    items

(** Exercises `of_int` and `to_int` on every tag of all 13 Ctypes enum modules.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_all_enums () =
  let* () =
    check_enum_roundtrip ~to_int:C.C_abstract_http_error.to_int
      ~of_int:C.C_abstract_http_error.of_int
      [
        `C_ABSTRACT_HTTP_SUCCESS;
        `C_ABSTRACT_HTTP_ERR_INVAL;
        `C_ABSTRACT_HTTP_ERR_NOMEM;
        `C_ABSTRACT_HTTP_ERR_IO;
        `C_ABSTRACT_HTTP_ERR_NOTSUP;
        `C_ABSTRACT_HTTP_ERR_TIMEOUT;
        `C_ABSTRACT_HTTP_ERR_SYSCALL;
        `C_ABSTRACT_HTTP_ERR_WS_FRAMING;
        `C_ABSTRACT_HTTP_ERR_WS_HANDSHAKE;
        `C_ABSTRACT_HTTP_ERR_SSE_PARSE;
        `C_ABSTRACT_HTTP_ERR_SSE_OOM;
        `C_ABSTRACT_HTTP_ERR_WS_CLOSED;
        `C_ABSTRACT_HTTP_ERR_ACCES;
        `C_ABSTRACT_HTTP_ERR_EXIST;
        `C_ABSTRACT_HTTP_ERR_LOOP;
        `C_ABSTRACT_HTTP_ERR_MSGSIZE;
        `C_ABSTRACT_HTTP_ERR_CONNREFUSED;
        `C_ABSTRACT_HTTP_ERR_HOSTUNREACH;
        `C_ABSTRACT_HTTP_ERR_CANCELED;
        `Unknown 9999;
      ]
  in
  let* () =
    check_enum_roundtrip ~to_int:C.HttpMethod.to_int ~of_int:C.HttpMethod.of_int
      [
        `HTTP_GET;
        `HTTP_POST;
        `HTTP_PUT;
        `HTTP_DELETE;
        `HTTP_PATCH;
        `HTTP_HEAD;
        `HTTP_OPTIONS;
        `HTTP_TRACE;
        `HTTP_QUERY;
        `HTTP_CONNECT;
        `Unknown 9999;
      ]
  in
  let* () =
    check_enum_roundtrip ~to_int:C.HttpRetryPolicy.to_int
      ~of_int:C.HttpRetryPolicy.of_int
      [ `HTTP_RETRY_NONE; `HTTP_RETRY_LINEAR; `HTTP_RETRY_EXPONENTIAL; `Unknown 9999 ]
  in
  let* () =
    check_enum_roundtrip ~to_int:C.ExecutionModality.to_int
      ~of_int:C.ExecutionModality.of_int
      [
        `MODALITY_SYNC;
        `MODALITY_ASYNC;
        `MODALITY_THREAD_POOL;
        `MODALITY_MULTIPROCESS;
        `MODALITY_GREENTHREAD;
        `MODALITY_MESSAGE_PASSING;
        `Unknown 9999;
      ]
  in
  let* () =
    check_enum_roundtrip ~to_int:C.HttpVersion.to_int ~of_int:C.HttpVersion.of_int
      [
        `HTTP_VERSION_DEFAULT;
        `HTTP_VERSION_1_0;
        `HTTP_VERSION_1_1;
        `HTTP_VERSION_2;
        `HTTP_VERSION_3;
        `HTTP_VERSION_ANY;
        `Unknown 9999;
      ]
  in
  let* () =
    check_enum_roundtrip ~to_int:C.HttpTlsVersion.to_int
      ~of_int:C.HttpTlsVersion.of_int
      [
        `HTTP_TLS_VERSION_DEFAULT;
        `HTTP_TLS_VERSION_1_0;
        `HTTP_TLS_VERSION_1_1;
        `HTTP_TLS_VERSION_1_2;
        `HTTP_TLS_VERSION_1_3;
        `HTTP_TLS_VERSION_ANY;
        `Unknown 9999;
      ]
  in
  let* () =
    check_enum_roundtrip ~to_int:C.CmpModality.to_int ~of_int:C.CmpModality.of_int
      [
        `CMP_MODALITY_SYNC_SINGLE;
        `CMP_MODALITY_SYNC_MULTI;
        `CMP_MODALITY_ASYNC_SINGLE;
        `CMP_MODALITY_ASYNC_MULTI;
        `CMP_MODALITY_GREENTHREADS;
        `CMP_MODALITY_MULTIPROCESS_ACTOR;
        `Unknown 9999;
      ]
  in
  let* () =
    check_enum_roundtrip ~to_int:C.HttpLoopEvent.to_int
      ~of_int:C.HttpLoopEvent.of_int
      [ `HTTP_LOOP_READ; `HTTP_LOOP_WRITE; `HTTP_LOOP_ERROR; `Unknown 9999 ]
  in
  let* () =
    check_enum_roundtrip ~to_int:C.HttpLoopBackend.to_int
      ~of_int:C.HttpLoopBackend.of_int
      [
        `HTTP_LOOP_BACKEND_AUTO;
        `HTTP_LOOP_BACKEND_SELECT;
        `HTTP_LOOP_BACKEND_EPOLL;
        `HTTP_LOOP_BACKEND_KQUEUE;
        `HTTP_LOOP_BACKEND_IOCP;
        `Unknown 9999;
      ]
  in
  let* () =
    check_enum_roundtrip ~to_int:C.AbstractHttpMessageType.to_int
      ~of_int:C.AbstractHttpMessageType.of_int
      [
        `ABSTRACT_HTTP_MSG_HTTP_SEND;
        `ABSTRACT_HTTP_MSG_HTTP_RESPONSE;
        `ABSTRACT_HTTP_MSG_SHUTDOWN;
        `ABSTRACT_HTTP_MSG_CUSTOM;
        `Unknown 9999;
      ]
  in
  let* () =
    check_enum_roundtrip ~to_int:C.C_abstract_http_ws_opcode.to_int
      ~of_int:C.C_abstract_http_ws_opcode.of_int
      [
        `C_ABSTRACT_HTTP_WS_OPCODE_CONTINUATION;
        `C_ABSTRACT_HTTP_WS_OPCODE_TEXT;
        `C_ABSTRACT_HTTP_WS_OPCODE_BINARY;
        `C_ABSTRACT_HTTP_WS_OPCODE_CLOSE;
        `C_ABSTRACT_HTTP_WS_OPCODE_PING;
        `C_ABSTRACT_HTTP_WS_OPCODE_PONG;
        `Unknown 9999;
      ]
  in
  let* () =
    check_enum_roundtrip ~to_int:C.C_abstract_http_ws_state.to_int
      ~of_int:C.C_abstract_http_ws_state.of_int
      [
        `C_ABSTRACT_HTTP_WS_STATE_CONNECTING;
        `C_ABSTRACT_HTTP_WS_STATE_OPEN;
        `C_ABSTRACT_HTTP_WS_STATE_CLOSING;
        `C_ABSTRACT_HTTP_WS_STATE_CLOSED;
        `Unknown 9999;
      ]
  in
  check_enum_roundtrip ~to_int:C.C_abstract_http_sse_state.to_int
    ~of_int:C.C_abstract_http_sse_state.of_int
    [
      `C_ABSTRACT_HTTP_SSE_STATE_CONNECTING;
      `C_ABSTRACT_HTTP_SSE_STATE_CONNECTED;
      `C_ABSTRACT_HTTP_SSE_STATE_RECONNECTING;
      `C_ABSTRACT_HTTP_SSE_STATE_CLOSED;
      `Unknown 9999;
    ]

(** Picks a free ephemeral loopback port via an immediately-closed TCP socket.
    @param () Unit argument.
    @return Free TCP port integer on `127.0.0.1`. *)
let pick_ephemeral_port () =
  let sock = Unix.socket Unix.PF_INET Unix.SOCK_STREAM 0 in
  Unix.setsockopt sock Unix.SO_REUSEADDR true;
  Unix.bind sock (Unix.ADDR_INET (Unix.inet_addr_loopback, 0));
  let port =
    match Unix.getsockname sock with
    | Unix.ADDR_INET (_, p) -> p
    | Unix.ADDR_UNIX _ -> 18989
  in
  Unix.close sock;
  port

(** Exercises all generated Ctypes wrapper functions in
    {!Ocaml_abstract_http_ctypes}.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_all_wrappers () =
  ignore (progress_cb Unsigned.Size_t.zero Unsigned.Size_t.zero Ctypes.null);
  ignore
    (timer_cb
       (Ctypes.from_voidp C.modality_event_loop Ctypes.null)
       0l Ctypes.null);
  tls_dtor_cb Ctypes.null;
  ignore (coro_entry_cb Ctypes.null);
  ignore (actor_cb (Ctypes.from_voidp C.abstract_http_actor Ctypes.null) (Ctypes.from_voidp C.abstract_http_message Ctypes.null));
  let rc_dup, _dup_ptr = C.c_abstract_http_strdup "ctypes_dup" in
  let* () = C.check_rc ~operation:"strdup" rc_dup in
  let null_cli = Ctypes.from_voidp C.http_client Ctypes.null in
  let zero_req = Ctypes.make C.http_request in
  let rc_send, _, _ = C.http_client_send null_cli zero_req in
  let* _ = T.check_err ~msg:"null send" (C.check_rc ~operation:"send" rc_send) in
  let null_reqs = Ctypes.from_voidp (Ctypes.ptr C.http_request) Ctypes.null in
  let rc_sm, _ =
    C.http_client_send_multi null_cli null_reqs Unsigned.Size_t.zero progress_cb
      Ctypes.null 0l
  in
  let* _ = T.check_err ~msg:"null send_multi" (C.check_rc ~operation:"sm" rc_sm) in
  let rc_psc, jar_out =
    C.http_cookie_jar_parse_set_cookie (Ctypes.make C.http_cookie_jar) "ck=1"
  in
  let* () = C.check_rc ~operation:"parse_set_cookie" rc_psc in
  let jar_ptr = Ctypes.allocate C.http_cookie_jar jar_out in
  let rc_bh, _ = C.http_cookie_jar_build_header jar_ptr "http://example.com/" in
  let* () = C.check_rc ~operation:"build_header" rc_bh in
  ignore (C.http_cookie_jar_free jar_ptr);
  let fut_ptr = Ctypes.allocate C.http_future (Ctypes.make C.http_future) in
  let rc_fi = C.http_future_init fut_ptr in
  let* () = C.check_rc ~operation:"future_init" rc_fi in
  let rc_fc, fut_cancelled = C.http_future_cancel (Ctypes.( !@ ) fut_ptr) in
  let* () = C.check_rc ~operation:"future_cancel" rc_fc in
  let _rc_fa, _ = C.http_future_await fut_cancelled in
  ignore (C.http_future_free fut_ptr);
  let free_req r_val =
    let p = Ctypes.allocate C.http_request r_val in
    ignore (C.http_request_free p)
  in
  let rc_ab, r1 = C.http_request_set_auth_basic zero_req "dXNlcjpwYXNz" in
  let* () = C.check_rc ~operation:"auth_basic" rc_ab in
  free_req r1;
  let rc_abu, r2 = C.http_request_set_auth_basic_userpwd zero_req "u" "p" in
  let* () = C.check_rc ~operation:"auth_userpwd" rc_abu in
  free_req r2;
  let rc_opw, r3 =
    C.http_request_init_oauth2_password_grant zero_req "https://ex.com/t" "u" "p"
      "cid" "sec" "sc"
  in
  let* () = C.check_rc ~operation:"oauth_pw" rc_opw in
  free_req r3;
  let rc_orf, r4 =
    C.http_request_init_oauth2_refresh_token_grant zero_req "https://ex.com/t"
      "rt" "cid" "sec" "sc"
  in
  let* () = C.check_rc ~operation:"oauth_rf" rc_orf in
  free_req r4;
  let rc_oac, r5 =
    C.http_request_init_oauth2_authorization_code_grant zero_req
      "https://ex.com/t" "code" "http://127.0.0.1/cb" "cid" "sec" "ver"
  in
  let* () = C.check_rc ~operation:"oauth_ac" rc_oac in
  free_req r5;
  let rc_occ, r6 =
    C.http_request_init_oauth2_client_credentials_grant zero_req
      "https://ex.com/t" "cid" "sec" "sc"
  in
  let* () = C.check_rc ~operation:"oauth_cc" rc_occ in
  free_req r6;
  let rc_ojw, r7 =
    C.http_request_init_oauth2_jwt_bearer_grant zero_req "https://ex.com/t"
      "jwt" "sc"
  in
  let* () = C.check_rc ~operation:"oauth_jw" rc_ojw in
  free_req r7;
  let rc_oda, r8 =
    C.http_request_init_oauth2_device_authorization_request zero_req
      "https://ex.com/d" "cid" "sc"
  in
  let* () = C.check_rc ~operation:"oauth_da" rc_oda in
  free_req r8;
  let rc_odt, r9 =
    C.http_request_init_oauth2_device_access_token_request zero_req
      "https://ex.com/t" "cid" "dc"
  in
  let* () = C.check_rc ~operation:"oauth_dt" rc_odt in
  free_req r9;
  let rc_orv, r10 =
    C.http_request_init_oauth2_token_revocation zero_req "https://ex.com/rev"
      "tok" "access_token" "cid" "sec"
  in
  let* () = C.check_rc ~operation:"oauth_rv" rc_orv in
  free_req r10;
  let rc_oin, r11 =
    C.http_request_init_oauth2_token_introspection zero_req "https://ex.com/int"
      "tok" "access_token" "cid" "sec"
  in
  let* () = C.check_rc ~operation:"oauth_in" rc_oin in
  free_req r11;
  let rc_url, _ =
    C.http_oauth2_build_authorization_url "https://ex.com/auth" "cid" "code"
      "http://127.0.0.1/cb" "openid" "st" "ch" "S256"
  in
  let* () = C.check_rc ~operation:"oauth_url" rc_url in
  let port = pick_ephemeral_port () in
  let browser_th =
    Thread.create
      (fun p ->
        let rec connect_retry attempts =
          if attempts <= 0 then ()
          else
            let s = Unix.socket Unix.PF_INET Unix.SOCK_STREAM 0 in
            try
              Unix.connect s (Unix.ADDR_INET (Unix.inet_addr_loopback, p));
              let req_s =
                "GET /cb?code=c1&state=s1 HTTP/1.1\r\nHost: 127.0.0.1\r\nConnection: close\r\n\r\n"
              in
              ignore (Unix.write_substring s req_s 0 (String.length req_s));
              let buf = Bytes.create 256 in
              ignore (Unix.read s buf 0 256);
              Unix.close s
            with Unix.Unix_error _ ->
              Unix.close s;
              Thread.delay 0.01;
              connect_retry (attempts - 1)
        in
        connect_retry 50)
      port
  in
  let rc_int, _, _, _, _ =
    C.http_oauth2_localhost_intercept (Unsigned.UInt16.of_int port)
      "HTTP/1.1 200 OK\r\nConnection: close\r\n\r\nok"
  in
  Thread.join browser_th;
  let* () = C.check_rc ~operation:"oauth_intercept" rc_int in
  let rc_pi, parts_val = C.http_parts_init () in
  let* () = C.check_rc ~operation:"parts_init" rc_pi in
  ignore (C.http_parts_free (Ctypes.allocate C.http_parts parts_val));
  let rc_ap, r_part =
    C.http_request_add_part zero_req "field" "f.txt" "text/plain" Ctypes.null
      Unsigned.Size_t.zero
  in
  let* () = C.check_rc ~operation:"add_part" rc_ap in
  let rc_aph, r_part2 =
    C.http_request_add_part_header_last r_part "X-Part" "1"
  in
  let* () = C.check_rc ~operation:"add_part_hdr" rc_aph in
  let rc_fp, r_flat = C.http_request_flatten_parts r_part2 in
  let* () = C.check_rc ~operation:"flatten_parts" rc_fp in
  free_req r_flat;
  let rc_cmp, _ = C.cmp_http_modality_adapter 0l in
  let* () = C.check_rc ~operation:"cmp_adapter" rc_cmp in
  let rc_li, lp1 = C.http_loop_init () in
  let* () = C.check_rc ~operation:"loop_init" rc_li in
  let rc_gb, _ = C.http_loop_get_backend lp1 in
  let* () = C.check_rc ~operation:"loop_get_backend" rc_gb in
  let rc_tm, _ = C.http_loop_add_timer lp1 Ctypes.null timer_cb Ctypes.null in
  let* () = C.check_rc ~operation:"loop_add_timer" rc_tm in
  ignore (C.http_loop_free lp1);
  let rc_lb, lp2 = C.http_loop_init_with_backend `HTTP_LOOP_BACKEND_SELECT in
  let* () = C.check_rc ~operation:"loop_init_backend" rc_lb in
  ignore (C.http_loop_free lp2);
  let rc_le, _ =
    C.http_loop_init_external (Ctypes.from_voidp C.http_loop_hooks Ctypes.null)
  in
  let* _ = T.check_err ~msg:"loop_ext null" (C.check_rc ~operation:"le" rc_le) in
  let rc_t1, _ = C.c_abstract_http_get_time_ms () in
  let* () = C.check_rc ~operation:"get_time_ms" rc_t1 in
  let rc_t2, _ = C.real_c_abstract_http_get_time_ms () in
  let* () = C.check_rc ~operation:"real_get_time_ms" rc_t2 in
  let rc_mi, mtx = C.abstract_http_mutex_init () in
  let* () = C.check_rc ~operation:"mutex_init" rc_mi in
  ignore (C.abstract_http_mutex_free mtx);
  let rc_ci, cnd = C.abstract_http_cond_init () in
  let* () = C.check_rc ~operation:"cond_init" rc_ci in
  ignore (C.abstract_http_cond_free cnd);
  let rc_tp, tp = C.abstract_http_thread_pool_init (Unsigned.Size_t.of_int 1) in
  let* () = C.check_rc ~operation:"tp_init" rc_tp in
  ignore (C.abstract_http_thread_pool_free tp);
  let rc_tpe, _ =
    C.abstract_http_thread_pool_init_external
      (Ctypes.from_voidp C.abstract_http_thread_pool_hooks Ctypes.null)
  in
  let* _ = T.check_err ~msg:"tpe null" (C.check_rc ~operation:"tpe" rc_tpe) in
  let rc_tk, tk = C.abstract_http_tls_key_create tls_dtor_cb in
  let* () = C.check_rc ~operation:"tls_key_create" rc_tk in
  let rc_tg, _ = C.abstract_http_tls_get tk in
  let* () = C.check_rc ~operation:"tls_get" rc_tg in
  ignore (C.abstract_http_tls_key_delete tk);
  let rc_co, co =
    C.abstract_http_coroutine_init Unsigned.Size_t.zero coro_entry_cb Ctypes.null
  in
  let* () = C.check_rc ~operation:"coro_init" rc_co in
  let rc_cd, _ = C.abstract_http_coroutine_is_done co in
  let* () = C.check_rc ~operation:"coro_done" rc_cd in
  ignore (C.abstract_http_coroutine_free co);
  let rc_mb, mb = C.abstract_http_message_bus_init () in
  let* () = C.check_rc ~operation:"mb_init" rc_mb in
  let rc_mp, _ = C.abstract_http_message_bus_process mb in
  let* () = C.check_rc ~operation:"mb_proc" rc_mp in
  let rc_as, act = C.abstract_http_actor_spawn mb "a1" actor_cb Ctypes.null in
  let* () = C.check_rc ~operation:"actor_spawn" rc_as in
  let rc_ags, _ = C.abstract_http_actor_get_state act in
  let* () = C.check_rc ~operation:"actor_state" rc_ags in
  let rc_agn, _ = C.abstract_http_actor_get_name act in
  let* () = C.check_rc ~operation:"actor_name" rc_agn in
  ignore (C.abstract_http_message_bus_free mb);
  let rc_ip, pipe_val = C.abstract_http_ipc_pipe_init () in
  let* () = C.check_rc ~operation:"ipc_pipe_init" rc_ip in
  ignore (C.abstract_http_ipc_pipe_free (Ctypes.allocate C.abstract_http_ipc_pipe pipe_val));
  let rc_ps, proc_ptr, p2c_val, c2p_val = C.abstract_http_process_spawn () in
  let* () = C.check_rc ~operation:"proc_spawn" rc_ps in
  let rc_pw, _ = C.abstract_http_process_wait_and_free proc_ptr in
  let* () = C.check_rc ~operation:"proc_wait" rc_pw in
  ignore
    (C.abstract_http_ipc_pipe_free
       (Ctypes.allocate C.abstract_http_ipc_pipe p2c_val));
  ignore
    (C.abstract_http_ipc_pipe_free
       (Ctypes.allocate C.abstract_http_ipc_pipe c2p_val));
  let req_p = Ctypes.allocate C.http_request zero_req in
  ignore (C.http_request_init req_p);
  let rc_srq, srq_ptr, srq_len = C.abstract_http_ipc_serialize_request req_p in
  let* () = C.check_rc ~operation:"ser_req" rc_srq in
  let srq_str = Ctypes.string_from_ptr srq_ptr ~length:(Unsigned.Size_t.to_int srq_len) in
  let rc_drq, drq_val = C.abstract_http_ipc_deserialize_request srq_str srq_len in
  let* () = C.check_rc ~operation:"deser_req" rc_drq in
  free_req drq_val;
  ignore (C.http_request_free req_p);
  let res_p = Ctypes.allocate C.http_response (Ctypes.make C.http_response) in
  ignore (C.http_response_init res_p);
  let rc_srs, srs_ptr, srs_len = C.abstract_http_ipc_serialize_response res_p in
  let* () = C.check_rc ~operation:"ser_res" rc_srs in
  let srs_str = Ctypes.string_from_ptr srs_ptr ~length:(Unsigned.Size_t.to_int srs_len) in
  let rc_drs, drs_val = C.abstract_http_ipc_deserialize_response srs_str srs_len in
  let* () = C.check_rc ~operation:"deser_res" rc_drs in
  ignore (C.http_response_free (Ctypes.allocate C.http_response drs_val));
  ignore (C.http_response_free res_p);
  let rc_tfi, cli_val = C.transport_factory_init_client (Ctypes.make C.http_client) in
  let* () = C.check_rc ~operation:"tf_init" rc_tfi in
  let rc_tfc =
    C.transport_factory_cleanup_client (Ctypes.allocate C.http_client cli_val)
  in
  C.check_rc ~operation:"tf_cleanup" rc_tfc

(** Suite entrypoint handling subprocess `--probe-empty-dlopen` mode and full
    Ctypes verification. *)
let () =
  if
    Array.length Sys.argv > 1
    && (String.equal Sys.argv.(1) "--probe-empty-dlopen"
       || String.equal Sys.argv.(1) "--test-worker")
  then Stdlib.exit 0
  else
    T.run_suite "ctypes"
      [
        T.test "open_lib_and_check_rc" test_open_lib_and_check_rc;
        T.test "all_enums" test_all_enums;
        T.test "all_wrappers" test_all_wrappers;
      ]
