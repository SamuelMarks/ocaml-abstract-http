(** Strongly-typed Actor & Message Bus modality (`actor.h`) backed by
    [Stdlib.Type.Id] witnesses with zero [Obj.magic]. *)

(** Standard and custom actor message discriminants
    (`enum AbstractHttpMessageType`). *)
module Message_kind : sig
  (** Actor message classification. *)
  type t =
    | Http_send  (** `ABSTRACT_HTTP_MSG_HTTP_SEND` (`1`). *)
    | Http_response  (** `ABSTRACT_HTTP_MSG_HTTP_RESPONSE` (`2`). *)
    | Shutdown  (** `ABSTRACT_HTTP_MSG_SHUTDOWN` (`3`). *)
    | Custom of int  (** `ABSTRACT_HTTP_MSG_CUSTOM` (`>= 1000` or user tag). *)

  (** Encodes [k] into its C integer message type.
      @param k Message kind variant.
      @return C integer discriminant. *)
  val to_c_int : t -> int

  (** Decodes a C integer message type into [t].
      @param code C integer discriminant.
      @return Corresponding [Message_kind.t]. *)
  val of_c_int : int -> t

  (** Formats [k] as a human-readable identifier string.
      @param k Message kind variant.
      @return Formatted string label. *)
  val to_string : t -> string

  (** Tests equality between two [Message_kind.t] values.
      @param a First message kind.
      @param b Second message kind.
      @return [true] when equal. *)
  val equal : t -> t -> bool

  (** Pretty-prints [k] onto [fmt].
      @param fmt Destination formatter.
      @param k Message kind variant.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** Pluggable global actor runtime hooks (`struct AbstractHttpActorHooks`). *)
module Hooks : sig
  (** External actor runtime callback table. *)
  type t = {
    bus_init : unit -> (int, Error.t) result;  (** Allocate external bus ID. *)
    bus_free : int -> (unit, Error.t) result;  (** Destroy external bus by ID. *)
    bus_process : int -> (int, Error.t) result;  (** Drain bus returning processed count. *)
    actor_spawn : int -> string -> int -> (int, Error.t) result;  (** Spawn actor `(bus_id -> name -> state_slot -> actor_id)`. *)
    actor_send : int -> Message_kind.t -> int -> (unit, Error.t) result;  (** Deliver `(recv_id -> kind -> payload_slot)`. *)
    actor_get_state : int -> (int, Error.t) result;  (** Lookup `state_slot` for `actor_id`. *)
    actor_get_name : int -> (string, Error.t) result;  (** Lookup `name` for `actor_id`. *)
  }
end

(** Installs or clears custom global actor hooks (`abstract_http_actor_set_hooks`).
    @param hooks_opt [Some hooks] to install, or [None] to restore default C bus.
    @return [Ok ()] or [Error err]. *)
val set_hooks : Hooks.t option -> (unit, Error.t) result

(** Strongly-typed message keys, outgoing messages, and received envelopes. *)
module Message : sig
  (** Runtime type witness key for messages carrying payloads of type ['a]. *)
  type 'a key

  (** Outgoing typed actor message carrying payload of type ['a]. *)
  type 'a t

  (** Envelope delivered to an actor handler during [Message_bus.process]. *)
  type envelope

  (** Creates a fresh runtime type key for ['a] payloads.
      @param () Unit argument.
      @return Fresh ['a key] witness. *)
  val create_key : unit -> 'a key

  (** Constructs an outgoing ['a Message.t] tagged with [key].
      @param kind Optional [Message_kind.t] (defaults to `Custom 1000`).
      @param key Witness key for ['a].
      @param payload Typed payload value.
      @return Constructed ['a Message.t]. *)
  val make : ?kind:Message_kind.t -> 'a key -> 'a -> 'a t

  (** Constructs a payload-free control message (e.g. [Shutdown]).
      @param kind Control [Message_kind.t].
      @return Unit control message. *)
  val control : Message_kind.t -> unit t

  (** Inspects the [Message_kind.t] of a delivered [envelope].
      @param env Delivered message envelope.
      @return [Message_kind.t] of [env]. *)
  val kind : envelope -> Message_kind.t

  (** Extracts the typed ['a] payload from [env] using [key] via
      [Stdlib.Type.Id.provably_equal].
      @param key Expected ['a key] witness.
      @param env Delivered message envelope.
      @return [Ok (Some v)] when present and matching, [Ok None] for control
      messages without payload, or [Error Type_witness_mismatch] on mismatch. *)
  val unpack : 'a key -> envelope -> ('a option, Error.t) result
end

(** Publish/subscribe actor message bus (`struct AbstractHttpMessageBus`). *)
module Message_bus : sig
  (** Abstract handle to a C [AbstractHttpMessageBus]. *)
  type t

  (** Allocates a new [Message_bus.t] (`abstract_http_message_bus_init`).
      @param () Unit argument.
      @return [Ok bus] or [Error err]. *)
  val init : unit -> (t, Error.t) result

  (** Processes all queued messages on [bus] (`abstract_http_message_bus_process`)
      and returns the number of messages dispatched.
      @param bus Open message bus handle.
      @return [Ok processed_count] or [Error err]. *)
  val process : t -> (int, Error.t) result

  (** Attaches or detaches [bus_opt] on [client] (`client->message_bus`).
      @param bus_opt Optional open [Message_bus.t] (`None` detaches).
      @param client Target [Client.t].
      @return [Ok ()] or [Error err]. *)
  val attach_to_client : t option -> Client.t -> (unit, Error.t) result

  (** Idempotently closes [bus] and releases all actor state/message slots owned
      by [bus] (`abstract_http_message_bus_free`).
      @param bus Message bus handle to close.
      @return [Ok ()] or [Error err]. *)
  val close : t -> (unit, Error.t) result

  (** Checks whether [bus] has been closed.
      @param bus Message bus handle to inspect.
      @return [true] when closed. *)
  val is_closed : t -> bool

  (** Bracketed helper allocating a [Message_bus.t], running [f], and closing
      unconditionally.
      @param f Computation receiving the open [Message_bus.t].
      @return Result of [f] combined with cleanup via [Error.keep_first]. *)
  val with_bus : (t -> ('a, Error.t) result) -> ('a, Error.t) result
end

(** Abstract handle to a spawned actor owning typed state ['state]. *)
type 'state t

(** Spawns a new actor on [bus] owning initial [state] and message [handler]
    (`abstract_http_actor_spawn`).
    @param name Human-readable actor name (NUL-free).
    @param state Initial actor state of type ['state].
    @param handler Pure/effectful transition `('state -> Message.envelope -> ('state, Error.t) result)`.
    @param bus Hosting [Message_bus.t].
    @return [Ok actor] or [Error err]. *)
val spawn :
  name:string ->
  state:'state ->
  handler:('state -> Message.envelope -> ('state, Error.t) result) ->
  Message_bus.t ->
  ('state t, Error.t) result

(** Enqueues [msg] for asynchronous delivery to [receiver] on [bus]
    (`abstract_http_actor_send`).
    @param sender Optional sending actor handle.
    @param bus Hosting [Message_bus.t].
    @param receiver Target receiving actor handle.
    @param msg Typed outgoing ['payload Message.t].
    @return [Ok ()] or [Error err]. *)
val send :
  ?sender:_ t ->
  Message_bus.t ->
  _ t ->
  'payload Message.t ->
  (unit, Error.t) result

(** Retrieves the current ['state] of [actor] (`abstract_http_actor_get_state`),
    verified via [Stdlib.Type.Id].
    @param actor Open actor handle.
    @return [Ok state] or [Error err]. *)
val get_state : 'state t -> ('state, Error.t) result

(** Replaces the current ['state] stored in [actor]'s registry slot.
    @param new_state Updated state value.
    @param actor Open actor handle.
    @return [Ok ()] or [Error err]. *)
val set_state : 'state -> 'state t -> (unit, Error.t) result

(** Queries the human-readable name of [actor] (`abstract_http_actor_get_name`).
    @param actor Open actor handle.
    @return [Ok name] or [Error err]. *)
val get_name : _ t -> (string, Error.t) result

(** Detaches [actor]'s handler root and marks its OCaml handle closed (the C
    actor memory itself is freed when its hosting [Message_bus.t] closes).
    @param actor Actor handle to close.
    @return [Ok ()] or [Error err]. *)
val close : _ t -> (unit, Error.t) result

(** Checks whether [actor] has been closed.
    @param actor Actor handle to inspect.
    @return [true] when closed. *)
val is_closed : _ t -> bool
