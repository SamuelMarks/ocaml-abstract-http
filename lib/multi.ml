(** Implementation of [Multi] batch containers and [send_multi] dispatch. *)

open Result_syntax

(** Boxed C [HttpMultiRequest] paired with retained [Request.t] roots. *)
type t = {
  box : Ffi_bridge.multi_box;  (** Underlying C [HttpMultiRequest *] handle. *)
  mutable req_roots : Request.t list;  (** Prevents GC of added requests. *)
}

(** Allocates an empty [Multi.t] request batch container.
    @param () Unit argument.
    @return [Ok multi] or [Error Out_of_memory]. *)
let create () =
  let+ box =
    Ffi_bridge.unwrap_created ~operation:"Multi.create"
      (Ffi_bridge.multi_create (Ffi_bridge.current_domain_id ()))
  in
  { box; req_roots = [] }

(** Idempotently closes and releases [multi].
    @param multi Multi-request handle to close.
    @return [Ok ()] or [Error err]. *)
let close multi =
  ignore (Sys.opaque_identity multi.req_roots);
  multi.req_roots <- [];
  Ffi_bridge.close_box ~operation:"Multi.close" multi.box

(** Checks whether [multi] has been closed.
    @param multi Multi-request handle to inspect.
    @return [true] when closed. *)
let is_closed multi = Ffi_bridge.box_is_closed multi.box

(** Bracketed helper allocating a [Multi.t], running [f], and closing
    unconditionally.
    @param f Computation receiving the open [Multi.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
let with_multi f = Result_syntax.protect ~acquire:create ~release:close f

(** Appends an open [Request.t] to [multi].
    @param req Open request handle to append.
    @param multi Target multi-request container.
    @return [Ok ()] or [Error err]. *)
let add req multi =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Multi" ~operation:"Multi.add" multi.box
  in
  let* rbox = Request.to_raw_box req in
  let* () =
    Error.check_c_rc ~operation:"http_multi_request_add"
      (Ffi_bridge.multi_add multi.box rbox)
  in
  multi.req_roots <- req :: multi.req_roots;
  Ok ()

(** Queries the number of requests registered in [multi].
    @param multi Multi-request handle to inspect.
    @return [Ok count] or [Error Closed_handle]. *)
let count multi =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Multi" ~operation:"Multi.count" multi.box
  in
  let _rc, n = Ffi_bridge.multi_count multi.box in
  Ok n

(** Dispatches a non-empty list of [Request.t] handles concurrently via
    [http_client_send_multi].
    @param on_progress Optional batch progress callback.
    @param fail_fast Abort remaining requests when one fails (default [false]).
    @param client Active [Client.t].
    @param requests Non-empty list of open [Request.t] handles.
    @return [Ok futures] or [Error err]. *)
let send_multi ?on_progress ?(fail_fast = false) client requests =
  let* cbox = Client.to_raw_box client in
  let* () =
    Result_syntax.guard
      (not (List.is_empty requests))
      (fun () ->
        Error.make ~operation:"Multi.send_multi"
          (Error.Invalid_value
             { field = "requests"; reason = "request list must be non-empty" }))
  in
  let* req_boxes = Result_syntax.map_list Request.to_raw_box requests in
  let wrapped_prog =
    Option.map
      (fun fn cur tot ->
        Ffi_bridge.encode_cb_result (fun () -> 0) (fn cur tot))
      on_progress
  in
  let rc, payload_opt =
    Ffi_bridge.client_send_multi
      (Ffi_bridge.current_domain_id ())
      cbox (Array.of_list req_boxes) wrapped_prog fail_fast
  in
  match payload_opt with
  | None -> Error (Error.of_c_rc ~operation:"http_client_send_multi" rc)
  | Some (fut_arr, cb_err) -> (
      let futs = Array.to_list (Array.map Future.of_raw_box fut_arr) in
      match
        Ffi_bridge.check_rc_with_cb_error ~operation:"Multi.send_multi" rc
          cb_err
      with
      | Ok () -> Ok futs
      | Error e ->
          List.iter (fun f -> ignore (Future.close f)) futs;
          Error e)
