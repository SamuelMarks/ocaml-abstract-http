(** Implementation of RFC 6455 [Ws] streaming over `http_ws.h`. *)

open Result_syntax

(** RFC 6455 WebSocket frame opcodes. *)
module Opcode = struct
  (** WebSocket frame opcode discriminant. *)
  type t =
    | Continuation  (** `0x0` — continuation frame. *)
    | Text  (** `0x1` — UTF-8 text frame. *)
    | Binary  (** `0x2` — binary data frame. *)
    | Close  (** `0x8` — connection close control frame. *)
    | Ping  (** `0x9` — ping control frame. *)
    | Pong  (** `0xA` — pong control frame. *)

  (** Encodes [op] into C `enum c_abstract_http_ws_opcode`.
      @param op Opcode variant.
      @return C integer opcode. *)
  let to_c_int op =
    let module O = Cah_raw.C_abstract_http_ws_opcode in
    match op with
    | Continuation -> O.c_abstract_http_ws_opcode_continuation
    | Text -> O.c_abstract_http_ws_opcode_text
    | Binary -> O.c_abstract_http_ws_opcode_binary
    | Close -> O.c_abstract_http_ws_opcode_close
    | Ping -> O.c_abstract_http_ws_opcode_ping
    | Pong -> O.c_abstract_http_ws_opcode_pong

  (** Decodes a C opcode integer into [t].
      @param code C integer opcode.
      @return [Ok opcode] or [Error Invalid_value]. *)
  let of_c_int code =
    let module O = Cah_raw.C_abstract_http_ws_opcode in
    if Int.equal code O.c_abstract_http_ws_opcode_continuation then
      Ok Continuation
    else if Int.equal code O.c_abstract_http_ws_opcode_text then Ok Text
    else if Int.equal code O.c_abstract_http_ws_opcode_binary then Ok Binary
    else if Int.equal code O.c_abstract_http_ws_opcode_close then Ok Close
    else if Int.equal code O.c_abstract_http_ws_opcode_ping then Ok Ping
    else if Int.equal code O.c_abstract_http_ws_opcode_pong then Ok Pong
    else
      Error
        (Error.make ~operation:"Ws.Opcode.of_c_int"
          (Error.Invalid_value
             {
               field = "opcode";
               reason = "unknown WebSocket opcode " ^ Int.to_string code;
             }))

  (** Formats [op] as a lowercase identifier string.
      @param op Opcode variant.
      @return Lowercase opcode name. *)
  let to_string op =
    match op with
    | Continuation -> "continuation"
    | Text -> "text"
    | Binary -> "binary"
    | Close -> "close"
    | Ping -> "ping"
    | Pong -> "pong"

  (** Tests equality between two opcodes.
      @param a First opcode.
      @param b Second opcode.
      @return [true] when identical. *)
  let equal a b = Int.equal (to_c_int a) (to_c_int b)

  (** Pretty-prints [op] onto [fmt].
      @param fmt Destination formatter.
      @param op Opcode variant.
      @return [()]. *)
  let pp fmt op = Format.pp_print_string fmt (to_string op)
end

(** WebSocket connection lifecycle state. *)
module State = struct
  (** WebSocket session state discriminant. *)
  type t =
    | Connecting  (** `0` — upgrade handshake in progress. *)
    | Open  (** `1` — session open. *)
    | Closing  (** `2` — close handshake in progress. *)
    | Closed  (** `3` — session closed. *)

  (** Encodes [s] into C `enum c_abstract_http_ws_state`.
      @param s State variant.
      @return C integer discriminant. *)
  let to_c_int s =
    let module S = Cah_raw.C_abstract_http_ws_state in
    match s with
    | Connecting -> S.c_abstract_http_ws_state_connecting
    | Open -> S.c_abstract_http_ws_state_open
    | Closing -> S.c_abstract_http_ws_state_closing
    | Closed -> S.c_abstract_http_ws_state_closed

  (** Decodes a C state integer into [t].
      @param code C integer discriminant.
      @return [Ok state] or [Error Invalid_value]. *)
  let of_c_int code =
    let module S = Cah_raw.C_abstract_http_ws_state in
    if Int.equal code S.c_abstract_http_ws_state_connecting then Ok Connecting
    else if Int.equal code S.c_abstract_http_ws_state_open then Ok Open
    else if Int.equal code S.c_abstract_http_ws_state_closing then Ok Closing
    else if Int.equal code S.c_abstract_http_ws_state_closed then Ok Closed
    else
      Error
        (Error.make ~operation:"Ws.State.of_c_int"
           (Error.Invalid_value
              {
                field = "ws_state";
                reason = "unknown WebSocket state " ^ Int.to_string code;
              }))

  (** Formats [s] as a lowercase identifier string.
      @param s State variant.
      @return Lowercase state name. *)
  let to_string s =
    match s with
    | Connecting -> "connecting"
    | Open -> "open"
    | Closing -> "closing"
    | Closed -> "closed"

  (** Tests equality between two states.
      @param a First state.
      @param b Second state.
      @return [true] when identical. *)
  let equal a b = Int.equal (to_c_int a) (to_c_int b)

  (** Pretty-prints [s] onto [fmt].
      @param fmt Destination formatter.
      @param s State variant.
      @return [()]. *)
  let pp fmt s = Format.pp_print_string fmt (to_string s)
end

(** Parsed incoming WebSocket frame/message. *)
module Event = struct
  (** Delivered WebSocket frame payload and metadata. *)
  type t = {
    opcode : Opcode.t;  (** Frame opcode. *)
    payload : bytes;  (** Binary frame payload. *)
    is_fin : bool;  (** [true] when `FIN` bit is set. *)
  }
end

(** Handshake configuration for [Ws.init]. *)
module Config = struct
  (** WebSocket upgrade configuration. *)
  type t = {
    custom_headers : (Types.Header_name.t * string) list;  (** Extra handshake headers. *)
    subprotocols : string list;  (** Requested subprotocol tokens. *)
    masking_preference : bool;  (** Client frame masking preference. *)
  }

  (** Default client WebSocket configuration (`masking_preference = true`). *)
  let default =
    { custom_headers = []; subprotocols = []; masking_preference = true }
end

(** Strongly-typed WebSocket frame, error, and close event callbacks. *)
module Handlers = struct
  (** Callback bundle for WebSocket sessions. *)
  type t = {
    on_message : Event.t -> (unit, Error.t) result;  (** Invoked on incoming frames. *)
    on_error : Error.t -> (unit, Error.t) result;  (** Invoked on framing/socket errors. *)
    on_close : int -> (unit, Error.t) result;  (** Invoked with RFC 6455 close code. *)
  }
end

(** Compiles [Handlers.t] into the 3 wire closures expected by C.
    @param h Typed WebSocket handlers.
    @return Triple of `(on_msg, on_err, on_close)` wire closures. *)
let compile_handlers (h : Handlers.t) =
  let w_msg raw_op payload is_fin =
    Ffi_bridge.encode_cb_result
      (fun () -> 0)
      (let* opcode = Opcode.of_c_int raw_op in
       h.on_message { Event.opcode; payload; is_fin })
  in
  let w_err rc =
    Ffi_bridge.encode_cb_result
      (fun () -> 0)
      (h.on_error (Error.of_c_rc ~operation:"ws_on_error" rc))
  in
  let w_close code =
    Ffi_bridge.encode_cb_result (fun () -> 0) (h.on_close code)
  in
  (w_msg, w_err, w_close)

(** Initializes WebSocket stream state on [req].
    @param config Optional [Config.t].
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
let init ?(config = Config.default) req =
  let* rbox = Request.to_raw_box req in
  let* hdr_strs =
    Result_syntax.map_list
      (fun (k, v) ->
        let+ () =
          Ffi_bridge.ensure_no_crlf_nul ~field:"custom_header"
            ~operation:"Ws.init" v
        in
        Types.Header_name.to_string k ^ ": " ^ v)
      config.custom_headers
  in
  let* () =
    Result_syntax.iter_list
      (fun sp ->
        Ffi_bridge.ensure_no_crlf_nul ~field:"subprotocol" ~operation:"Ws.init"
          sp)
      config.subprotocols
  in
  let subproto_opt =
    if List.is_empty config.subprotocols then None
    else Some (String.concat ", " config.subprotocols)
  in
  Error.check_c_rc ~operation:"c_abstract_http_ws_init"
    (Ffi_bridge.ws_init rbox (Array.of_list hdr_strs) subproto_opt
       config.masking_preference)

(** Installs or clears custom `wss://` TLS hooks on [req].
    @param hooks_opt Optional packed [Raw_transport.Tls_hooks.packed].
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
let set_tls_hooks hooks_opt req =
  let* rbox = Request.to_raw_box req in
  let wire_opt =
    Option.map Raw_transport.Tls_hooks.compile_wire_tuple hooks_opt
  in
  Error.check_c_rc ~operation:"c_abstract_http_ws_set_tls_hooks"
    (Ffi_bridge.ws_set_tls_hooks rbox wire_opt)

(** Runs a blocking WebSocket frame read loop.
    @param cancel_token Optional cooperative [Cancel_token.t] exit flag.
    @param handlers Frame/error/close callback bundle.
    @param client Active [Client.t].
    @param req Upgraded/initialized [Request.t].
    @return [Ok ()] or [Error err]. *)
let sync_read_loop ?cancel_token ~handlers client req =
  let* cbox = Client.to_raw_box client in
  let* rbox = Request.to_raw_box req in
  let* flag_opt =
    match cancel_token with
    | None -> Ok None
    | Some tok ->
        let+ fb = Cancel_token.to_raw_box tok in
        Some fb
  in
  let w_msg, w_err, w_close = compile_handlers handlers in
  let rc, cb_err =
    Ffi_bridge.ws_sync_read_loop cbox rbox w_msg w_err w_close flag_opt
  in
  Ffi_bridge.check_rc_with_cb_error ~operation:"Ws.sync_read_loop" rc cb_err

(** Performs an asynchronous WebSocket `101` upgrade and loop registration.
    @param handlers Frame/error/close callback bundle.
    @param client Active [Client.t] with an attached [Event_loop.t].
    @param req Initialized WebSocket [Request.t].
    @return [Ok ()] or [Error err]. *)
let async_connect ~handlers client req =
  let* cbox = Client.to_raw_box client in
  let* rbox = Request.to_raw_box req in
  let w_msg, w_err, w_close = compile_handlers handlers in
  let rc = Ffi_bridge.ws_async_setup cbox rbox w_msg w_err w_close true in
  Ffi_bridge.check_rc_with_cb_error ~operation:"Ws.async_connect" rc
    (Request.take_callback_error req)

(** Registers an already-connected WebSocket [req] with [client]'s loop.
    @param handlers Frame/error/close callback bundle.
    @param client Active [Client.t].
    @param req Connected WebSocket [Request.t].
    @return [Ok ()] or [Error err]. *)
let async_register ~handlers client req =
  let* cbox = Client.to_raw_box client in
  let* rbox = Request.to_raw_box req in
  let w_msg, w_err, w_close = compile_handlers handlers in
  let rc = Ffi_bridge.ws_async_setup cbox rbox w_msg w_err w_close false in
  Ffi_bridge.check_rc_with_cb_error ~operation:"Ws.async_register" rc
    (Request.take_callback_error req)

(** Sends a synchronous WebSocket frame (`c_abstract_http_ws_send`).
    @param opcode Frame [Opcode.t].
    @param payload Binary-safe [Payload.t] frame body.
    @param req Connected WebSocket [Request.t].
    @return [Ok ()] or [Error err]. *)
let send ~opcode payload req =
  let* rbox = Request.to_raw_box req in
  Error.check_c_rc ~operation:"c_abstract_http_ws_send"
    (Ffi_bridge.ws_send rbox (Opcode.to_c_int opcode)
       (Payload.to_string payload) false)

(** Sends a UTF-8 `Text` WebSocket frame synchronously.
    @param text UTF-8 string payload.
    @param req Connected WebSocket [Request.t].
    @return [Ok ()] or [Error err]. *)
let send_text text req = send ~opcode:Opcode.Text (Payload.of_string text) req

(** Sends a `Binary` WebSocket frame synchronously.
    @param payload Binary [Payload.t].
    @param req Connected WebSocket [Request.t].
    @return [Ok ()] or [Error err]. *)
let send_binary payload req = send ~opcode:Opcode.Binary payload req

(** Queues a WebSocket frame for non-blocking asynchronous transmission.
    @param opcode Frame [Opcode.t].
    @param payload Binary-safe [Payload.t] frame body.
    @param req Connected WebSocket [Request.t].
    @return [Ok ()] or [Error err]. *)
let send_async ~opcode payload req =
  let* rbox = Request.to_raw_box req in
  Error.check_c_rc ~operation:"c_abstract_http_ws_send_async"
    (Ffi_bridge.ws_send rbox (Opcode.to_c_int opcode)
       (Payload.to_string payload) true)

(** Sends an RFC 6455 `Close` control frame (`c_abstract_http_ws_close`).
    @param status_code RFC 6455 status code (default `1000`).
    @param req Connected WebSocket [Request.t].
    @return [Ok ()] or [Error err]. *)
let close_frame ?(status_code = 1000) req =
  let* rbox = Request.to_raw_box req in
  Error.check_c_rc ~operation:"c_abstract_http_ws_close"
    (Ffi_bridge.ws_close rbox status_code)

(** Releases WebSocket stream state attached to [req].
    @param req Target [Request.t].
    @return [Ok ()] or [Error err]. *)
let free req =
  let* rbox = Request.to_raw_box req in
  Error.check_c_rc ~operation:"c_abstract_http_ws_free" (Ffi_bridge.ws_free rbox)
