(** Platform-agnostic asynchronous I/O event loop, min-heap timers, and
    external reactor hooks wrapping [struct ModalityEventLoop]. *)

(** Native OS I/O multiplexing backend (`enum HttpLoopBackend`). *)
module Backend : sig
  (** Supported event-loop multiplexing backends. *)
  type t =
    | Auto  (** `HTTP_LOOP_BACKEND_AUTO` — pick optimal host backend. *)
    | Select  (** `HTTP_LOOP_BACKEND_SELECT` — portable `select()`. *)
    | Epoll  (** `HTTP_LOOP_BACKEND_EPOLL` — Linux `epoll`. *)
    | Kqueue  (** `HTTP_LOOP_BACKEND_KQUEUE` — macOS/BSD `kqueue`. *)
    | Iocp  (** `HTTP_LOOP_BACKEND_IOCP` — Windows `WSAPoll`/IOCP. *)

  (** Encodes [b] into C `enum HttpLoopBackend`.
      @param b Backend variant.
      @return C integer discriminant. *)
  val to_c_int : t -> int

  (** Decodes a C `enum HttpLoopBackend` integer into [t].
      @param code C integer discriminant.
      @return [Ok backend] or [Error Invalid_value]. *)
  val of_c_int : int -> (t, Error.t) result

  (** Formats [b] as a lowercase string.
      @param b Backend variant.
      @return Lowercase identifier string. *)
  val to_string : t -> string

  (** Tests equality between two [Backend.t] values.
      @param a First backend.
      @param b Second backend.
      @return [true] when identical. *)
  val equal : t -> t -> bool

  (** Pretty-prints [b] onto [fmt].
      @param fmt Destination formatter.
      @param b Backend variant.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** Individual socket readiness flags (`enum HttpLoopEvent`). *)
module Event_flag : sig
  (** Socket readiness condition flag. *)
  type t =
    | Read  (** `HTTP_LOOP_READ` (`1`). *)
    | Write  (** `HTTP_LOOP_WRITE` (`2`). *)
    | Error_ev  (** `HTTP_LOOP_ERROR` (`4`). *)

  (** Encodes [f] as its single-bit C mask.
      @param f Event flag.
      @return Single-bit integer mask. *)
  val to_c_bit : t -> int

  (** Formats [f] as a lowercase string.
      @param f Event flag.
      @return Lowercase flag label. *)
  val to_string : t -> string

  (** Tests equality between two [Event_flag.t] values.
      @param a First flag.
      @param b Second flag.
      @return [true] when identical. *)
  val equal : t -> t -> bool

  (** Pretty-prints [f] onto [fmt].
      @param fmt Destination formatter.
      @param f Event flag.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** Immutable bitmask set of [Event_flag.t] values. *)
module Event_mask : sig
  (** Abstract bitmask of [Event_flag.t] flags. *)
  type t

  (** Empty zero event mask. *)
  val empty : t

  (** Singleton event mask containing [f].
      @param f Event flag.
      @return Singleton [Event_mask.t]. *)
  val singleton : Event_flag.t -> t

  (** Combines a list of [Event_flag.t] flags into a mask.
      @param flags List of event flags.
      @return Combined [Event_mask.t]. *)
  val of_list : Event_flag.t list -> t

  (** Expands [m] into an ordered list of active flags.
      @param m Event mask.
      @return Ordered list of active [Event_flag.t] variants. *)
  val to_list : t -> Event_flag.t list

  (** Checks whether [f] is set in [m].
      @param f Event flag to test.
      @param m Event mask.
      @return [true] if set. *)
  val mem : Event_flag.t -> t -> bool

  (** Bitwise union of [a] and [b].
      @param a First mask.
      @param b Second mask.
      @return Combined mask. *)
  val union : t -> t -> t

  (** Encodes [m] into its C `int` bitmask.
      @param m Event mask.
      @return C bitmask integer. *)
  val to_c_mask : t -> int

  (** Validates and decodes a C `events` bitmask into [t].
      @param mask Candidate C bitmask.
      @return [Ok event_mask] or [Error Invalid_value]. *)
  val of_c_mask : int -> (t, Error.t) result

  (** Tests equality between two masks.
      @param a First mask.
      @param b Second mask.
      @return [true] when equal. *)
  val equal : t -> t -> bool

  (** Pretty-prints [m] onto [fmt].
      @param fmt Destination formatter.
      @param m Event mask.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** Strongly-typed timer handle identifier (`http_loop_add_timer`). *)
module Timer_id : sig
  (** Abstract timer identifier. *)
  type t

  (** Wraps an integer timer ID (`>= 0`).
      @param id Candidate timer integer.
      @return [Ok timer_id] when `id >= 0`, else [Error Invalid_value]. *)
  val of_int : int -> (t, Error.t) result

  (** Extracts the underlying integer timer ID.
      @param t Timer identifier.
      @return Integer timer ID. *)
  val to_int : t -> int

  (** Tests equality between two [Timer_id.t] values.
      @param a First timer ID.
      @param b Second timer ID.
      @return [true] when equal. *)
  val equal : t -> t -> bool

  (** Total ordering over [Timer_id.t].
      @param a First timer ID.
      @param b Second timer ID.
      @return Ordering integer. *)
  val compare : t -> t -> int

  (** Pretty-prints [t] onto [fmt].
      @param fmt Destination formatter.
      @param t Timer identifier.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** External reactor proxy callbacks (`struct HttpLoopHooks`). *)
module External_hooks : sig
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

(** Abstract handle to a C [ModalityEventLoop]. *)
type t

(** Allocates an [Event_loop.t] using the host's optimal backend (`http_loop_init`).
    @param () Unit argument.
    @return [Ok loop] or [Error err]. *)
val init : unit -> (t, Error.t) result

(** Allocates an [Event_loop.t] with an explicit [Backend.t]
    (`http_loop_init_with_backend`).
    @param backend Requested I/O multiplexing backend.
    @return [Ok loop] or [Error Not_supported]. *)
val init_with_backend : Backend.t -> (t, Error.t) result

(** Allocates an [Event_loop.t] proxying to [External_hooks.t]
    (`http_loop_init_external`).
    @param hooks External reactor callback record.
    @return [Ok loop] or [Error err]. *)
val init_external : External_hooks.t -> (t, Error.t) result

(** Idempotently closes and releases [loop].
    @param loop Event loop handle to close.
    @return [Ok ()] or [Error err]. *)
val close : t -> (unit, Error.t) result

(** Checks whether [loop] has been closed.
    @param loop Event loop handle to inspect.
    @return [true] when closed. *)
val is_closed : t -> bool

(** Bracketed helper allocating an [Event_loop.t], running [f], and closing
    unconditionally.
    @param f Computation receiving the open [Event_loop.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
val with_loop : (t -> ('a, Error.t) result) -> ('a, Error.t) result

(** Queries the active [Backend.t] of [loop] (`http_loop_get_backend`).
    @param loop Event loop handle.
    @return [Ok backend] or [Error err]. *)
val get_backend : t -> (Backend.t, Error.t) result

(** Runs [loop] (releasing the OCaml 5.5 runtime lock) until idle or stopped.
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
val run : t -> (unit, Error.t) result

(** Executes a single non-blocking iteration of [loop] (`http_loop_tick`).
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
val tick : t -> (unit, Error.t) result

(** Signals [loop] to stop (`http_loop_stop`).
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
val stop : t -> (unit, Error.t) result

(** Clears `stop_requested` on [loop] for reuse (`abstract_http_event_loop_test_unstop`).
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
val test_unstop : t -> (unit, Error.t) result

(** Registers an integer file descriptor [fd] for polling on [loop].
    @param fd Non-negative file descriptor integer.
    @param events Readiness bitmask to watch.
    @param cb Callback `(fd -> triggered_mask -> (unit, Error.t) result)`.
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
val add_fd :
  fd:int ->
  events:Event_mask.t ->
  (int -> Event_mask.t -> (unit, Error.t) result) ->
  t ->
  (unit, Error.t) result

(** Registers an OCaml [Unix.file_descr] for polling on [loop].
    @param fd OCaml [Unix.file_descr] socket/pipe.
    @param events Readiness bitmask to watch.
    @param cb Callback receiving `(fd_int, triggered_mask)`.
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
val add_unix_fd :
  fd:Unix.file_descr ->
  events:Event_mask.t ->
  (int -> Event_mask.t -> (unit, Error.t) result) ->
  t ->
  (unit, Error.t) result

(** Updates watched [events] for [fd] on [loop] (`http_loop_mod_fd`).
    @param fd Registered file descriptor integer.
    @param events Updated readiness bitmask.
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
val mod_fd : fd:int -> events:Event_mask.t -> t -> (unit, Error.t) result

(** Removes [fd] from [loop] (`http_loop_remove_fd`).
    @param fd Registered file descriptor integer.
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
val remove_fd : fd:int -> t -> (unit, Error.t) result

(** Schedules a one-shot timer on [loop] (`http_loop_add_timer`).
    @param timeout Milliseconds until expiration.
    @param cb Callback `(Timer_id.t -> (unit, Error.t) result)`.
    @param loop Event loop handle.
    @return [Ok timer_id] or [Error err]. *)
val add_timer :
  timeout:Types.Timeout_ms.t ->
  (Timer_id.t -> (unit, Error.t) result) ->
  t ->
  (Timer_id.t, Error.t) result

(** Cancels [timer_id] on [loop] (`http_loop_cancel_timer`).
    @param timer_id Scheduled timer identifier.
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
val cancel_timer : Timer_id.t -> t -> (unit, Error.t) result

(** Wakes [loop] from another OS thread or domain (`http_loop_wakeup`).
    @param loop Event loop handle.
    @return [Ok ()] or [Error err]. *)
val wakeup : t -> (unit, Error.t) result

(** Queries the current monotonic/wall timestamp in milliseconds
    (`c_abstract_http_get_time_ms`).
    @param () Unit argument.
    @return [Ok timestamp_ms] or [Error err]. *)
val current_time_ms : unit -> (int64, Error.t) result

(** Internal accessor returning the underlying [Ffi_bridge.event_loop_box].
    @param loop Event loop handle.
    @return [Ok loop_box] or [Error Closed_handle]. *)
val to_raw_box : t -> (Ffi_bridge.event_loop_box, Error.t) result
