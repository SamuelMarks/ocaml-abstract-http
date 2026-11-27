(** Strongly-typed Actor & Message Bus modality (`actor.h`) backed by
    [Stdlib.Type.Id] witnesses with zero [Obj.magic]. *)

open Result_syntax

(** Standard and custom actor message discriminants
    (`enum AbstractHttpMessageType`). *)
module Message_kind = struct
  (** Actor message classification. *)
  type t =
    | Http_send  (** `ABSTRACT_HTTP_MSG_HTTP_SEND` (`1`). *)
    | Http_response  (** `ABSTRACT_HTTP_MSG_HTTP_RESPONSE` (`2`). *)
    | Shutdown  (** `ABSTRACT_HTTP_MSG_SHUTDOWN` (`3`). *)
    | Custom of int  (** `ABSTRACT_HTTP_MSG_CUSTOM` (`>= 1000` or user tag). *)

  (** Encodes [k] into its C integer message type.
      @param k Message kind variant.
      @return C integer discriminant. *)
  let to_c_int = function
    | Http_send -> 1
    | Http_response -> 2
    | Shutdown -> 3
    | Custom n -> n

  (** Decodes a C integer message type into [t].
      @param code C integer discriminant.
      @return Corresponding [Message_kind.t]. *)
  let of_c_int = function
    | 1 -> Http_send
    | 2 -> Http_response
    | 3 -> Shutdown
    | n -> Custom n

  (** Formats [k] as a human-readable identifier string.
      @param k Message kind variant.
      @return Formatted string label. *)
  let to_string = function
    | Http_send -> "http_send"
    | Http_response -> "http_response"
    | Shutdown -> "shutdown"
    | Custom n -> Printf.sprintf "custom(%d)" n

  (** Tests equality between two [Message_kind.t] values.
      @param a First message kind.
      @param b Second message kind.
      @return [true] when equal. *)
  let equal a b = Int.equal (to_c_int a) (to_c_int b)

  (** Pretty-prints [k] onto [fmt].
      @param fmt Destination formatter.
      @param k Message kind variant.
      @return [()]. *)
  let pp fmt k = Format.pp_print_string fmt (to_string k)
end

(** Pluggable global actor runtime hooks (`struct AbstractHttpActorHooks`). *)
module Hooks = struct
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

(** Installs or clears custom global actor hooks.
    @param hooks_opt [Some hooks] to install, or [None] to restore default C bus.
    @return [Ok ()] or [Error err]. *)
let set_hooks hooks_opt =
  let wire_opt =
    match hooks_opt with
    | None -> None
    | Some (h : Hooks.t) ->
        let w_binit () =
          Ffi_bridge.encode_cb_result (fun id -> id) (h.bus_init ())
        in
        let w_bfree id =
          Ffi_bridge.encode_cb_result (fun () -> 0) (h.bus_free id)
        in
        let w_bproc id =
          Ffi_bridge.encode_cb_result (fun n -> n) (h.bus_process id)
        in
        let w_spawn bid name sslot =
          Ffi_bridge.encode_cb_result (fun aid -> aid)
            (h.actor_spawn bid name sslot)
        in
        let w_send rid mtype pslot =
          Ffi_bridge.encode_cb_result (fun () -> 0)
            (h.actor_send rid (Message_kind.of_c_int mtype) pslot)
        in
        let w_gstate aid =
          Ffi_bridge.encode_cb_result (fun s -> s) (h.actor_get_state aid)
        in
        let w_gname aid =
          Ffi_bridge.encode_cb_result (fun s -> s) (h.actor_get_name aid)
        in
        Some (w_binit, w_bfree, w_bproc, w_spawn, w_send, w_gstate, w_gname)
  in
  Error.check_c_rc ~operation:"abstract_http_actor_set_hooks"
    (Ffi_bridge.actor_set_hooks wire_opt)

(** Strongly-typed message keys, outgoing messages, and received envelopes. *)
module Message = struct
  (** Runtime type witness key for messages carrying payloads of type ['a]. *)
  type 'a key = 'a Type.Id.t

  (** Outgoing typed actor message carrying payload of type ['a]. *)
  type 'a t = {
    msg_kind : Message_kind.t;  (** Discriminant message kind. *)
    alloc_slot : unit -> int;  (** Allocates a registry slot (`0` for control messages). *)
  }

  (** Envelope delivered to an actor handler during [Message_bus.process]. *)
  type envelope = {
    env_kind : Message_kind.t;  (** Delivered message kind. *)
    env_slot : int;  (** Delivered registry payload slot (`0` when absent). *)
  }

  (** Creates a fresh runtime type key for ['a] payloads.
      @param () Unit argument.
      @return Fresh ['a key] witness. *)
  let create_key (type a) () : a key = Type.Id.make ()

  (** Constructs an outgoing ['a Message.t] tagged with [key].
      @param kind Optional [Message_kind.t] (defaults to `Custom 1000`).
      @param key Witness key for ['a].
      @param payload Typed payload value.
      @return Constructed ['a Message.t]. *)
  let make ?(kind = Message_kind.Custom 1000) key payload =
    {
      msg_kind = kind;
      alloc_slot = (fun () -> Ffi_bridge.Registry.alloc key payload);
    }

  (** Constructs a payload-free control message.
      @param kind Control [Message_kind.t].
      @return Unit control message. *)
  let control kind = { msg_kind = kind; alloc_slot = (fun () -> 0) }

  (** Inspects the [Message_kind.t] of a delivered [envelope].
      @param env Delivered message envelope.
      @return [Message_kind.t] of [env]. *)
  let kind env = env.env_kind

  (** Extracts the typed ['a] payload from [env] using [key].
      @param key Expected ['a key] witness.
      @param env Delivered message envelope.
      @return [Ok (Some v)] when present and matching, [Ok None] when `0`, or
      [Error Type_witness_mismatch]. *)
  let unpack key env =
    if env.env_slot = 0 then Ok None
    else
      Ffi_bridge.Registry.find ~resource:"Actor.Message"
        ~operation:"Actor.Message.unpack" key env.env_slot
end

(** Publish/subscribe actor message bus (`struct AbstractHttpMessageBus`). *)
module Message_bus = struct
  (** Boxed message bus handle tracking owned registry slots for clean teardown. *)
  type t = {
    box : Ffi_bridge.message_bus_box;  (** Underlying C message bus custom block. *)
    mtx : Mutex.t;  (** Protects [owned_slots]. *)
    mutable owned_slots : int list;  (** State and undelivered message slot IDs. *)
  }

  (** Registers a slot ID with [bus] so [close] frees any remaining slots.
      @param slot_id Positive registry slot identifier.
      @param bus Hosting message bus.
      @return [()]. *)
  let track_slot slot_id bus =
    if slot_id > 0 then (
      Mutex.lock bus.mtx;
      bus.owned_slots <- slot_id :: bus.owned_slots;
      Mutex.unlock bus.mtx)

  (** Allocates a new [Message_bus.t].
      @param () Unit argument.
      @return [Ok bus] or [Error err]. *)
  let init () =
    let dom = Ffi_bridge.current_domain_id () in
    let+ box =
      Ffi_bridge.unwrap_created ~operation:"Actor.Message_bus.init"
        (Ffi_bridge.message_bus_create dom)
    in
    { box; mtx = Mutex.create (); owned_slots = [] }

  (** Processes all queued messages on [bus].
      @param bus Open message bus handle.
      @return [Ok processed_count] or [Error err]. *)
  let process bus =
    let* () =
      Ffi_bridge.ensure_open ~resource:"Message_bus"
        ~operation:"Actor.Message_bus.process" bus.box
    in
    let rc, count = Ffi_bridge.message_bus_process bus.box in
    let+ () =
      Error.check_c_rc ~operation:"abstract_http_message_bus_process" rc
    in
    count

  (** Attaches or detaches [bus_opt] on [client] (`client->message_bus`).
      @param bus_opt Optional open [Message_bus.t] (`None` detaches).
      @param client Target [Client.t].
      @return [Ok ()] or [Error err]. *)
  let attach_to_client bus_opt client =
    let* cbox = Client.to_raw_box client in
    let* raw_opt =
      match bus_opt with
      | None -> Ok None
      | Some b ->
          let+ () =
            Ffi_bridge.ensure_open ~resource:"Message_bus"
              ~operation:"Actor.Message_bus.attach_to_client" b.box
          in
          Some b.box
    in
    Error.check_c_rc ~operation:"cah_ocaml_client_set_message_bus"
      (Ffi_bridge.client_set_message_bus cbox raw_opt)

  (** Idempotently closes [bus] and releases all tracked registry slots.
      @param bus Message bus handle to close.
      @return [Ok ()] or [Error err]. *)
  let close bus =
    Mutex.lock bus.mtx;
    let slots = bus.owned_slots in
    bus.owned_slots <- [];
    Mutex.unlock bus.mtx;
    List.iter Ffi_bridge.Registry.remove slots;
    Ffi_bridge.close_box ~operation:"Actor.Message_bus.close" bus.box

  (** Checks whether [bus] has been closed.
      @param bus Message bus handle to inspect.
      @return [true] when closed. *)
  let is_closed bus = Ffi_bridge.box_is_closed bus.box

  (** Bracketed helper allocating a [Message_bus.t], running [f], and closing
      unconditionally.
      @param f Computation receiving the open [Message_bus.t].
      @return Result of [f] combined with cleanup via [Error.keep_first]. *)
  let with_bus f = protect ~acquire:init ~release:close f
end

(** Boxed actor handle pairing a ['state Type.Id.t] witness with a C actor. *)
type 'state t = {
  state_id : 'state Type.Id.t;  (** Runtime GADT witness for ['state]. *)
  state_slot : int;  (** Registry slot storing current ['state]. *)
  box : Ffi_bridge.actor_box;  (** Underlying C actor custom block. *)
}

(** Spawns a new actor on [bus] owning initial [state] and message [handler].
    @param name Human-readable actor name (NUL-free).
    @param state Initial actor state of type ['state].
    @param handler Transition function `('state -> Message.envelope -> ('state, Error.t) result)`.
    @param bus Hosting [Message_bus.t].
    @return [Ok actor] or [Error err]. *)
let spawn (type s) ~name ~(state : s) ~handler (bus : Message_bus.t) :
    (s t, Error.t) result =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Message_bus" ~operation:"Actor.spawn"
      bus.box
  in
  let* () =
    Ffi_bridge.ensure_no_nul ~field:"name" ~operation:"Actor.spawn" name
  in
  let state_id : s Type.Id.t = Type.Id.make () in
  let state_slot = Ffi_bridge.Registry.alloc state_id state in
  let dom = Ffi_bridge.current_domain_id () in
  let wire mtype payload_slot =
    let env : Message.envelope =
      {
        env_kind = Message_kind.of_c_int mtype;
        env_slot = payload_slot;
      }
    in
    let res =
      let* cur_opt =
        Ffi_bridge.Registry.find ~resource:"Actor" ~operation:"Actor.handler"
          state_id state_slot
      in
      match cur_opt with
      | None ->
          Error
            (Error.make ~operation:"Actor.handler"
               (Closed_handle { resource = "Actor" }))
      | Some cur ->
          let* next_state = handler cur env in
          Ffi_bridge.Registry.replace ~resource:"Actor"
            ~operation:"Actor.handler" state_id state_slot next_state
    in
    if payload_slot > 0 then Ffi_bridge.Registry.remove payload_slot;
    Ffi_bridge.encode_cb_result (fun () -> 0) res
  in
  match
    Ffi_bridge.unwrap_created ~operation:"Actor.spawn"
      (Ffi_bridge.actor_spawn dom bus.box name state_slot wire)
  with
  | Error e ->
      Ffi_bridge.Registry.remove state_slot;
      Error e
  | Ok box ->
      Message_bus.track_slot state_slot bus;
      Ok { state_id; state_slot; box }

(** Enqueues [msg] for asynchronous delivery to [receiver] on [bus].
    @param sender Optional sending actor handle.
    @param bus Hosting [Message_bus.t].
    @param receiver Target receiving actor handle.
    @param msg Typed outgoing ['payload Message.t].
    @return [Ok ()] or [Error err]. *)
let send ?sender (bus : Message_bus.t) receiver (msg : _ Message.t) =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Message_bus" ~operation:"Actor.send"
      bus.box
  in
  let* () =
    Ffi_bridge.ensure_open ~resource:"Actor" ~operation:"Actor.send"
      receiver.box
  in
  let* sender_opt =
    match sender with
    | None -> Ok None
    | Some s ->
        let+ () =
          Ffi_bridge.ensure_open ~resource:"Actor" ~operation:"Actor.send" s.box
        in
        Some s.box
  in
  let pslot = msg.alloc_slot () in
  let rc =
    Ffi_bridge.actor_send bus.box sender_opt receiver.box
      (Message_kind.to_c_int msg.msg_kind)
      pslot
  in
  if rc <> 0 then (
    if pslot > 0 then Ffi_bridge.Registry.remove pslot;
    Error (Error.of_c_rc ~operation:"abstract_http_actor_send" rc))
  else (
    Message_bus.track_slot pslot bus;
    Ok ())

(** Retrieves the current ['state] of [actor].
    @param actor Open actor handle.
    @return [Ok state] or [Error err]. *)
let get_state actor =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Actor" ~operation:"Actor.get_state"
      actor.box
  in
  let rc, c_slot = Ffi_bridge.actor_get_state_slot actor.box in
  let* () = Error.check_c_rc ~operation:"abstract_http_actor_get_state" rc in
  let* found =
    Ffi_bridge.Registry.find ~resource:"Actor" ~operation:"Actor.get_state"
      actor.state_id c_slot
  in
  match found with
  | Some v -> Ok v
  | None ->
      Error
        (Error.make ~operation:"Actor.get_state"
           (Closed_handle { resource = "Actor" }))

(** Replaces the current ['state] stored in [actor]'s registry slot.
    @param new_state Updated state value.
    @param actor Open actor handle.
    @return [Ok ()] or [Error err]. *)
let set_state new_state actor =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Actor" ~operation:"Actor.set_state"
      actor.box
  in
  Ffi_bridge.Registry.replace ~resource:"Actor" ~operation:"Actor.set_state"
    actor.state_id actor.state_slot new_state

(** Queries the human-readable name of [actor].
    @param actor Open actor handle.
    @return [Ok name] or [Error err]. *)
let get_name actor =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Actor" ~operation:"Actor.get_name"
      actor.box
  in
  let rc, name = Ffi_bridge.actor_get_name actor.box in
  let+ () = Error.check_c_rc ~operation:"abstract_http_actor_get_name" rc in
  name

(** Detaches [actor]'s handler root and marks its OCaml handle closed.
    @param actor Actor handle to close.
    @return [Ok ()] or [Error err]. *)
let close actor =
  Ffi_bridge.Registry.remove actor.state_slot;
  Ffi_bridge.close_box ~operation:"Actor.close" actor.box

(** Checks whether [actor] has been closed.
    @param actor Actor handle to inspect.
    @return [true] when closed. *)
let is_closed actor = Ffi_bridge.box_is_closed actor.box
