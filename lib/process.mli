(** Child worker processes, bidirectional anonymous IPC pipes, and binary HTTP
    request/response IPC codecs wrapping [process.h]. *)

(** Pluggable global process & IPC hooks (`struct AbstractHttpProcessHooks`). *)
module Hooks : sig
  (** External process/IPC callback table. *)
  type t = {
    spawn : unit -> (int * int * int, Error.t) result;  (** Spawn `(proc_id, p2c_id, c2p_id)`. *)
    wait_and_free : int -> (int, Error.t) result;  (** Wait on `proc_id` returning `exit_code`. *)
    ipc_write : int -> string -> (unit, Error.t) result;  (** Write binary string to `pipe_id`. *)
    ipc_read : int -> int -> (string, Error.t) result;  (** Read up to `len` bytes from `pipe_id`. *)
  }
end

(** Installs or clears custom global process/IPC hooks
    (`abstract_http_process_set_hooks`).
    @param hooks_opt [Some hooks] to install, or [None] to restore OS pipes/processes.
    @return [Ok ()] or [Error err]. *)
val set_hooks : Hooks.t option -> (unit, Error.t) result

(** Bidirectional anonymous OS pipe (`struct AbstractHttpIpcPipe`). *)
module Ipc_pipe : sig
  (** Abstract handle to a C [AbstractHttpIpcPipe]. *)
  type t

  (** Allocates an anonymous IPC pipe pair (`abstract_http_ipc_pipe_init`).
      @param () Unit argument.
      @return [Ok pipe] or [Error err]. *)
  val init : unit -> (t, Error.t) result

  (** Idempotently closes both ends of [pipe] (`abstract_http_ipc_pipe_free`).
      @param pipe IPC pipe handle to close.
      @return [Ok ()] or [Error err]. *)
  val close : t -> (unit, Error.t) result

  (** Checks whether [pipe] has been closed.
      @param pipe IPC pipe handle to inspect.
      @return [true] when closed. *)
  val is_closed : t -> bool

  (** Writes binary-safe [payload] bytes to [pipe] with the OCaml 5.5 runtime
      lock released (`abstract_http_ipc_write`).
      @param payload Binary payload to transmit.
      @param pipe Target open [Ipc_pipe.t].
      @return [Ok ()] or [Error err]. *)
  val write : Payload.t -> t -> (unit, Error.t) result

  (** Reads [len] bytes from [pipe] with the OCaml 5.5 runtime lock released
      (`abstract_http_ipc_read`).
      @param len Exact number of bytes to read (`>= 0`).
      @param pipe Source open [Ipc_pipe.t].
      @return [Ok bytes_buf] or [Error err]. *)
  val read : len:int -> t -> (bytes, Error.t) result

  (** Bracketed helper allocating an [Ipc_pipe.t], running [f], and closing
      unconditionally.
      @param f Computation receiving the open [Ipc_pipe.t].
      @return Result of [f] combined with cleanup via [Error.keep_first]. *)
  val with_pipe : (t -> ('a, Error.t) result) -> ('a, Error.t) result
end

(** Spawned child worker process (`struct AbstractHttpProcess`). *)
module Child : sig
  (** Abstract handle to a C [AbstractHttpProcess]. *)
  type t

  (** Bundle returned by [spawn] containing the child handle and its two IPC
      communication pipes. *)
  type spawn_result = {
    process : t;  (** Child worker process handle. *)
    parent_to_child : Ipc_pipe.t;  (** Pipe written by parent, read by child. *)
    child_to_parent : Ipc_pipe.t;  (** Pipe written by child, read by parent. *)
  }

  (** Spawns a child worker process with parent/child IPC pipes
      (`abstract_http_process_spawn`).
      @param () Unit argument.
      @return [Ok spawn_result] or [Error err]. *)
  val spawn : unit -> (spawn_result, Error.t) result

  (** Waits for [proc] to exit (with the OCaml 5.5 runtime lock released),
      frees its C handle, and returns its exit code
      (`abstract_http_process_wait_and_free`).
      @param proc Open child process handle.
      @return [Ok exit_code] or [Error err]. *)
  val wait_and_free : t -> (int, Error.t) result

  (** Idempotently waits for and closes [proc] if not yet reaped.
      @param proc Child process handle to close.
      @return [Ok ()] or [Error err]. *)
  val close : t -> (unit, Error.t) result

  (** Checks whether [proc] has already been reaped/closed.
      @param proc Child process handle to inspect.
      @return [true] when closed. *)
  val is_closed : t -> bool
end

(** Binary wire serialization & deserialization for [Request.t] and [Response.t]
    across IPC boundaries. *)
module Ipc_codec : sig
  (** Serializes [req] into a binary frame (`abstract_http_ipc_serialize_request`).
      @param req Open [Request.t] to serialize.
      @return [Ok frame_bytes] or [Error err]. *)
  val serialize_request : Request.t -> (bytes, Error.t) result

  (** Deserializes [payload] into an open [req]
      (`abstract_http_ipc_deserialize_request`).
      @param payload Binary serialized request frame.
      @param req Destination open [Request.t].
      @return [Ok ()] or [Error err]. *)
  val deserialize_request : Payload.t -> Request.t -> (unit, Error.t) result

  (** Serializes [res] into a binary frame (`abstract_http_ipc_serialize_response`).
      @param res Open [Response.t] to serialize.
      @return [Ok frame_bytes] or [Error err]. *)
  val serialize_response : Response.t -> (bytes, Error.t) result

  (** Deserializes [payload] into an open [res]
      (`abstract_http_ipc_deserialize_response`).
      @param payload Binary serialized response frame.
      @param res Destination open [Response.t].
      @return [Ok ()] or [Error err]. *)
  val deserialize_response : Payload.t -> Response.t -> (unit, Error.t) result
end
