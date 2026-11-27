(** `c-multiplatform` (`CMP`) modality mapping, configuration injection, and
    strongly-typed UI progress/cancellation bindings wrapping
    [cmp_integration.h]. *)

(** `c-multiplatform` concurrency modality (`enum CmpModality`). *)
module Cmp_modality : sig
  (** CMP framework execution modality discriminant. *)
  type t =
    | Sync_single  (** `CMP_MODALITY_SYNC_SINGLE` (`0`). *)
    | Sync_multi  (** `CMP_MODALITY_SYNC_MULTI` (`1`). *)
    | Async_single  (** `CMP_MODALITY_ASYNC_SINGLE` (`2`). *)
    | Async_multi  (** `CMP_MODALITY_ASYNC_MULTI` (`3`). *)
    | Greenthreads  (** `CMP_MODALITY_GREENTHREADS` (`4`). *)
    | Multiprocess_actor  (** `CMP_MODALITY_MULTIPROCESS_ACTOR` (`5`). *)

  (** Encodes [m] into C `enum CmpModality`.
      @param m CMP modality variant.
      @return C integer discriminant (`0..5`). *)
  val to_c_int : t -> int

  (** Decodes a C `enum CmpModality` integer into [t].
      @param code C integer discriminant.
      @return [Ok modality] or [Error Invalid_value]. *)
  val of_c_int : int -> (t, Error.t) result

  (** Formats [m] as a lowercase identifier string.
      @param m CMP modality variant.
      @return Lowercase modality label. *)
  val to_string : t -> string

  (** Tests equality between two [Cmp_modality.t] values.
      @param a First CMP modality.
      @param b Second CMP modality.
      @return [true] when identical. *)
  val equal : t -> t -> bool

  (** Pretty-prints [m] onto [fmt].
      @param fmt Destination formatter.
      @param m CMP modality variant.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** Framework-level concurrency configuration (`struct CmpAppConfig`). *)
module App_config : sig
  (** CMP application modality and thread-pool sizing parameters. *)
  type t = {
    modality : Cmp_modality.t;  (** Selected CMP execution modality. *)
    min_threads : int;  (** Minimum worker threads (`>= 0`). *)
    max_threads : int;  (** Maximum worker threads (`>= 0`). *)
  }
end

(** Maps a [Cmp_modality.t] to its corresponding [Types.Modality.t]
    (`cmp_http_modality_adapter`).
    @param m Source CMP modality.
    @return [Ok exec_modality] or [Error err]. *)
val modality_adapter : Cmp_modality.t -> (Types.Modality.t, Error.t) result

(** Injects [App_config.t] modality and thread limits into an open [Config.t]
    (`cmp_http_inject_config`).
    @param app CMP application configuration.
    @param cfg Target open [Config.t] handle.
    @return [Ok ()] or [Error err]. *)
val inject_config : App_config.t -> Config.t -> (unit, Error.t) result

(** Strongly-typed UI progress and cooperative cancellation binding
    (`struct CmpProgressBinding`) backed by [Stdlib.Type.Id] witnesses. *)
module Progress_binding : sig
  (** Abstract handle to a C [CmpProgressBinding]. *)
  type t

  (** Allocates a [Progress_binding.t] storing [ui] and [ctx] in the
      [Stdlib.Type.Id] registry (zero [Obj.magic]).
      @param update_progress Optional direct UI component progress callback
      receiving `(ui, percentage_0_to_1)`.
      @param framework_hook Optional framework thread-dispatch hook receiving
      `(ctx, ui, percentage_0_to_1)`.
      @param ui Strongly-typed UI component value.
      @param ctx Strongly-typed framework context value.
      @param () Unit argument.
      @return [Ok binding] or [Error err]. *)
  val create :
    ?update_progress:('ui -> float -> (unit, Error.t) result) ->
    ?framework_hook:('ctx -> 'ui -> float -> (unit, Error.t) result) ->
    ui:'ui ->
    ctx:'ctx ->
    unit ->
    (t, Error.t) result

  (** Idempotently closes [b] and releases its registered UI/context slots.
      @param b Progress binding handle to close.
      @return [Ok ()] or [Error err]. *)
  val close : t -> (unit, Error.t) result

  (** Checks whether [b] has been closed.
      @param b Progress binding handle to inspect.
      @return [true] when closed. *)
  val is_closed : t -> bool

  (** Updates `cancel_requested` on [b].
      @param cancel [true] to request transfer abort, [false] to clear.
      @param b Target open [Progress_binding.t].
      @return [Ok ()] or [Error err]. *)
  val set_cancel : bool -> t -> (unit, Error.t) result

  (** Invokes `cmp_http_progress_adapter` directly for [current_bytes] /
      [total_bytes].
      @param current_bytes Bytes transferred so far (`>= 0L`).
      @param total_bytes Expected total bytes (`>= 0L`).
      @param b_opt Optional open [Progress_binding.t].
      @return [Ok ()] or [Error err] (e.g. [Canceled] when `cancel_requested`). *)
  val progress_adapter :
    current_bytes:int64 ->
    total_bytes:int64 ->
    t option ->
    (unit, Error.t) result

  (** Binds or detaches [b_opt] (`on_progress` + `cancel_token`) on [req]
      (`cmp_http_bind_request`).
      @param b_opt [Some binding] to attach (must outlive [req]), or [None] to
      detach.
      @param req Target open [Request.t].
      @return [Ok ()] or [Error err]. *)
  val bind_request : t option -> Request.t -> (unit, Error.t) result

  (** Bracketed helper creating a [Progress_binding.t], running [f], and closing
      unconditionally.
      @param update_progress Optional UI progress callback.
      @param framework_hook Optional framework dispatch callback.
      @param ui Strongly-typed UI component value.
      @param ctx Strongly-typed framework context value.
      @param f Computation receiving the open [Progress_binding.t].
      @return Result of [f] combined with cleanup via [Error.keep_first]. *)
  val with_binding :
    ?update_progress:('ui -> float -> (unit, Error.t) result) ->
    ?framework_hook:('ctx -> 'ui -> float -> (unit, Error.t) result) ->
    ui:'ui ->
    ctx:'ctx ->
    (t -> ('a, Error.t) result) ->
    ('a, Error.t) result
end
