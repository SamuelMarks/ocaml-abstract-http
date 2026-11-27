(** Implementation of [Future] over [struct HttpFuture]. *)

open Result_syntax

(** Non-blocking poll result for a deferred [Future.t]. *)
type poll_state =
  [ `Pending  (** Transfer is still in flight. *)
  | `Completed of Response.t  (** Transfer succeeded and yielded [Response.t]. *)
  ]

(** Boxed C [HttpFuture] handle. *)
type t = Ffi_bridge.future_box

(** Internal constructor wrapping an [Ffi_bridge.future_box].
    @param box Raw future custom-block handle.
    @return Wrapped [Future.t]. *)
let of_raw_box box = box

(** Allocates an unscheduled [Future.t] handle.
    @param () Unit argument.
    @return [Ok future] or [Error Out_of_memory]. *)
let create () =
  Ffi_bridge.unwrap_created ~operation:"Future.create"
    (Ffi_bridge.future_create (Ffi_bridge.current_domain_id ()))

(** Idempotently closes and releases [fut].
    @param fut Future handle to close.
    @return [Ok ()] or [Error err]. *)
let close fut = Ffi_bridge.close_box ~operation:"Future.close" fut

(** Checks whether [fut] has been closed.
    @param fut Future handle to inspect.
    @return [true] when closed. *)
let is_closed fut = Ffi_bridge.box_is_closed fut

(** Bracketed helper running [f] on [fut] and closing it unconditionally.
    @param fut Acquired future handle.
    @param f Computation using [fut].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
let with_future fut f =
  Result_syntax.protect ~acquire:(fun () -> Ok fut) ~release:close f

(** Queries whether [fut] has completed.
    @param fut Future handle to inspect.
    @return [Ok true] when ready, [Ok false] when pending, or [Error Closed_handle]. *)
let is_ready fut =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Future" ~operation:"Future.is_ready" fut
  in
  let _rc, ready = Ffi_bridge.future_is_ready fut in
  Ok ready

(** Extracts a completed response or error from a ready [fut].
    @param operation Calling function name.
    @param fut Ready open future handle.
    @return [Ok res] or [Error err]. *)
let extract_ready ~operation fut =
  let _rc, err_code = Ffi_bridge.future_error_code fut in
  let* () = Error.check_c_rc ~operation err_code in
  let _trc, res_opt =
    Ffi_bridge.future_take_response (Ffi_bridge.current_domain_id ()) fut
  in
  match res_opt with
  | Some rbox -> Ok (Response.of_raw_box rbox)
  | None ->
      Error
        (Error.make ~operation
           (Error.Null_pointer { parameter = "future->response" }))

(** Polls [fut] without blocking.
    @param fut Future handle to poll.
    @return [Ok `Pending], [Ok (`Completed res)], or [Error err]. *)
let poll fut =
  let* ready = is_ready fut in
  if not ready then Ok `Pending
  else
    let+ res = extract_ready ~operation:"Future.poll" fut in
    `Completed res

(** Blocks until [fut] completes and returns its owned [Response.t].
    @param fut Future handle to await.
    @return [Ok res] or [Error err]. *)
let await fut =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Future" ~operation:"Future.await" fut
  in
  let rc = Ffi_bridge.future_await fut in
  let* () = Error.check_c_rc ~operation:"http_future_await" rc in
  extract_ready ~operation:"Future.await" fut

(** Marks [fut] as canceled and wakes any waiting thread.
    @param fut Future handle to cancel.
    @return [Ok ()] or [Error err]. *)
let cancel fut =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Future" ~operation:"Future.cancel" fut
  in
  Error.check_c_rc ~operation:"http_future_cancel"
    (Ffi_bridge.future_cancel fut)
