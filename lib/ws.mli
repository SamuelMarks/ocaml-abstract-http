(** RFC 6455 WebSocket upgrade, synchronous & event-loop frame streaming,
    binary/text frame transmitters, and custom TLS hooks (`http_ws.h`). *)

(** RFC 6455 WebSocket frame opcodes (`enum c_abstract_http_ws_opcode`). *)
module Opcode : sig
  (** WebSocket frame opcode discriminant. *)
  type t =
    | Continuation  (** `0x0` — continuation frame. *)
    | Text  (** `0x1` — UTF-8 text frame. *)
    | Binary  (** `0x2` — binary data frame. *)
    | Close  (** `0x8` — connection close control frame. *)
    | Ping  (** `0x9` — ping control frame. *)
    | Pong  (** `0xA` — pong control frame. *)

  (** Encodes [op] into its C `enum c_abstract_http_ws_opcode` integer.
      @param op Opcode variant.
      @return C integer opcode. *)
  val to_c_int : t -> int

  (** Decodes a C opcode integer into [t].
      @param code C integer opcode.
      @return [Ok opcode] or [Error Invalid_value]. *)
  val of_c_int : int -> (t, Error.t) result

  (** Formats [op] as a lowercase identifier string.
      @param op Opcode variant.
      @return Lowercase opcode name. *)
  val to_string : t -> string

  (** Tests equality between two opcodes.
      @param a First opcode.
      @param b Second opcode.
      @return [true] when identical. *)
  val equal : t -> t -> bool

  (** Pretty-prints [op] onto [fmt].
      @param fmt Destination formatter.
      @param op Opcode variant.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** WebSocket connection lifecycle state (`enum c_abstract_http_ws_state`). *)
module State : sig
  (** WebSocket session state discriminant. *)
  type t =
    | Connecting  (** `0` — HTTP `101 Switching Protocols` handshake in progress. *)
    | Open  (** `1` — full-duplex WebSocket session open. *)
    | Closing  (** `2` — close control handshake in progress. *)
    | Closed  (** `3` — WebSocket session closed. *)

  (** Encodes [s] into C `enum c_abstract_http_ws_state`.
      @param s State variant.
      @return C integer discriminant. *)
  val to_c_int : t -> int

  (** Decodes a C state integer into [t].
      @param code C integer discriminant.
      @return [Ok state] or [Error Invalid_value]. *)
  val of_c_int : int -> (t, Error.t) result

  (** Formats [s] as a lowercase identifier string.
      @param s State variant.
      @return Lowercase state name. *)
  val to_string : t -> string

  (** Tests equality between two states.
      @param a First state.
      @param b Second state.
      @return [true] when identical. *)
  val equal : t -> t -> bool

  (** Pretty-prints [s] onto [fmt].
      @param fmt Destination formatter.
      @param s State variant.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** Parsed incoming WebSocket frame/message (`struct c_abstract_http_ws_event`). *)
module Event : sig
  (** Delivered WebSocket frame payload and metadata. *)
  type t = {
    opcode : Opcode.t;  (** Frame opcode. *)
    payload : bytes;  (** Binary frame payload (preserving `\x00` bytes). *)
    is_fin : bool;  (** [true] when RFC 6455 `FIN` bit is set. *)
  }
end

(** Handshake configuration for [Ws.init] (`struct c_abstract_http_ws_config`). *)
module Config : sig
  (** WebSocket upgrade configuration. *)
  type t = {
    custom_headers : (Types.Header_name.t * string) list;  (** Extra handshake HTTP headers. *)
    subprotocols : string list;  (** Requested `Sec-WebSocket-Protocol` tokens. *)
    masking_preference : bool;  (** [true] to mask client->server frames (RFC 6455 default). *)
  }

  (** Default client WebSocket configuration (`masking_preference = true`). *)
  val default : t
end

(** Strongly-typed WebSocket frame, error, and close event callbacks. *)
module Handlers : sig
  (** Callback bundle passed to [sync_read_loop], [async_connect], and
      [async_register]. *)
  type t = {
    on_message : Event.t -> (unit, Error.t) result;  (** Invoked on incoming frames. *)
    on_error : Error.t -> (unit, Error.t) result;  (** Invoked on framing/socket errors. *)
    on_close : int -> (unit, Error.t) result;  (** Invoked with RFC 6455 close code. *)
  }
end

(** Initializes WebSocket stream state on [req] (`c_abstract_http_ws_init`).
    @param config Optional [Config.t] (defaults to [Config.default]).
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
val init : ?config:Config.t -> Request.t -> (unit, Error.t) result

(** Installs or clears custom `wss://` TLS hooks on [req]
    (`c_abstract_http_ws_set_tls_hooks`).
    @param hooks_opt Optional packed [Raw_transport.Tls_hooks.packed].
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
val set_tls_hooks :
  Raw_transport.Tls_hooks.packed option -> Request.t -> (unit, Error.t) result

(** Runs a blocking WebSocket frame read loop (`c_abstract_http_ws_sync_read_loop`)
    with the OCaml 5.5 runtime lock released.
    @param cancel_token Optional cooperative [Cancel_token.t] exit flag.
    @param handlers Frame/error/close callback bundle.
    @param client Active [Client.t].
    @param req Upgraded/initialized [Request.t].
    @return [Ok ()] on clean close/cancel, or [Error err]. *)
val sync_read_loop :
  ?cancel_token:Cancel_token.t ->
  handlers:Handlers.t ->
  Client.t ->
  Request.t ->
  (unit, Error.t) result

(** Performs an HTTP/1.1 `101 Switching Protocols` upgrade and registers
    non-blocking full-duplex handlers on [client]'s attached [Event_loop.t]
    (`c_abstract_http_ws_async_connect`).
    @param handlers Frame/error/close callback bundle.
    @param client Active [Client.t] with an attached [Event_loop.t].
    @param req Initialized WebSocket [Request.t].
    @return [Ok ()] or [Error err]. *)
val async_connect :
  handlers:Handlers.t -> Client.t -> Request.t -> (unit, Error.t) result

(** Registers an already-connected WebSocket [req] with [client]'s asynchronous
    event loop or thread pool (`c_abstract_http_ws_async_register`).
    @param handlers Frame/error/close callback bundle.
    @param client Active [Client.t].
    @param req Connected WebSocket [Request.t].
    @return [Ok ()] or [Error err]. *)
val async_register :
  handlers:Handlers.t -> Client.t -> Request.t -> (unit, Error.t) result

(** Sends a synchronous WebSocket frame (`c_abstract_http_ws_send`) with the
    OCaml 5.5 runtime lock released.
    @param opcode Frame [Opcode.t].
    @param payload Binary-safe [Payload.t] frame body.
    @param req Connected WebSocket [Request.t].
    @return [Ok ()] or [Error err]. *)
val send : opcode:Opcode.t -> Payload.t -> Request.t -> (unit, Error.t) result

(** Sends a UTF-8 `Text` WebSocket frame synchronously.
    @param text UTF-8 string payload.
    @param req Connected WebSocket [Request.t].
    @return [Ok ()] or [Error err]. *)
val send_text : string -> Request.t -> (unit, Error.t) result

(** Sends a `Binary` WebSocket frame synchronously.
    @param payload Binary [Payload.t].
    @param req Connected WebSocket [Request.t].
    @return [Ok ()] or [Error err]. *)
val send_binary : Payload.t -> Request.t -> (unit, Error.t) result

(** Queues a WebSocket frame for non-blocking asynchronous transmission
    (`c_abstract_http_ws_send_async`).
    @param opcode Frame [Opcode.t].
    @param payload Binary-safe [Payload.t] frame body.
    @param req Connected WebSocket [Request.t].
    @return [Ok ()] or [Error err]. *)
val send_async :
  opcode:Opcode.t -> Payload.t -> Request.t -> (unit, Error.t) result

(** Sends an RFC 6455 `Close` control frame (`c_abstract_http_ws_close`).
    @param status_code RFC 6455 status code (defaults to `1000` normal closure).
    @param req Connected WebSocket [Request.t].
    @return [Ok ()] or [Error err]. *)
val close_frame : ?status_code:int -> Request.t -> (unit, Error.t) result

(** Releases WebSocket stream state attached to [req] (`c_abstract_http_ws_free`).
    @param req Target [Request.t].
    @return [Ok ()] or [Error err]. *)
val free : Request.t -> (unit, Error.t) result
