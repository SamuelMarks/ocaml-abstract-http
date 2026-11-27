(** Implementation of WHATWG [Sse] streaming over `http_sse.h`. *)

open Result_syntax

(** SSE connection lifecycle state. *)
module State = struct
  (** SSE stream state discriminant. *)
  type t =
    | Connecting  (** `0` — initial connection pending. *)
    | Connected  (** `1` — stream connected. *)
    | Reconnecting  (** `2` — waiting to reconnect. *)
    | Closed  (** `3` — stream permanently closed. *)

  (** Encodes [s] into C `enum c_abstract_http_sse_state`.
      @param s State variant.
      @return C integer discriminant. *)
  let to_c_int s =
    let module S = Cah_raw.C_abstract_http_sse_state in
    match s with
    | Connecting -> S.c_abstract_http_sse_state_connecting
    | Connected -> S.c_abstract_http_sse_state_connected
    | Reconnecting -> S.c_abstract_http_sse_state_reconnecting
    | Closed -> S.c_abstract_http_sse_state_closed

  (** Decodes a C state integer into [t].
      @param code C integer discriminant.
      @return [Ok state] or [Error Invalid_value]. *)
  let of_c_int code =
    let module S = Cah_raw.C_abstract_http_sse_state in
    if Int.equal code S.c_abstract_http_sse_state_connecting then Ok Connecting
    else if Int.equal code S.c_abstract_http_sse_state_connected then
      Ok Connected
    else if Int.equal code S.c_abstract_http_sse_state_reconnecting then
      Ok Reconnecting
    else if Int.equal code S.c_abstract_http_sse_state_closed then Ok Closed
    else
      Error
        (Error.make ~operation:"Sse.State.of_c_int"
           (Error.Invalid_value
              {
                field = "sse_state";
                reason = "unknown SSE state " ^ Int.to_string code;
              }))

  (** Formats [s] as a lowercase identifier string.
      @param s State variant.
      @return Lowercase state name. *)
  let to_string s =
    match s with
    | Connecting -> "connecting"
    | Connected -> "connected"
    | Reconnecting -> "reconnecting"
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

(** Parsed Server-Sent Event. *)
module Event = struct
  (** Delivered SSE record. *)
  type t = {
    id : string option;  (** Optional `id:` field. *)
    event_type : string;  (** Event name (`"message"` by default). *)
    data : string;  (** Concatenated multi-line `data:` payload. *)
  }
end

(** Configuration for [Sse.init]. *)
module Config = struct
  (** SSE stream configuration. *)
  type t = {
    last_event_id : string option;  (** Initial `Last-Event-ID`. *)
    retry_timeout : Types.Timeout_ms.t;  (** Initial reconnect delay. *)
  }

  (** Default 3,000ms WHATWG reconnect delay. *)
  let default_retry =
    match Types.Timeout_ms.of_int 3_000 with
    | Ok t -> t
    | Error _ -> Types.Timeout_ms.default

  (** Default SSE configuration. *)
  let default = { last_event_id = None; retry_timeout = default_retry }
end

(** Strongly-typed SSE event, error, and close callbacks. *)
module Handlers = struct
  (** Callback bundle for SSE streams. *)
  type t = {
    on_event : Event.t -> (unit, Error.t) result;  (** Invoked on complete SSE messages. *)
    on_error : Error.t -> (unit, Error.t) result;  (** Invoked on stream/parse errors. *)
    on_close : unit -> (unit, Error.t) result;  (** Invoked when stream closes permanently. *)
  }
end

(** Compiles [Handlers.t] into the 3 wire closures expected by C.
    @param h Typed SSE handlers.
    @return Triple of `(on_evt, on_err, on_close)` wire closures. *)
let compile_handlers (h : Handlers.t) =
  let w_evt id event_type data =
    Ffi_bridge.encode_cb_result
      (fun () -> 0)
      (h.on_event { Event.id; event_type; data })
  in
  let w_err rc =
    Ffi_bridge.encode_cb_result
      (fun () -> 0)
      (h.on_error (Error.of_c_rc ~operation:"sse_on_error" rc))
  in
  let w_close () = Ffi_bridge.encode_cb_result (fun () -> 0) (h.on_close ()) in
  (w_evt, w_err, w_close)

(** Initializes SSE stream headers and state on [req].
    @param config Optional [Config.t].
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
let init ?(config = Config.default) req =
  let* rbox = Request.to_raw_box req in
  let* () =
    match config.last_event_id with
    | None -> Ok ()
    | Some id ->
        Ffi_bridge.ensure_no_crlf_nul ~field:"last_event_id"
          ~operation:"Sse.init" id
  in
  let retry_int = Int64.to_int (Types.Timeout_ms.to_int64 config.retry_timeout) in
  Error.check_c_rc ~operation:"c_abstract_http_sse_init"
    (Ffi_bridge.sse_init rbox config.last_event_id retry_int)

(** Runs a blocking SSE read loop (`c_abstract_http_sse_sync_read_loop`).
    @param cancel_token Optional cooperative [Cancel_token.t] exit flag.
    @param handlers Event/error/close callback bundle.
    @param client Active [Client.t].
    @param req Initialized SSE [Request.t].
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
  let w_evt, w_err, w_close = compile_handlers handlers in
  let rc, cb_err =
    Ffi_bridge.sse_sync_read_loop cbox rbox w_evt w_err w_close flag_opt
  in
  Ffi_bridge.check_rc_with_cb_error ~operation:"Sse.sync_read_loop" rc cb_err

(** Registers an SSE stream on [client]'s asynchronous event loop.
    @param handlers Event/error/close callback bundle.
    @param client Active [Client.t] with an attached [Event_loop.t].
    @param req Initialized SSE [Request.t].
    @return [Ok ()] or [Error err]. *)
let async_register ~handlers client req =
  let* cbox = Client.to_raw_box client in
  let* rbox = Request.to_raw_box req in
  let w_evt, w_err, w_close = compile_handlers handlers in
  let rc = Ffi_bridge.sse_async_register cbox rbox w_evt w_err w_close in
  Ffi_bridge.check_rc_with_cb_error ~operation:"Sse.async_register" rc
    (Request.take_callback_error req)

(** Releases SSE stream resources attached to [req].
    @param req Target [Request.t].
    @return [Ok ()] or [Error err]. *)
let free req =
  let* rbox = Request.to_raw_box req in
  Error.check_c_rc ~operation:"c_abstract_http_sse_free"
    (Ffi_bridge.sse_free rbox)
