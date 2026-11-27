(** `c-multiplatform` (`CMP`) modality mapping, configuration injection, and
    strongly-typed UI progress/cancellation bindings wrapping
    [cmp_integration.h]. *)

open Result_syntax

(** `c-multiplatform` concurrency modality (`enum CmpModality`). *)
module Cmp_modality = struct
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
  let to_c_int = function
    | Sync_single -> 0
    | Sync_multi -> 1
    | Async_single -> 2
    | Async_multi -> 3
    | Greenthreads -> 4
    | Multiprocess_actor -> 5

  (** Decodes a C `enum CmpModality` integer into [t].
      @param code C integer discriminant.
      @return [Ok modality] or [Error Invalid_value]. *)
  let of_c_int = function
    | 0 -> Ok Sync_single
    | 1 -> Ok Sync_multi
    | 2 -> Ok Async_single
    | 3 -> Ok Async_multi
    | 4 -> Ok Greenthreads
    | 5 -> Ok Multiprocess_actor
    | n ->
        Error
          (Error.make ~operation:"Cmp.Cmp_modality.of_c_int"
             (Invalid_value
                {
                  field = "cmp_modality";
                  reason = Printf.sprintf "unrecognized CMP modality %d" n;
                }))

  (** Formats [m] as a lowercase identifier string.
      @param m CMP modality variant.
      @return Lowercase modality label. *)
  let to_string = function
    | Sync_single -> "sync_single"
    | Sync_multi -> "sync_multi"
    | Async_single -> "async_single"
    | Async_multi -> "async_multi"
    | Greenthreads -> "greenthreads"
    | Multiprocess_actor -> "multiprocess_actor"

  (** Tests equality between two [Cmp_modality.t] values.
      @param a First CMP modality.
      @param b Second CMP modality.
      @return [true] when identical. *)
  let equal a b = Int.equal (to_c_int a) (to_c_int b)

  (** Pretty-prints [m] onto [fmt].
      @param fmt Destination formatter.
      @param m CMP modality variant.
      @return [()]. *)
  let pp fmt m = Format.pp_print_string fmt (to_string m)
end

(** Framework-level concurrency configuration (`struct CmpAppConfig`). *)
module App_config = struct
  (** CMP application modality and thread-pool sizing parameters. *)
  type t = {
    modality : Cmp_modality.t;  (** Selected CMP execution modality. *)
    min_threads : int;  (** Minimum worker threads (`>= 0`). *)
    max_threads : int;  (** Maximum worker threads (`>= 0`). *)
  }
end

(** Maps a [Cmp_modality.t] to its corresponding [Types.Modality.t].
    @param m Source CMP modality.
    @return [Ok exec_modality] or [Error err]. *)
let modality_adapter m =
  let rc, exec_int =
    Ffi_bridge.cmp_modality_adapter (Cmp_modality.to_c_int m)
  in
  let* () = Error.check_c_rc ~operation:"cmp_http_modality_adapter" rc in
  Types.Modality.of_c_int exec_int

(** Injects [App_config.t] modality and thread limits into an open [Config.t].
    @param app CMP application configuration.
    @param cfg Target open [Config.t] handle.
    @return [Ok ()] or [Error err]. *)
let inject_config (app : App_config.t) cfg =
  if app.min_threads < 0 || app.max_threads < 0 then
    Error
      (Error.make ~operation:"Cmp.inject_config"
         (Invalid_value
            {
              field = "threads";
              reason = "min_threads and max_threads must be non-negative";
            }))
  else
    let* cbox = Config.to_raw_box cfg in
    Error.check_c_rc ~operation:"cmp_http_inject_config"
      (Ffi_bridge.cmp_inject_config
         (Cmp_modality.to_c_int app.modality)
         app.min_threads app.max_threads cbox)

(** Strongly-typed UI progress and cooperative cancellation binding
    (`struct CmpProgressBinding`) backed by [Stdlib.Type.Id] witnesses. *)
module Progress_binding = struct
  (** Boxed CMP binding handle tracking its registered UI and context slots. *)
  type t = {
    box : Ffi_bridge.cmp_binding_box;  (** Underlying C CMP binding custom block. *)
    ui_slot : int;  (** Registry slot ID for UI component. *)
    ctx_slot : int;  (** Registry slot ID for framework context. *)
  }

  (** Allocates a [Progress_binding.t] storing [ui] and [ctx] in the
      [Stdlib.Type.Id] registry.
      @param update_progress Optional UI progress callback.
      @param framework_hook Optional framework dispatch callback.
      @param ui Strongly-typed UI component value.
      @param ctx Strongly-typed framework context value.
      @param () Unit argument.
      @return [Ok binding] or [Error err]. *)
  let create (type u c) ?update_progress ?framework_hook ~(ui : u) ~(ctx : c) ()
      : (t, Error.t) result =
    let ui_id : u Type.Id.t = Type.Id.make () in
    let ctx_id : c Type.Id.t = Type.Id.make () in
    let ui_slot = Ffi_bridge.Registry.alloc ui_id ui in
    let ctx_slot = Ffi_bridge.Registry.alloc ctx_id ctx in
    let dom = Ffi_bridge.current_domain_id () in
    let wire_upd =
      match update_progress with
      | None -> None
      | Some fn ->
          Some
            (fun uslot pct ->
              let res =
                let* u_opt =
                  Ffi_bridge.Registry.find ~resource:"Cmp.ui"
                    ~operation:"Cmp.update_progress" ui_id uslot
                in
                match u_opt with
                | None ->
                    Error
                      (Error.make ~operation:"Cmp.update_progress"
                         (Closed_handle { resource = "Progress_binding" }))
                | Some u_val -> fn u_val pct
              in
              Ffi_bridge.encode_cb_result (fun () -> 0) res)
    in
    let wire_fw =
      match framework_hook with
      | None -> None
      | Some fn ->
          Some
            (fun cslot uslot pct ->
              let res =
                let* c_opt =
                  Ffi_bridge.Registry.find ~resource:"Cmp.ctx"
                    ~operation:"Cmp.framework_hook" ctx_id cslot
                in
                let* u_opt =
                  Ffi_bridge.Registry.find ~resource:"Cmp.ui"
                    ~operation:"Cmp.framework_hook" ui_id uslot
                in
                match (c_opt, u_opt) with
                | Some c_val, Some u_val -> fn c_val u_val pct
                | _ ->
                    Error
                      (Error.make ~operation:"Cmp.framework_hook"
                         (Closed_handle { resource = "Progress_binding" }))
              in
              Ffi_bridge.encode_cb_result (fun () -> 0) res)
    in
    match
      Ffi_bridge.unwrap_created ~operation:"Cmp.Progress_binding.create"
        (Ffi_bridge.cmp_binding_create dom ui_slot ctx_slot wire_upd wire_fw)
    with
    | Error e ->
        Ffi_bridge.Registry.remove ui_slot;
        Ffi_bridge.Registry.remove ctx_slot;
        Error e
    | Ok box -> Ok { box; ui_slot; ctx_slot }

  (** Idempotently closes [b] and releases its registered UI/context slots.
      @param b Progress binding handle to close.
      @return [Ok ()] or [Error err]. *)
  let close b =
    Ffi_bridge.Registry.remove b.ui_slot;
    Ffi_bridge.Registry.remove b.ctx_slot;
    Ffi_bridge.close_box ~operation:"Cmp.Progress_binding.close" b.box

  (** Checks whether [b] has been closed.
      @param b Progress binding handle to inspect.
      @return [true] when closed. *)
  let is_closed b = Ffi_bridge.box_is_closed b.box

  (** Updates `cancel_requested` on [b].
      @param cancel [true] to request transfer abort, [false] to clear.
      @param b Target open [Progress_binding.t].
      @return [Ok ()] or [Error err]. *)
  let set_cancel cancel b =
    let* () =
      Ffi_bridge.ensure_open ~resource:"Progress_binding"
        ~operation:"Cmp.Progress_binding.set_cancel" b.box
    in
    Error.check_c_rc ~operation:"cah_ocaml_cmp_binding_set_cancel"
      (Ffi_bridge.cmp_binding_set_cancel b.box cancel)

  (** Invokes `cmp_http_progress_adapter` directly for [current_bytes] /
      [total_bytes].
      @param current_bytes Bytes transferred so far (`>= 0L`).
      @param total_bytes Expected total bytes (`>= 0L`).
      @param b_opt Optional open [Progress_binding.t].
      @return [Ok ()] or [Error err]. *)
  let progress_adapter ~current_bytes ~total_bytes b_opt =
    if current_bytes < 0L || total_bytes < 0L then
      Error
        (Error.make ~operation:"Cmp.Progress_binding.progress_adapter"
           (Invalid_value
              { field = "bytes"; reason = "byte counts must be non-negative" }))
    else
      let* raw_opt =
        match b_opt with
        | None -> Ok None
        | Some b ->
            let+ () =
              Ffi_bridge.ensure_open ~resource:"Progress_binding"
                ~operation:"Cmp.Progress_binding.progress_adapter" b.box
            in
            Some b.box
      in
      Error.check_c_rc ~operation:"cmp_http_progress_adapter"
        (Ffi_bridge.cmp_progress_adapter raw_opt current_bytes total_bytes)

  (** Binds or detaches [b_opt] (`on_progress` + `cancel_token`) on [req].
      @param b_opt [Some binding] to attach, or [None] to detach.
      @param req Target open [Request.t].
      @return [Ok ()] or [Error err]. *)
  let bind_request b_opt req =
    let* rbox = Request.to_raw_box req in
    let* raw_opt =
      match b_opt with
      | None -> Ok None
      | Some b ->
          let+ () =
            Ffi_bridge.ensure_open ~resource:"Progress_binding"
              ~operation:"Cmp.Progress_binding.bind_request" b.box
          in
          Some b.box
    in
    Error.check_c_rc ~operation:"cmp_http_bind_request"
      (Ffi_bridge.cmp_bind_request rbox raw_opt)

  (** Bracketed helper creating a [Progress_binding.t], running [f], and closing
      unconditionally.
      @param update_progress Optional UI progress callback.
      @param framework_hook Optional framework dispatch callback.
      @param ui Strongly-typed UI component value.
      @param ctx Strongly-typed framework context value.
      @param f Computation receiving the open [Progress_binding.t].
      @return Result of [f] combined with cleanup via [Error.keep_first]. *)
  let with_binding ?update_progress ?framework_hook ~ui ~ctx f =
    protect
      ~acquire:(fun () ->
        create ?update_progress ?framework_hook ~ui ~ctx ())
      ~release:close f
end
