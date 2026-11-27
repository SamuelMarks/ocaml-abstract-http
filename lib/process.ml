(** Child worker processes, bidirectional anonymous IPC pipes, and binary HTTP
    request/response IPC codecs wrapping [process.h]. *)

open Result_syntax

(** Pluggable global process & IPC hooks (`struct AbstractHttpProcessHooks`). *)
module Hooks = struct
  (** External process/IPC callback table. *)
  type t = {
    spawn : unit -> (int * int * int, Error.t) result;  (** Spawn `(proc_id, p2c_id, c2p_id)`. *)
    wait_and_free : int -> (int, Error.t) result;  (** Wait on `proc_id` returning `exit_code`. *)
    ipc_write : int -> string -> (unit, Error.t) result;  (** Write binary string to `pipe_id`. *)
    ipc_read : int -> int -> (string, Error.t) result;  (** Read up to `len` bytes from `pipe_id`. *)
  }
end

(** Installs or clears custom global process/IPC hooks.
    @param hooks_opt [Some hooks] to install, or [None] to restore OS pipes/processes.
    @return [Ok ()] or [Error err]. *)
let set_hooks hooks_opt =
  let wire_opt =
    match hooks_opt with
    | None -> None
    | Some (h : Hooks.t) ->
        let w_spawn () =
          Ffi_bridge.encode_cb_result (fun ids -> ids) (h.spawn ())
        in
        let w_wait pid =
          Ffi_bridge.encode_cb_result (fun ec -> ec) (h.wait_and_free pid)
        in
        let w_write hid data =
          Ffi_bridge.encode_cb_result (fun () -> 0) (h.ipc_write hid data)
        in
        let w_read hid len =
          Ffi_bridge.encode_cb_result (fun s -> s) (h.ipc_read hid len)
        in
        Some (w_spawn, w_wait, w_write, w_read)
  in
  Error.check_c_rc ~operation:"abstract_http_process_set_hooks"
    (Ffi_bridge.process_set_hooks wire_opt)

(** Bidirectional anonymous OS pipe (`struct AbstractHttpIpcPipe`). *)
module Ipc_pipe = struct
  (** Boxed IPC pipe handle wrapper. *)
  type t = {
    box : Ffi_bridge.ipc_pipe_box;  (** Underlying C IPC pipe custom block. *)
  }

  (** Internal wrapper around a raw [Ffi_bridge.ipc_pipe_box].
      @param box Raw IPC pipe custom block.
      @return Wrapped [Ipc_pipe.t]. *)
  let of_raw_box box = { box }

  (** Allocates an anonymous IPC pipe pair (`abstract_http_ipc_pipe_init`).
      @param () Unit argument.
      @return [Ok pipe] or [Error err]. *)
  let init () =
    let dom = Ffi_bridge.current_domain_id () in
    let+ box =
      Ffi_bridge.unwrap_created ~operation:"Process.Ipc_pipe.init"
        (Ffi_bridge.ipc_pipe_create dom)
    in
    { box }

  (** Idempotently closes both ends of [pipe].
      @param pipe IPC pipe handle to close.
      @return [Ok ()] or [Error err]. *)
  let close pipe =
    Ffi_bridge.close_box ~operation:"Process.Ipc_pipe.close" pipe.box

  (** Checks whether [pipe] has been closed.
      @param pipe IPC pipe handle to inspect.
      @return [true] when closed. *)
  let is_closed pipe = Ffi_bridge.box_is_closed pipe.box

  (** Writes binary-safe [payload] bytes to [pipe].
      @param payload Binary payload to transmit.
      @param pipe Target open [Ipc_pipe.t].
      @return [Ok ()] or [Error err]. *)
  let write payload pipe =
    let* () =
      Ffi_bridge.ensure_open ~resource:"Ipc_pipe"
        ~operation:"Process.Ipc_pipe.write" pipe.box
    in
    let raw = Payload.to_string payload in
    Error.check_c_rc ~operation:"abstract_http_ipc_write"
      (Ffi_bridge.ipc_pipe_write pipe.box raw)

  (** Reads [len] bytes from [pipe].
      @param len Exact number of bytes to read (`>= 0`).
      @param pipe Source open [Ipc_pipe.t].
      @return [Ok bytes_buf] or [Error err]. *)
  let read ~len pipe =
    let* () =
      Ffi_bridge.ensure_open ~resource:"Ipc_pipe"
        ~operation:"Process.Ipc_pipe.read" pipe.box
    in
    if len < 0 then
      Error
        (Error.make ~operation:"Process.Ipc_pipe.read"
           (Invalid_value { field = "len"; reason = "must be non-negative" }))
    else
      let rc, s = Ffi_bridge.ipc_pipe_read pipe.box len in
      let+ () = Error.check_c_rc ~operation:"abstract_http_ipc_read" rc in
      Bytes.of_string s

  (** Bracketed helper allocating an [Ipc_pipe.t], running [f], and closing
      unconditionally.
      @param f Computation receiving the open [Ipc_pipe.t].
      @return Result of [f] combined with cleanup via [Error.keep_first]. *)
  let with_pipe f = protect ~acquire:init ~release:close f
end

(** Spawned child worker process (`struct AbstractHttpProcess`). *)
module Child = struct
  (** Boxed child process handle wrapper. *)
  type t = {
    box : Ffi_bridge.process_box;  (** Underlying C process custom block. *)
  }

  (** Bundle returned by [spawn] containing the child handle and its two IPC
      communication pipes. *)
  type spawn_result = {
    process : t;  (** Child worker process handle. *)
    parent_to_child : Ipc_pipe.t;  (** Pipe written by parent, read by child. *)
    child_to_parent : Ipc_pipe.t;  (** Pipe written by child, read by parent. *)
  }

  (** Spawns a child worker process with parent/child IPC pipes.
      @param () Unit argument.
      @return [Ok spawn_result] or [Error err]. *)
  let spawn () =
    let dom = Ffi_bridge.current_domain_id () in
    let+ pbox, p2c_box, c2p_box =
      Ffi_bridge.unwrap_created ~operation:"Process.Child.spawn"
        (Ffi_bridge.process_spawn dom)
    in
    {
      process = { box = pbox };
      parent_to_child = Ipc_pipe.of_raw_box p2c_box;
      child_to_parent = Ipc_pipe.of_raw_box c2p_box;
    }

  (** Waits for [proc] to exit, frees its C handle, and returns its exit code.
      @param proc Open child process handle.
      @return [Ok exit_code] or [Error err]. *)
  let wait_and_free proc =
    let* () =
      Ffi_bridge.ensure_open ~resource:"Child"
        ~operation:"Process.Child.wait_and_free" proc.box
    in
    let rc, exit_code = Ffi_bridge.process_wait_and_free proc.box in
    let+ () =
      Error.check_c_rc ~operation:"abstract_http_process_wait_and_free" rc
    in
    exit_code

  (** Idempotently waits for and closes [proc] if not yet reaped.
      @param proc Child process handle to close.
      @return [Ok ()] or [Error err]. *)
  let close proc =
    Ffi_bridge.close_box ~operation:"Process.Child.close" proc.box

  (** Checks whether [proc] has already been reaped/closed.
      @param proc Child process handle to inspect.
      @return [true] when closed. *)
  let is_closed proc = Ffi_bridge.box_is_closed proc.box
end

(** Binary wire serialization & deserialization for [Request.t] and [Response.t]
    across IPC boundaries. *)
module Ipc_codec = struct
  (** Serializes [req] into a binary frame.
      @param req Open [Request.t] to serialize.
      @return [Ok frame_bytes] or [Error err]. *)
  let serialize_request req =
    let* rbox = Request.to_raw_box req in
    let rc, raw = Ffi_bridge.ipc_serialize_request rbox in
    let+ () =
      Error.check_c_rc ~operation:"abstract_http_ipc_serialize_request" rc
    in
    Bytes.of_string raw

  (** Deserializes [payload] into an open [req].
      @param payload Binary serialized request frame.
      @param req Destination open [Request.t].
      @return [Ok ()] or [Error err]. *)
  let deserialize_request payload req =
    let* rbox = Request.to_raw_box req in
    let raw = Payload.to_string payload in
    Error.check_c_rc ~operation:"abstract_http_ipc_deserialize_request"
      (Ffi_bridge.ipc_deserialize_request raw rbox)

  (** Serializes [res] into a binary frame.
      @param res Open [Response.t] to serialize.
      @return [Ok frame_bytes] or [Error err]. *)
  let serialize_response res =
    let* rbox = Response.to_raw_box res in
    let rc, raw = Ffi_bridge.ipc_serialize_response rbox in
    let+ () =
      Error.check_c_rc ~operation:"abstract_http_ipc_serialize_response" rc
    in
    Bytes.of_string raw

  (** Deserializes [payload] into an open [res].
      @param payload Binary serialized response frame.
      @param res Destination open [Response.t].
      @return [Ok ()] or [Error err]. *)
  let deserialize_response payload res =
    let* rbox = Response.to_raw_box res in
    let raw = Payload.to_string payload in
    Error.check_c_rc ~operation:"abstract_http_ipc_deserialize_response"
      (Ffi_bridge.ipc_deserialize_response raw rbox)
end
