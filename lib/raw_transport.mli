(** Raw POSIX/WinSock HTTP transport context (`http_raw.h`) and strongly-typed
    [Stdlib.Type.Id] pluggable TLS session hooks (zero [Obj.magic]). *)

(** Pluggable custom TLS session engine (`struct HttpRawTlsHooks`). *)
module Tls_hooks : sig
  (** Non-blocking socket readiness demand returned by TLS callbacks. *)
  type want =
    | Done  (** `0` — step completed or made forward progress. *)
    | Want_read  (** `1` — waiting for underlying socket readability. *)
    | Want_write  (** `2` — waiting for underlying socket writability. *)

  (** Encodes [w] into C `*out_want` integer (`0`, `1`, or `2`).
      @param w Readiness demand variant.
      @return C integer code. *)
  val want_to_c : want -> int

  (** Strongly-typed TLS provider parameterized over session type ['s] and
      backed by [Stdlib.Type.Id] (zero [Obj.magic]). *)
  type 's t = {
    session_id : 's Type.Id.t;  (** Runtime [Type.Id] witness for ['s]. *)
    open_session : sock_fd:int -> host:string -> ('s, Error.t) result;  (** Attach TLS session to connected [sock_fd]. *)
    handshake : 's -> (want, Error.t) result;  (** Drive TLS client handshake. *)
    read : 's -> int -> (string * want, Error.t) result;  (** Read up to [cap] decrypted bytes. *)
    write : 's -> string -> (int * want, Error.t) result;  (** Write plaintext bytes returning [(bytes_written, want)]. *)
    close_session : 's -> (unit, Error.t) result;  (** Tear down and release TLS session ['s]. *)
  }

  (** Existentially packed TLS hook provider erasing ['s] safely via [Type.Id]. *)
  type packed =
    | Pack : 's t -> packed  (** Existential wrapper over ['s t]. *)

  (** Internal encoder compiling [packed] into the 5-tuple of integer-slot
      wire closures consumed by [cah_ocaml_callbacks.c].
      @param p Existentially packed TLS hooks.
      @return 5-tuple of C-bridge closures. *)
  val compile_wire_tuple :
    packed ->
    (int -> string -> (int, int * string) result)
    * (int -> (int, int * string) result)
    * (int -> int -> (string * int, int * string) result)
    * (int -> string -> (int * int, int * string) result)
    * (int -> (int, int * string) result)
end

(** Abstract handle to a raw socket C [HttpTransportContext]. *)
type t

(** Initializes the global raw socket subsystem (`http_raw_global_init`).
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
val global_init : unit -> (unit, Error.t) result

(** Cleans up the global raw socket subsystem (`http_raw_global_cleanup`).
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
val global_cleanup : unit -> (unit, Error.t) result

(** Allocates a new raw socket [Raw_transport.t] (`http_raw_context_init`).
    @param () Unit argument.
    @return [Ok transport] or [Error err]. *)
val create : unit -> (t, Error.t) result

(** Idempotently closes and releases [ctx] (`http_raw_context_free`).
    @param ctx Raw transport handle to close.
    @return [Ok ()] or [Error err]. *)
val close : t -> (unit, Error.t) result

(** Checks whether [ctx] has been closed.
    @param ctx Raw transport handle to inspect.
    @return [true] when closed. *)
val is_closed : t -> bool

(** Bracketed helper creating a [Raw_transport.t], running [f], and closing
    unconditionally.
    @param f Computation receiving the open [Raw_transport.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
val with_transport : (t -> ('a, Error.t) result) -> ('a, Error.t) result

(** Applies [cfg] settings onto [ctx] (`http_raw_config_apply`).
    @param cfg Open [Config.t] handle.
    @param ctx Target raw transport handle.
    @return [Ok ()] or [Error err]. *)
val apply_config : Config.t -> t -> (unit, Error.t) result

(** Registers or clears custom OCaml [Tls_hooks.packed] on [ctx]
    (`http_raw_set_tls_hooks`).
    @param hooks_opt Optional packed TLS hooks (`None` restores native OS TLS).
    @param ctx Target raw transport handle.
    @return [Ok ()] or [Error err]. *)
val set_tls_hooks : Tls_hooks.packed option -> t -> (unit, Error.t) result

(** Executes a synchronous HTTP request over raw sockets (`http_raw_send`) with
    the OCaml 5.5 runtime lock released.
    @param req Configured [Request.t].
    @param ctx Active [Raw_transport.t].
    @return [Ok response] or [Error err]. *)
val send : Request.t -> t -> (Response.t, Error.t) result

(** Dispatches multiple HTTP requests asynchronously over [loop] via
    `http_raw_send_multi`.
    @param loop Active [Event_loop.t].
    @param requests Non-empty list of [Request.t] handles.
    @param ctx Active [Raw_transport.t].
    @return [Ok futures] or [Error err]. *)
val send_multi :
  Event_loop.t -> Request.t list -> t -> (Future.t list, Error.t) result
