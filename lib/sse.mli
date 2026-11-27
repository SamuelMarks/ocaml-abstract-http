(** WHATWG Server-Sent Events (`text/event-stream`) parser, reconnection state,
    and synchronous / asynchronous stream readers (`http_sse.h`). *)

(** SSE connection lifecycle state (`enum c_abstract_http_sse_state`). *)
module State : sig
  (** SSE stream state discriminant. *)
  type t =
    | Connecting  (** `0` — initial HTTP stream connection pending. *)
    | Connected  (** `1` — stream connected and receiving events. *)
    | Reconnecting  (** `2` — waiting to reconnect with `Last-Event-ID`. *)
    | Closed  (** `3` — stream permanently closed. *)

  (** Encodes [s] into C `enum c_abstract_http_sse_state`.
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

(** Parsed Server-Sent Event (`struct c_abstract_http_sse_event`). *)
module Event : sig
  (** Delivered SSE record. *)
  type t = {
    id : string option;  (** Optional `id:` field (`None` if omitted). *)
    event_type : string;  (** Event name (`"message"` by WHATWG default). *)
    data : string;  (** Concatenated multi-line `data:` payload. *)
  }
end

(** Configuration for [Sse.init] (`struct c_abstract_http_sse_config`). *)
module Config : sig
  (** SSE stream configuration. *)
  type t = {
    last_event_id : string option;  (** Initial `Last-Event-ID` header value for stream resumption. *)
    retry_timeout : Types.Timeout_ms.t;  (** Initial reconnect delay (`retry:`). *)
  }

  (** Default SSE configuration (`last_event_id = None`, `retry_timeout = 3000ms`). *)
  val default : t
end

(** Strongly-typed SSE event, error, and close callbacks. *)
module Handlers : sig
  (** Callback bundle passed to [sync_read_loop] and [async_register]. *)
  type t = {
    on_event : Event.t -> (unit, Error.t) result;  (** Invoked on complete SSE messages. *)
    on_error : Error.t -> (unit, Error.t) result;  (** Invoked on stream/parse errors. *)
    on_close : unit -> (unit, Error.t) result;  (** Invoked when stream closes permanently. *)
  }
end

(** Initializes SSE stream headers and state on [req] (`c_abstract_http_sse_init`).
    @param config Optional [Config.t] (defaults to [Config.default]).
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
val init : ?config:Config.t -> Request.t -> (unit, Error.t) result

(** Runs a blocking SSE read loop (`c_abstract_http_sse_sync_read_loop`) with
    the OCaml 5.5 runtime lock released.
    @param cancel_token Optional cooperative [Cancel_token.t] exit flag.
    @param handlers Event/error/close callback bundle.
    @param client Active [Client.t].
    @param req Initialized SSE [Request.t].
    @return [Ok ()] on clean exit/cancel, or [Error err]. *)
val sync_read_loop :
  ?cancel_token:Cancel_token.t ->
  handlers:Handlers.t ->
  Client.t ->
  Request.t ->
  (unit, Error.t) result

(** Registers an SSE stream on [client]'s asynchronous event loop
    (`c_abstract_http_sse_async_register`).
    @param handlers Event/error/close callback bundle.
    @param client Active [Client.t] with an attached [Event_loop.t].
    @param req Initialized SSE [Request.t].
    @return [Ok ()] or [Error err]. *)
val async_register :
  handlers:Handlers.t -> Client.t -> Request.t -> (unit, Error.t) result

(** Releases SSE stream resources attached to [req] (`c_abstract_http_sse_free`).
    @param req Target [Request.t].
    @return [Ok ()] or [Error err]. *)
val free : Request.t -> (unit, Error.t) result
