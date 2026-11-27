(** Implementation of [Event_loop] over [struct ModalityEventLoop]. *)

open Result_syntax

(** Native OS I/O multiplexing backend (`enum HttpLoopBackend`). *)
module Backend = struct
  (** Supported event-loop multiplexing backends. *)
  type t =
    | Auto  (** `HTTP_LOOP_BACKEND_AUTO`. *)
    | Select  (** `HTTP_LOOP_BACKEND_SELECT`. *)
    | Epoll  (** `HTTP_LOOP_BACKEND_EPOLL`. *)
    | Kqueue  (** `HTTP_LOOP_BACKEND_KQUEUE`. *)
    | Iocp  (** `HTTP_LOOP_BACKEND_IOCP`. *)

  (** Encodes [b] into C `enum HttpLoopBackend`.
      @param b Backend variant.
      @return C integer discriminant. *)
  let to_c_int b =
    match b with
    | Auto -> Cah_raw.HttpLoopBackend.http_loop_backend_auto
    | Select -> Cah_raw.HttpLoopBackend.http_loop_backend_select
    | Epoll -> Cah_raw.HttpLoopBackend.http_loop_backend_epoll
    | Kqueue -> Cah_raw.HttpLoopBackend.http_loop_backend_kqueue
    | Iocp -> Cah_raw.HttpLoopBackend.http_loop_backend_iocp

  (** Decodes a C `enum HttpLoopBackend` integer into [t].
      @param code C integer discriminant.
      @return [Ok backend] or [Error Invalid_value]. *)
  let of_c_int code =
    if Int.equal code Cah_raw.HttpLoopBackend.http_loop_backend_auto then
      Ok Auto
    else if Int.equal code Cah_raw.HttpLoopBackend.http_loop_backend_select then
      Ok Select
    else if Int.equal code Cah_raw.HttpLoopBackend.http_loop_backend_epoll then
      Ok Epoll
    else if Int.equal code Cah_raw.HttpLoopBackend.http_loop_backend_kqueue then
      Ok Kqueue
    else if Int.equal code Cah_raw.HttpLoopBackend.http_loop_backend_iocp then
      Ok Iocp
    else
      Error
        (Error.make ~operation:"Event_loop.Backend.of_c_int"
           (Error.Invalid_value
              {
                field = "backend";
                reason = "unknown HttpLoopBackend " ^ Int.to_string code;
              }))

  (** Formats [b] as a lowercase string.
      @param b Backend variant.
      @return Lowercase identifier string. *)
  let to_string b =
    match b with
    | Auto -> "auto"
    | Select -> "select"
    | Epoll -> "epoll"
    | Kqueue -> "kqueue"
    | Iocp -> "iocp"

  (** Tests equality between two [Backend.t] values.
      @param a First backend.
      @param b Second backend.
      @return [true] when identical. *)
  let equal a b = Int.equal (to_c_int a) (to_c_int b)

  (** Pretty-prints [b] onto [fmt].
      @param fmt Destination formatter.
      @param b Backend variant.
      @return [()]. *)
  let pp fmt b = Format.pp_print_string fmt (to_string b)
end

(** Individual socket readiness flags (`enum HttpLoopEvent`). *)
module Event_flag = struct
  (** Socket readiness condition flag. *)
  type t =
    | Read  (** `HTTP_LOOP_READ` (`1`). *)
    | Write  (** `HTTP_LOOP_WRITE` (`2`). *)
    | Error_ev  (** `HTTP_LOOP_ERROR` (`4`). *)

  (** Encodes [f] as its single-bit C mask.
      @param f Event flag.
      @return Single-bit integer mask. *)
  let to_c_bit f =
    match f with
    | Read -> Cah_raw.HttpLoopEvent.http_loop_read
    | Write -> Cah_raw.HttpLoopEvent.http_loop_write
    | Error_ev -> Cah_raw.HttpLoopEvent.http_loop_error

  (** Formats [f] as a lowercase string.
      @param f Event flag.
      @return Lowercase flag label. *)
  let to_string f =
    match f with Read -> "read" | Write -> "write" | Error_ev -> "error"

  (** Tests equality between two [Event_flag.t] values.
      @param a First flag.
      @param b Second flag.
      @return [true] when identical. *)
  let equal a b = Int.equal (to_c_bit a) (to_c_bit b)

  (** Pretty-prints [f] onto [fmt].
      @param fmt Destination formatter.
      @param f Event flag.
      @return [()]. *)
  let pp fmt f = Format.pp_print_string fmt (to_string f)
end

(** Immutable bitmask set of [Event_flag.t] values. *)
module Event_mask = struct
  (** Validated C bitmask integer. *)
  type t = int

  (** Ordered list of all defined event flags. *)
  let all_flags = [ Event_flag.Read; Event_flag.Write; Event_flag.Error_ev ]

  (** Full bitmask of all known flags. *)
  let full_mask =
    Cah_raw.HttpLoopEvent.http_loop_read
    lor Cah_raw.HttpLoopEvent.http_loop_write
    lor Cah_raw.HttpLoopEvent.http_loop_error

  (** Empty zero event mask. *)
  let empty = 0

  (** Singleton event mask containing [f].
      @param f Event flag.
      @return Singleton [Event_mask.t]. *)
  let singleton f = Event_flag.to_c_bit f

  (** Combines a list of [Event_flag.t] flags into a mask.
      @param flags List of event flags.
      @return Combined [Event_mask.t]. *)
  let of_list flags =
    List.fold_left (fun acc f -> acc lor Event_flag.to_c_bit f) 0 flags

  (** Checks whether [f] is set in [m].
      @param f Event flag to test.
      @param m Event mask.
      @return [true] if set. *)
  let mem f m = m land Event_flag.to_c_bit f <> 0

  (** Expands [m] into an ordered list of active flags.
      @param m Event mask.
      @return Ordered list of active [Event_flag.t] variants. *)
  let to_list m = List.filter (fun f -> mem f m) all_flags

  (** Bitwise union of [a] and [b].
      @param a First mask.
      @param b Second mask.
      @return Combined mask. *)
  let union a b = a lor b

  (** Encodes [m] into its C `int` bitmask.
      @param m Event mask.
      @return C bitmask integer. *)
  let to_c_mask m = m

  (** Validates and decodes a C `events` bitmask into [t].
      @param mask Candidate C bitmask.
      @return [Ok event_mask] or [Error Invalid_value]. *)
  let of_c_mask mask =
    if mask >= 0 && mask land lnot full_mask = 0 then Ok mask
    else
      Error
        (Error.make ~operation:"Event_loop.Event_mask.of_c_mask"
           (Error.Invalid_value
              {
                field = "events";
                reason = "invalid HttpLoopEvent mask " ^ Int.to_string mask;
              }))

  (** Tests equality between two masks.
      @param a First mask.
      @param b Second mask.
      @return [true] when equal. *)
  let equal a b = Int.equal a b

  (** Pretty-prints [m] onto [fmt].
      @param fmt Destination formatter.
      @param m Event mask.
      @return [()]. *)
  let pp fmt m =
    let labels = List.map Event_flag.to_string (to_list m) in
    Format.fprintf fmt "[%s]" (String.concat "; " labels)
end

(** Strongly-typed timer handle identifier. *)
module Timer_id = struct
  (** Validated non-negative timer ID integer. *)
  type t = int

  (** Wraps an integer timer ID (`>= 0`).
      @param id Candidate timer integer.
      @return [Ok timer_id] when `id >= 0`, else [Error Invalid_value]. *)
  let of_int id =
    if id >= 0 then Ok id
    else
      Error
        (Error.make ~operation:"Event_loop.Timer_id.of_int"
           (Error.Invalid_value { field = "timer_id"; reason = "must be >= 0" }))

  (** Extracts the underlying integer timer ID.
      @param t Timer identifier.
      @return Integer timer ID. *)
  let to_int t = t

  (** Tests equality between two [Timer_id.t] values.
      @param a First timer ID.
      @param b Second timer ID.
      @return [true] when equal. *)
  let equal a b = Int.equal a b

  (** Total ordering over [Timer_id.t].
      @param a First timer ID.
      @param b Second timer ID.
      @return Ordering integer. *)
  let compare a b = Int.compare a b

  (** Pretty-prints [t] onto [fmt].
      @param fmt Destination formatter.
      @param t Timer identifier.
      @return [()]. *)
  let pp fmt t = Format.fprintf fmt "timer#%d" t
end

(** External reactor proxy callbacks (`struct HttpLoopHooks`). *)
module External_hooks = struct
  (** Callback table proxying event-loop operations to an external reactor. *)
  type t = {
    add_fd : int -> Event_mask.t -> (unit, Error.t) result;  (** Register FD readiness mask. *)
    mod_fd : int -> Event_mask.t -> (unit, Error.t) result;  (** Update FD readiness mask. *)
    remove_fd : int -> (unit, Error.t) result;  (** Unregister FD. *)
    add_timer : Types.Timeout_ms.t -> (Timer_id.t, Error.t) result;  (** Schedule timer returning ID. *)
    cancel_timer : Timer_id.t -> (unit, Error.t) result;  (** Cancel scheduled timer. *)
    wakeup : unit -> (unit, Error.t) result;  (** Wake external reactor thread. *)
  }
end

(** Boxed C [ModalityEventLoop] handle. *)
type t = Ffi_bridge.event_loop_box

(** Allocates an [Event_loop.t] using the host's optimal backend.
    @param () Unit argument.
    @return [Ok loop] or [Error err]. *)
let init () =
  Ffi_bridge.unwrap_created ~operation:"Event_loop.init"
    (Ffi_bridge.event_loop_create (Ffi_bridge.current_domain_id ()) (-1))

(** Allocates an [Event_loop.t] with an explicit [Backend.t].
    @param backend Requested I/O multiplexing backend.
    @return [Ok loop] or [Error Not_supported]. *)
let init_with_backend backend =
  Ffi_bridge.unwrap_created ~operation:"Event_loop.init_with_backend"
    (Ffi_bridge.event_loop_create
       (Ffi_bridge.current_domain_id ())
       (Backend.to_c_int backend))

(** Allocates an [Event_loop.t] proxying to [External_hooks.t].
    @param hooks External reactor callback record.
    @return [Ok loop] or [Error err]. *)
let init_external (hooks : External_hooks.t) =
  let w_add fd ev =
    Ffi_bridge.encode_cb_result
      (fun () -> 0)
      (let* m = Event_mask.of_c_mask ev in
       hooks.add_fd fd m)
  in
  let w_mod fd ev =
    Ffi_bridge.encode_cb_result
      (fun () -> 0)
      (let* m = Event_mask.of_c_mask ev in
       hooks.mod_fd fd m)
  in
  let w_rem fd =
    Ffi_bridge.encode_cb_result (fun () -> 0) (hooks.remove_fd fd)
  in
  let w_add_tm ms =
    Ffi_bridge.encode_cb_result Timer_id.to_int
      (let* tms = Types.Timeout_ms.of_int64 ms in
       hooks.add_timer tms)
  in
  let w_can_tm tid =
    Ffi_bridge.encode_cb_result
      (fun () -> 0)
      (let* t = Timer_id.of_int tid in
       hooks.cancel_timer t)
  in
  let w_wake () = Ffi_bridge.encode_cb_result (fun () -> 0) (hooks.wakeup ()) in
  Ffi_bridge.unwrap_created ~operation:"Event_loop.init_external"
    (Ffi_bridge.loop_create_external
       (Ffi_bridge.current_domain_id ())
       (w_add, w_mod, w_rem, w_add_tm, w_can_tm, w_wake))

(** Idempotently closes and releases [loop].
    @param loop Event loop handle to close.
    @return [Ok ()] or [Error err]. *)
let close loop = Ffi_bridge.close_box ~operation:"Event_loop.close" loop

(** Checks whether [loop] has been closed.
    @param loop Event loop handle to inspect.
    @return [true] when closed. *)
let is_closed loop = Ffi_bridge.box_is_closed loop

(** Bracketed helper allocating an [Event_loop.t], running [f], and closing
    unconditionally.
    @param f Computation receiving the open [Event_loop.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
let with_loop f = Result_syntax.protect ~acquire:init ~release:close f

(** Queries the active [Backend.t] of [loop].
    @param loop Event loop handle.
    @return [Ok backend] or [Error err]. *)
let get_backend loop =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Event_loop"
      ~operation:"Event_loop.get_backend" loop
  in
  let rc, b_int = Ffi_bridge.loop_get_backend loop in
  let* () = Error.check_c_rc ~operation:"http_loop_get_backend" rc in
  Backend.of_c_int b_int

(** Runs [loop] until idle or stopped.
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
let run loop =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Event_loop" ~operation:"Event_loop.run"
      loop
  in
  Error.check_c_rc ~operation:"http_loop_run" (Ffi_bridge.loop_run loop)

(** Executes a single non-blocking iteration of [loop].
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
let tick loop =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Event_loop" ~operation:"Event_loop.tick"
      loop
  in
  Error.check_c_rc ~operation:"http_loop_tick" (Ffi_bridge.loop_tick loop)

(** Signals [loop] to stop.
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
let stop loop =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Event_loop" ~operation:"Event_loop.stop"
      loop
  in
  Error.check_c_rc ~operation:"http_loop_stop" (Ffi_bridge.loop_stop loop)

(** Clears `stop_requested` on [loop] for reuse.
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
let test_unstop loop =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Event_loop"
      ~operation:"Event_loop.test_unstop" loop
  in
  Error.check_c_rc ~operation:"abstract_http_event_loop_test_unstop"
    (Ffi_bridge.loop_test_unstop loop)

(** Registers an integer file descriptor [fd] for polling on [loop].
    @param fd Non-negative file descriptor integer.
    @param events Readiness bitmask to watch.
    @param cb Callback `(fd -> triggered_mask -> (unit, Error.t) result)`.
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
let add_fd ~fd ~events cb loop =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Event_loop" ~operation:"Event_loop.add_fd"
      loop
  in
  let* () =
    Result_syntax.guard (fd >= 0) (fun () ->
        Error.make ~operation:"Event_loop.add_fd"
          (Error.Invalid_value { field = "fd"; reason = "must be >= 0" }))
  in
  let wrapped r_fd r_ev =
    Ffi_bridge.encode_cb_result
      (fun () -> 0)
      (let* m = Event_mask.of_c_mask r_ev in
       cb r_fd m)
  in
  Error.check_c_rc ~operation:"http_loop_add_fd"
    (Ffi_bridge.loop_add_fd loop fd (Event_mask.to_c_mask events) wrapped)

(** Registers an OCaml [Unix.file_descr] for polling on [loop].
    @param fd OCaml [Unix.file_descr] socket/pipe.
    @param events Readiness bitmask to watch.
    @param cb Callback receiving `(fd_int, triggered_mask)`.
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
let add_unix_fd ~fd ~events cb loop =
  add_fd ~fd:(Ffi_bridge.unix_fd_to_int fd) ~events cb loop

(** Updates watched [events] for [fd] on [loop].
    @param fd Registered file descriptor integer.
    @param events Updated readiness bitmask.
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
let mod_fd ~fd ~events loop =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Event_loop" ~operation:"Event_loop.mod_fd"
      loop
  in
  Error.check_c_rc ~operation:"http_loop_mod_fd"
    (Ffi_bridge.loop_mod_fd loop fd (Event_mask.to_c_mask events))

(** Removes [fd] from [loop].
    @param fd Registered file descriptor integer.
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
let remove_fd ~fd loop =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Event_loop"
      ~operation:"Event_loop.remove_fd" loop
  in
  Error.check_c_rc ~operation:"http_loop_remove_fd"
    (Ffi_bridge.loop_remove_fd loop fd)

(** Schedules a one-shot timer on [loop].
    @param timeout Milliseconds until expiration.
    @param cb Callback `(Timer_id.t -> (unit, Error.t) result)`.
    @param loop Event loop handle.
    @return [Ok timer_id] or [Error err]. *)
let add_timer ~timeout cb loop =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Event_loop"
      ~operation:"Event_loop.add_timer" loop
  in
  let wrapped raw_tid =
    Ffi_bridge.encode_cb_result
      (fun () -> 0)
      (let* tid = Timer_id.of_int raw_tid in
       cb tid)
  in
  let rc, tid_int =
    Ffi_bridge.loop_add_timer loop (Types.Timeout_ms.to_int64 timeout) wrapped
  in
  let* () = Error.check_c_rc ~operation:"http_loop_add_timer" rc in
  Timer_id.of_int tid_int

(** Cancels [timer_id] on [loop].
    @param timer_id Scheduled timer identifier.
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
let cancel_timer timer_id loop =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Event_loop"
      ~operation:"Event_loop.cancel_timer" loop
  in
  Error.check_c_rc ~operation:"http_loop_cancel_timer"
    (Ffi_bridge.loop_cancel_timer loop (Timer_id.to_int timer_id))

(** Wakes [loop] from another OS thread or domain.
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
let wakeup loop =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Event_loop"
      ~operation:"Event_loop.wakeup" loop
  in
  Error.check_c_rc ~operation:"http_loop_wakeup" (Ffi_bridge.loop_wakeup loop)

(** Queries the current monotonic/wall timestamp in milliseconds.
    @param () Unit argument.
    @return [Ok timestamp_ms] or [Error err]. *)
let current_time_ms () =
  let rc, ms = Ffi_bridge.loop_current_time_ms () in
  let+ () = Error.check_c_rc ~operation:"c_abstract_http_get_time_ms" rc in
  ms

(** Internal accessor returning the underlying [Ffi_bridge.event_loop_box].
    @param loop Event loop handle.
    @return [Ok loop_box] or [Error Closed_handle]. *)
let to_raw_box loop =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Event_loop"
      ~operation:"Event_loop.to_raw_box" loop
  in
  Ok loop
