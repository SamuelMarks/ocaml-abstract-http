(** Implementation of [Client] over [struct HttpClient] and OS transport
    factories. *)

open Result_syntax

(** Mutex protecting global transport reference count across OCaml 5.5 domains. *)
let global_mtx = Mutex.create ()

(** Active reference count of [global_init] calls. *)
let global_refcount = ref 0

(** Reference-counted mutex-protected wrapper around [transport_global_init].
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let global_init () =
  Mutex.protect global_mtx (fun () ->
      if !global_refcount > 0 then (
        incr global_refcount;
        Ok ())
      else
        let* () =
          Error.check_c_rc ~operation:"transport_global_init"
            (Ffi_bridge.global_init ())
        in
        global_refcount := 1;
        Ok ())

(** Reference-counted mutex-protected wrapper around [transport_global_cleanup].
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let global_cleanup () =
  Mutex.protect global_mtx (fun () ->
      if !global_refcount <= 0 then Ok ()
      else if !global_refcount > 1 then (
        decr global_refcount;
        Ok ())
      else (
        global_refcount := 0;
        Error.check_c_rc ~operation:"transport_global_cleanup"
          (Ffi_bridge.global_cleanup ())))

(** Bracketed helper initializing global transport state for the duration of [f].
    @param f Computation executed with global transport initialized.
    @return Result of [f] combined with [global_cleanup] via [Error.keep_first]. *)
let with_global f =
  Result_syntax.protect ~acquire:global_init
    ~release:(fun () -> global_cleanup ())
    (fun () -> f ())

(** Domain-affine boxed [HttpClient] handle retaining attached GC roots. *)
type t = {
  box : Ffi_bridge.client_box;  (** Underlying C [HttpClient *] custom block. *)
  jar_root : Cookie_jar.t option;  (** Prevents GC of configured cookie jar. *)
  mutable loop_root : Event_loop.t option;  (** Prevents GC of attached loop. *)
}

(** Internal domain-checked accessor returning [Ffi_bridge.client_box].
    @param cli Client handle.
    @return [Ok client_box] or [Error]. *)
let to_raw_box cli =
  let* () =
    Ffi_bridge.ensure_domain_open ~resource:"Client"
      ~operation:"Client.to_raw_box" cli.box
  in
  Ok cli.box

(** Allocates and initializes an [HttpClient] with active backend transport.
    @param base_url Optional base URL.
    @param config Optional [Config.spec].
    @param () Unit argument.
    @return [Ok client] or [Error err]. *)
let create ?base_url ?config () =
  let* () =
    match base_url with
    | None -> Ok ()
    | Some u ->
        Ffi_bridge.ensure_no_crlf_nul ~field:"base_url"
          ~operation:"Client.create" u
  in
  let jar_root =
    match config with None -> None | Some (s : Config.spec) -> s.cookie_jar
  in
  let create_with_cfg cfg_box_opt =
    let+ box =
      Ffi_bridge.unwrap_created ~operation:"Client.create"
        (Ffi_bridge.client_create
           (Ffi_bridge.current_domain_id ())
           base_url cfg_box_opt)
    in
    { box; jar_root; loop_root = None }
  in
  match config with
  | None -> create_with_cfg None
  | Some spec ->
      Config.with_config spec (fun cfg ->
          let* cbox = Config.to_raw_box cfg in
          create_with_cfg (Some cbox))

(** Idempotently cleans up active transport resources and closes [cli].
    @param cli Client handle to close.
    @return [Ok ()] or [Error err]. *)
let close cli =
  ignore (Sys.opaque_identity cli.jar_root);
  ignore (Sys.opaque_identity cli.loop_root);
  cli.loop_root <- None;
  Ffi_bridge.close_box ~operation:"Client.close" cli.box

(** Checks whether [cli] has been closed.
    @param cli Client handle to inspect.
    @return [true] when closed. *)
let is_closed cli = Ffi_bridge.box_is_closed cli.box

(** Bracketed helper creating a [Client.t], running [f], and closing
    unconditionally.
    @param base_url Optional base URL.
    @param config Optional [Config.spec].
    @param f Computation receiving the open [Client.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
let with_client ?base_url ?config f =
  Result_syntax.protect
    ~acquire:(fun () -> create ?base_url ?config ())
    ~release:close f

(** Reads the optional [base_url] configured on [cli].
    @param cli Client handle to inspect.
    @return [Ok (Some base_url)], [Ok None], or [Error err]. *)
let base_url cli =
  let* box = to_raw_box cli in
  let _rc, u = Ffi_bridge.client_base_url box in
  Ok u

(** Updates or clears [base_url] on [cli].
    @param base_url_opt New optional base URL.
    @param cli Target client handle.
    @return [Ok ()] or [Error err]. *)
let set_base_url base_url_opt cli =
  let* box = to_raw_box cli in
  let* () =
    match base_url_opt with
    | None -> Ok ()
    | Some u ->
        Ffi_bridge.ensure_no_crlf_nul ~field:"base_url"
          ~operation:"Client.set_base_url" u
  in
  Error.check_c_rc ~operation:"Client.set_base_url"
    (Ffi_bridge.client_set_base_url box base_url_opt)

(** Attaches or detaches an asynchronous [Event_loop.t] on [cli].
    @param loop_opt Optional event loop handle.
    @param cli Target client handle.
    @return [Ok ()] or [Error err]. *)
let attach_loop loop_opt cli =
  let* box = to_raw_box cli in
  let* raw_opt =
    match loop_opt with
    | None -> Ok None
    | Some l ->
        let+ lb = Event_loop.to_raw_box l in
        Some lb
  in
  let* () =
    Error.check_c_rc ~operation:"Client.attach_loop"
      (Ffi_bridge.client_set_loop box raw_opt)
  in
  cli.loop_root <- loop_opt;
  Ok ()

(** Selects between `NSURLSession` and `CFStream` on macOS Apple transports.
    @param enabled [true] for `NSURLSession`, [false] for `CFStream`.
    @param cli Target client handle.
    @return [Ok ()] or [Error err]. *)
let set_apple_use_nsurlsession enabled cli =
  let* box = to_raw_box cli in
  Error.check_c_rc ~operation:"http_apple_set_use_nsurlsession"
    (Ffi_bridge.client_set_apple_nsurlsession box enabled)

(** Executes [req] through the unified middleware pipeline.
    @param req Configured [Request.t] to execute.
    @param cli Active [Client.t].
    @return [Ok response] or [Error err]. *)
let send req cli =
  let* cbox = to_raw_box cli in
  let* rbox = Request.to_raw_box req in
  let rc, res_opt =
    Ffi_bridge.client_send (Ffi_bridge.current_domain_id ()) cbox rbox
  in
  match Request.take_callback_error req with
  | Some (callback, detail) ->
      Error
        (Error.make ~operation:"Client.send"
           (Error.Callback_failed { callback; detail }))
  | None ->
      let+ out_box =
        Ffi_bridge.unwrap_created ~operation:"http_client_send" (rc, res_opt)
      in
      Response.of_raw_box out_box

(** Executes [req] on [cli], materializes [Response.snapshot], and closes the
    C response.
    @param req Configured [Request.t] to execute.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
let send_snapshot req cli =
  let* res = send req cli in
  Response.with_response res Response.to_snapshot

(** Internal verb helper building, sending, and snapshotting a single request.
    @param method_ HTTP verb.
    @param headers Optional headers.
    @param body Optional payload.
    @param cancel_token Optional cancellation token.
    @param url Target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
let verb_request ~method_ ?headers ?body ?cancel_token url cli =
  Request.with_request ~method_ ?headers ?body url (fun req ->
      let* () =
        match cancel_token with
        | None -> Ok ()
        | Some tok -> Request.set_cancel_token (Some tok) req
      in
      send_snapshot req cli)

(** Performs an HTTP `GET` and returns [Response.snapshot].
    @param headers Optional request headers.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
let get ?headers ?cancel_token url cli =
  verb_request ~method_:Types.Method.Get ?headers ?cancel_token url cli

(** Performs an HTTP `POST` and returns [Response.snapshot].
    @param headers Optional request headers.
    @param body Optional binary payload.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
let post ?headers ?body ?cancel_token url cli =
  verb_request ~method_:Types.Method.Post ?headers ?body ?cancel_token url cli

(** Performs an HTTP `PUT` and returns [Response.snapshot].
    @param headers Optional request headers.
    @param body Optional binary payload.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
let put ?headers ?body ?cancel_token url cli =
  verb_request ~method_:Types.Method.Put ?headers ?body ?cancel_token url cli

(** Performs an HTTP `DELETE` and returns [Response.snapshot].
    @param headers Optional request headers.
    @param body Optional binary payload.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
let delete ?headers ?body ?cancel_token url cli =
  verb_request ~method_:Types.Method.Delete ?headers ?body ?cancel_token url cli

(** Performs an HTTP `PATCH` and returns [Response.snapshot].
    @param headers Optional request headers.
    @param body Optional binary payload.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
let patch ?headers ?body ?cancel_token url cli =
  verb_request ~method_:Types.Method.Patch ?headers ?body ?cancel_token url cli

(** Performs an HTTP `HEAD` and returns [Response.snapshot].
    @param headers Optional request headers.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
let head ?headers ?cancel_token url cli =
  verb_request ~method_:Types.Method.Head ?headers ?cancel_token url cli

(** Performs an HTTP `OPTIONS` and returns [Response.snapshot].
    @param headers Optional request headers.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
let options ?headers ?cancel_token url cli =
  verb_request ~method_:Types.Method.Options ?headers ?cancel_token url cli

(** Performs an HTTP `TRACE` and returns [Response.snapshot].
    @param headers Optional request headers.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
let trace ?headers ?cancel_token url cli =
  verb_request ~method_:Types.Method.Trace ?headers ?cancel_token url cli

(** Performs an HTTP `QUERY` and returns [Response.snapshot].
    @param headers Optional request headers.
    @param body Optional binary query payload.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
let query ?headers ?body ?cancel_token url cli =
  verb_request ~method_:Types.Method.Query ?headers ?body ?cancel_token url cli
