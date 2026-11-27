(** Implementation of [Raw_transport] and [Stdlib.Type.Id]-backed [Tls_hooks]. *)

open Result_syntax

(** Pluggable custom TLS session engine (`struct HttpRawTlsHooks`). *)
module Tls_hooks = struct
  (** Non-blocking socket readiness demand returned by TLS callbacks. *)
  type want =
    | Done  (** `0` — step completed. *)
    | Want_read  (** `1` — waiting for socket readability. *)
    | Want_write  (** `2` — waiting for socket writability. *)

  (** Encodes [w] into C `*out_want` integer (`0`, `1`, or `2`).
      @param w Readiness demand variant.
      @return C integer code. *)
  let want_to_c w = match w with Done -> 0 | Want_read -> 1 | Want_write -> 2

  (** Strongly-typed TLS provider parameterized over session type ['s]. *)
  type 's t = {
    session_id : 's Type.Id.t;  (** Runtime [Type.Id] witness for ['s]. *)
    open_session : sock_fd:int -> host:string -> ('s, Error.t) result;  (** Attach TLS session. *)
    handshake : 's -> (want, Error.t) result;  (** Drive TLS client handshake. *)
    read : 's -> int -> (string * want, Error.t) result;  (** Read decrypted bytes. *)
    write : 's -> string -> (int * want, Error.t) result;  (** Write plaintext bytes. *)
    close_session : 's -> (unit, Error.t) result;  (** Close TLS session. *)
  }

  (** Existentially packed TLS hook provider erasing ['s] via [Type.Id]. *)
  type packed =
    | Pack : 's t -> packed  (** Existential wrapper over ['s t]. *)

  (** Looks up a live TLS session ['s] from [Ffi_bridge.Registry].
      @param operation Calling hook name.
      @param id Runtime [Type.Id] witness.
      @param slot_id Integer session slot ID.
      @return [Ok session] or [Error err]. *)
  let get_session ~operation id slot_id =
    let* opt =
      Ffi_bridge.Registry.find ~resource:"Tls_session" ~operation id slot_id
    in
    match opt with
    | Some s -> Ok s
    | None ->
        Error
          (Error.make ~operation
             (Error.Closed_handle { resource = "Tls_session" }))

  (** Compiles [packed] into the 5-tuple of integer-slot wire closures.
      @param p Existentially packed TLS hooks.
      @return 5-tuple of C-bridge closures. *)
  let compile_wire_tuple p =
    match p with
    | Pack h ->
    let w_open sock_fd host =
      Ffi_bridge.encode_cb_result
        (fun sess -> Ffi_bridge.Registry.alloc h.session_id sess)
        (h.open_session ~sock_fd ~host)
    in
    let w_hs slot_id =
      Ffi_bridge.encode_cb_result want_to_c
        (let* sess =
           get_session ~operation:"Tls_hooks.handshake" h.session_id slot_id
         in
         h.handshake sess)
    in
    let w_read slot_id cap =
      Ffi_bridge.encode_cb_result
        (fun (chunk, w) -> (chunk, want_to_c w))
        (let* sess =
           get_session ~operation:"Tls_hooks.read" h.session_id slot_id
         in
         h.read sess cap)
    in
    let w_write slot_id plain =
      Ffi_bridge.encode_cb_result
        (fun (n, w) -> (n, want_to_c w))
        (let* sess =
           get_session ~operation:"Tls_hooks.write" h.session_id slot_id
         in
         h.write sess plain)
    in
    let w_close slot_id =
      let res =
        let* sess =
          get_session ~operation:"Tls_hooks.close" h.session_id slot_id
        in
        h.close_session sess
      in
      Ffi_bridge.Registry.remove slot_id;
      Ffi_bridge.encode_cb_result (fun () -> 0) res
    in
    (w_open, w_hs, w_read, w_write, w_close)
end

(** Boxed raw socket C [HttpTransportContext] handle. *)
type t = Ffi_bridge.raw_transport_box

(** Initializes the global raw socket subsystem.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let global_init () =
  Error.check_c_rc ~operation:"http_raw_global_init"
    (Ffi_bridge.raw_global_init ())

(** Cleans up the global raw socket subsystem.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let global_cleanup () =
  Error.check_c_rc ~operation:"http_raw_global_cleanup"
    (Ffi_bridge.raw_global_cleanup ())

(** Allocates a new raw socket [Raw_transport.t].
    @param () Unit argument.
    @return [Ok transport] or [Error err]. *)
let create () =
  Ffi_bridge.unwrap_created ~operation:"Raw_transport.create"
    (Ffi_bridge.raw_transport_create (Ffi_bridge.current_domain_id ()))

(** Idempotently closes and releases [ctx].
    @param ctx Raw transport handle to close.
    @return [Ok ()] or [Error err]. *)
let close ctx = Ffi_bridge.close_box ~operation:"Raw_transport.close" ctx

(** Checks whether [ctx] has been closed.
    @param ctx Raw transport handle to inspect.
    @return [true] when closed. *)
let is_closed ctx = Ffi_bridge.box_is_closed ctx

(** Bracketed helper creating a [Raw_transport.t], running [f], and closing
    unconditionally.
    @param f Computation receiving the open [Raw_transport.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
let with_transport f = Result_syntax.protect ~acquire:create ~release:close f

(** Applies [cfg] settings onto [ctx].
    @param cfg Open [Config.t] handle.
    @param ctx Target raw transport handle.
    @return [Ok ()] or [Error err]. *)
let apply_config cfg ctx =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Raw_transport"
      ~operation:"Raw_transport.apply_config" ctx
  in
  let* cfg_box = Config.to_raw_box cfg in
  Error.check_c_rc ~operation:"http_raw_config_apply"
    (Ffi_bridge.raw_apply_config ctx cfg_box)

(** Registers or clears custom OCaml [Tls_hooks.packed] on [ctx].
    @param hooks_opt Optional packed TLS hooks.
    @param ctx Target raw transport handle.
    @return [Ok ()] or [Error err]. *)
let set_tls_hooks hooks_opt ctx =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Raw_transport"
      ~operation:"Raw_transport.set_tls_hooks" ctx
  in
  let wire_opt = Option.map Tls_hooks.compile_wire_tuple hooks_opt in
  Error.check_c_rc ~operation:"http_raw_set_tls_hooks"
    (Ffi_bridge.raw_set_tls_hooks ctx wire_opt)

(** Executes a synchronous HTTP request over raw sockets.
    @param req Configured [Request.t].
    @param ctx Active [Raw_transport.t].
    @return [Ok response] or [Error err]. *)
let send req ctx =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Raw_transport"
      ~operation:"Raw_transport.send" ctx
  in
  let* rbox = Request.to_raw_box req in
  let rc, res_opt =
    Ffi_bridge.raw_send (Ffi_bridge.current_domain_id ()) ctx rbox
  in
  match Request.take_callback_error req with
  | Some (callback, detail) ->
      Error
        (Error.make ~operation:"Raw_transport.send"
           (Error.Callback_failed { callback; detail }))
  | None ->
      let+ rbox_out =
        Ffi_bridge.unwrap_created ~operation:"http_raw_send" (rc, res_opt)
      in
      Response.of_raw_box rbox_out

(** Dispatches multiple HTTP requests asynchronously over [loop].
    @param loop Active [Event_loop.t].
    @param requests Non-empty list of [Request.t] handles.
    @param ctx Active [Raw_transport.t].
    @return [Ok futures] or [Error err]. *)
let send_multi loop requests ctx =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Raw_transport"
      ~operation:"Raw_transport.send_multi" ctx
  in
  let* loop_box = Event_loop.to_raw_box loop in
  let* () =
    Result_syntax.guard
      (not (List.is_empty requests))
      (fun () ->
        Error.make ~operation:"Raw_transport.send_multi"
          (Error.Invalid_value
             { field = "requests"; reason = "request list must be non-empty" }))
  in
  let* req_boxes = Result_syntax.map_list Request.to_raw_box requests in
  let+ fut_arr =
    Ffi_bridge.unwrap_created ~operation:"http_raw_send_multi"
      (Ffi_bridge.raw_send_multi
         (Ffi_bridge.current_domain_id ())
         ctx loop_box (Array.of_list req_boxes))
  in
  Array.to_list (Array.map Future.of_raw_box fut_arr)
