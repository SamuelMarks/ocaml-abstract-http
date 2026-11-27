(** Unified closed error algebra implementation for [Ocaml_abstract_http]. *)

(** High-level operational classification for [kind] variants. *)
type category =
  | Transport  (** Socket, DNS, I/O, or syscall transport failure. *)
  | Protocol  (** HTTP, WebSocket framing/handshake, SSE parse, or redirect protocol failure. *)
  | Tls_or_auth  (** TLS verification, permission, or access-control failure. *)
  | Timeout_err  (** Connect, read, write, or poll deadline expiration. *)
  | Memory  (** C heap or streaming buffer allocation exhaustion. *)
  | Validation  (** Invalid argument, bounds check, header token, or configuration error. *)
  | Lifecycle  (** Use-after-close, already-exists, or missing dynamic symbol error. *)
  | Concurrency  (** Callback failure, type-witness mismatch, or cross-domain violation. *)
  | Canceled_err  (** Explicit user or token cancellation. *)

(** Exhaustive closed sum type of all 19 C status codes and 8 typed OCaml FFI/SDK errors. *)
type kind =
  | Invalid_argument  (** Maps to [C_ABSTRACT_HTTP_ERR_INVAL] ([-1]). *)
  | Out_of_memory  (** Maps to [C_ABSTRACT_HTTP_ERR_NOMEM] ([-2]). *)
  | Io  (** Maps to [C_ABSTRACT_HTTP_ERR_IO] ([-3]). *)
  | Not_supported  (** Maps to [C_ABSTRACT_HTTP_ERR_NOTSUP] ([-4]). *)
  | Timeout  (** Maps to [C_ABSTRACT_HTTP_ERR_TIMEOUT] ([-5]). *)
  | Syscall  (** Maps to [C_ABSTRACT_HTTP_ERR_SYSCALL] ([-6]). *)
  | Ws_framing  (** Maps to [C_ABSTRACT_HTTP_ERR_WS_FRAMING] ([-1001]). *)
  | Ws_handshake  (** Maps to [C_ABSTRACT_HTTP_ERR_WS_HANDSHAKE] ([-1002]). *)
  | Sse_parse  (** Maps to [C_ABSTRACT_HTTP_ERR_SSE_PARSE] ([-1003]). *)
  | Sse_oom  (** Maps to [C_ABSTRACT_HTTP_ERR_SSE_OOM] ([-1004]). *)
  | Ws_closed  (** Maps to [C_ABSTRACT_HTTP_ERR_WS_CLOSED] ([-1005]). *)
  | Access_denied  (** Maps to [C_ABSTRACT_HTTP_ERR_ACCES] (host [EACCES]). *)
  | Already_exists  (** Maps to [C_ABSTRACT_HTTP_ERR_EXIST] (host [EEXIST]). *)
  | Redirect_loop  (** Maps to [C_ABSTRACT_HTTP_ERR_LOOP] (host [ELOOP]). *)
  | Message_too_large  (** Maps to [C_ABSTRACT_HTTP_ERR_MSGSIZE] ([90]). *)
  | Connection_refused  (** Maps to [C_ABSTRACT_HTTP_ERR_CONNREFUSED] (host [ECONNREFUSED]). *)
  | Host_unreachable  (** Maps to [C_ABSTRACT_HTTP_ERR_HOSTUNREACH] (host [EHOSTUNREACH]). *)
  | Canceled  (** Maps to [C_ABSTRACT_HTTP_ERR_CANCELED] (host [ECANCELED]). *)
  | Unknown_c_code of {
      code : int;  (** Unmapped non-zero C integer return code. *)
    }  (** Preserves an unrecognized non-zero C status code without loss. *)
  | Closed_handle of {
      resource : string;  (** Logical handle kind that was already closed. *)
    }  (** Operation attempted on an already-closed boxed handle. *)
  | Null_pointer of {
      parameter : string;  (** Name of the unexpectedly null C pointer. *)
    }  (** Null pointer encountered at an FFI boundary. *)
  | Invalid_value of {
      field : string;  (** Field or parameter name that failed validation. *)
      reason : string;  (** Human-readable explanation of the constraint violation. *)
    }  (** Domain newtype or configuration validation failure. *)
  | Buffer_bounds of {
      offset : int;  (** Requested slice byte offset. *)
      length : int;  (** Requested slice byte length. *)
      capacity : int;  (** Total backing buffer byte capacity. *)
    }  (** Out-of-bounds [bytes] or [Bigstring] slice specification. *)
  | Callback_failed of {
      callback : string;  (** Name of the OCaml callback hook that failed. *)
      detail : string;  (** Diagnostic message from [Error] or caught exception. *)
    }  (** User-supplied OCaml callback returned [Error] or raised an exception. *)
  | Type_witness_mismatch of {
      resource : string;  (** Typed registry name (e.g. ["Tls"] or ["Actor"]). *)
      slot_id : int;  (** Integer handle slot identifier. *)
    }  (** [Stdlib.Type.Id] witness check failed on a heterogeneous slot. *)
  | Domain_violation of {
      expected_domain : int;  (** Owning OCaml 5.5 [Domain.id] integer. *)
      actual_domain : int;  (** Calling OCaml 5.5 [Domain.id] integer. *)
    }  (** Domain-affine handle accessed from a non-owning domain. *)
  | Dynamic_symbol_missing of {
      library : string;  (** Shared library name or path. *)
      symbol : string;  (** Missing C symbol identifier. *)
    }  (** Optional dynamic symbol lookup failed. *)

(** Structured SDK error value carrying classification, operation name, and optional detail. *)
type t = {
  kind : kind;  (** Specific typed error discriminant. *)
  operation : string;  (** C or OCaml operation where the error originated. *)
  detail : string option;  (** Optional diagnostic context string. *)
}

(** Constructs a structured [Error.t].
    @param detail Optional human-readable diagnostic context.
    @param operation Name of the failing C or OCaml operation.
    @param kind Typed error discriminant.
    @return Constructed [t] record. *)
let make ?detail ~operation kind = { kind; operation; detail }

(** Translates a C status integer into a [kind] variant using host [Cah_raw] constants.
    @param rc Non-zero C integer status code.
    @return Corresponding [kind] variant. *)
let kind_of_c_rc (rc : int) : kind =
  let module E = Cah_raw.C_abstract_http_error in
  if rc = E.c_abstract_http_err_inval then Invalid_argument
  else if rc = E.c_abstract_http_err_nomem then Out_of_memory
  else if rc = E.c_abstract_http_err_io then Io
  else if rc = E.c_abstract_http_err_notsup then Not_supported
  else if rc = E.c_abstract_http_err_timeout then Timeout
  else if rc = E.c_abstract_http_err_syscall then Syscall
  else if rc = E.c_abstract_http_err_ws_framing then Ws_framing
  else if rc = E.c_abstract_http_err_ws_handshake then Ws_handshake
  else if rc = E.c_abstract_http_err_sse_parse then Sse_parse
  else if rc = E.c_abstract_http_err_sse_oom then Sse_oom
  else if rc = E.c_abstract_http_err_ws_closed then Ws_closed
  else if rc = E.c_abstract_http_err_acces then Access_denied
  else if rc = E.c_abstract_http_err_exist then Already_exists
  else if rc = E.c_abstract_http_err_loop then Redirect_loop
  else if rc = E.c_abstract_http_err_msgsize then Message_too_large
  else if rc = E.c_abstract_http_err_connrefused then Connection_refused
  else if rc = E.c_abstract_http_err_hostunreach then Host_unreachable
  else if rc = E.c_abstract_http_err_canceled then Canceled
  else Unknown_c_code { code = rc }

(** Translates a non-zero C [c_abstract_http_error_t] integer into [Error.t].
    @param detail Optional diagnostic context string.
    @param operation Name of the C function returning [rc].
    @param rc Non-zero C integer status code.
    @return Constructed [t] value mapped to the host OS [errno] table. *)
let of_c_rc ?detail ~operation rc = make ?detail ~operation (kind_of_c_rc rc)

(** Converts a C integer return code into [(unit, t) result] ([0] -> [Ok ()]).
    @param detail Optional diagnostic context string.
    @param operation Name of the C function returning [rc].
    @param rc Raw C integer status code ([0] indicates success).
    @return [Ok ()] when [rc = 0], or [Error err] otherwise. *)
let check_c_rc ?detail ~operation rc =
  if rc = 0 then Ok () else Error (of_c_rc ?detail ~operation rc)

(** Maps a [kind] back to its canonical non-zero C [c_abstract_http_error_t] integer.
    @param k Error kind to encode.
    @return Non-zero C status code. *)
let kind_to_c_rc (k : kind) : int =
  let module E = Cah_raw.C_abstract_http_error in
  match k with
  | Invalid_argument | Null_pointer _ | Invalid_value _ | Buffer_bounds _
  | Closed_handle _ ->
      E.c_abstract_http_err_inval
  | Out_of_memory -> E.c_abstract_http_err_nomem
  | Io -> E.c_abstract_http_err_io
  | Not_supported | Dynamic_symbol_missing _ -> E.c_abstract_http_err_notsup
  | Timeout -> E.c_abstract_http_err_timeout
  | Syscall -> E.c_abstract_http_err_syscall
  | Ws_framing -> E.c_abstract_http_err_ws_framing
  | Ws_handshake -> E.c_abstract_http_err_ws_handshake
  | Sse_parse -> E.c_abstract_http_err_sse_parse
  | Sse_oom -> E.c_abstract_http_err_sse_oom
  | Ws_closed -> E.c_abstract_http_err_ws_closed
  | Access_denied -> E.c_abstract_http_err_acces
  | Already_exists -> E.c_abstract_http_err_exist
  | Redirect_loop -> E.c_abstract_http_err_loop
  | Message_too_large -> E.c_abstract_http_err_msgsize
  | Connection_refused -> E.c_abstract_http_err_connrefused
  | Host_unreachable -> E.c_abstract_http_err_hostunreach
  | Canceled | Callback_failed _ | Type_witness_mismatch _ | Domain_violation _
    ->
      E.c_abstract_http_err_canceled
  | Unknown_c_code { code } ->
      if code = 0 then E.c_abstract_http_err_io else code

(** Maps an [Error.t] back to its canonical non-zero C [c_abstract_http_error_t] integer.
    @param err Error value to encode.
    @return Non-zero C status code suitable for returning from C callbacks. *)
let to_c_rc err = kind_to_c_rc err.kind

(** Classifies [err] into its high-level [category].
    @param err Error value to classify.
    @return High-level [category] variant. *)
let category err =
  match err.kind with
  | Io | Syscall | Connection_refused | Host_unreachable | Unknown_c_code _ ->
      Transport
  | Ws_framing | Ws_handshake | Ws_closed | Sse_parse | Redirect_loop
  | Message_too_large | Not_supported ->
      Protocol
  | Access_denied -> Tls_or_auth
  | Timeout -> Timeout_err
  | Out_of_memory | Sse_oom -> Memory
  | Invalid_argument | Null_pointer _ | Invalid_value _ | Buffer_bounds _ ->
      Validation
  | Closed_handle _ | Already_exists | Dynamic_symbol_missing _ -> Lifecycle
  | Callback_failed _ | Type_witness_mismatch _ | Domain_violation _ ->
      Concurrency
  | Canceled -> Canceled_err

(** Determines whether a failed operation is transiently retryable.
    @param err Error value to inspect.
    @return [true] for transient [Io], [Timeout], [Syscall], [Connection_refused], or [Host_unreachable] errors. *)
let is_retryable err =
  match err.kind with
  | Io | Timeout | Syscall | Connection_refused | Host_unreachable -> true
  | Invalid_argument | Out_of_memory | Not_supported | Ws_framing | Ws_handshake
  | Sse_parse | Sse_oom | Ws_closed | Access_denied | Already_exists
  | Redirect_loop | Message_too_large | Canceled | Unknown_c_code _
  | Closed_handle _ | Null_pointer _ | Invalid_value _ | Buffer_bounds _
  | Callback_failed _ | Type_witness_mismatch _ | Domain_violation _
  | Dynamic_symbol_missing _ ->
      false

(** Replaces [err.operation] while preserving [kind] and [detail].
    @param operation New operation label.
    @param err Existing error value.
    @return Updated [t] record. *)
let with_operation operation err = { err with operation }

(** Replaces [err.detail] with [Some detail].
    @param detail Diagnostic detail string to attach.
    @param err Existing error value.
    @return Updated [t] record. *)
let with_detail detail err = { err with detail = Some detail }

(** Combines a primary result with a cleanup result, preserving the primary failure if both fail.
    @param primary Primary operation result.
    @param cleanup Cleanup/release result executed unconditionally.
    @return [Ok v] only when both succeed, otherwise the first [Error] encountered. *)
let keep_first primary cleanup =
  match (primary, cleanup) with
  | Error e, _ -> Error e
  | Ok _, Error ce -> Error ce
  | Ok v, Ok () -> Ok v

(** Assigns a deterministic integer rank to a [category] variant.
    @param cat Category variant.
    @return Integer rank in [0..8]. *)
let category_rank cat =
  match cat with
  | Transport -> 0
  | Protocol -> 1
  | Tls_or_auth -> 2
  | Timeout_err -> 3
  | Memory -> 4
  | Validation -> 5
  | Lifecycle -> 6
  | Concurrency -> 7
  | Canceled_err -> 8

(** Tests equality between two [category] values.
    @param a First category.
    @param b Second category.
    @return [true] when [a] and [b] are identical. *)
let equal_category a b = Int.equal (category_rank a) (category_rank b)

(** Formats a [category] as a stable lowercase identifier string.
    @param cat Category value to format.
    @return Lowercase string label. *)
let category_to_string cat =
  match cat with
  | Transport -> "transport"
  | Protocol -> "protocol"
  | Tls_or_auth -> "tls_or_auth"
  | Timeout_err -> "timeout"
  | Memory -> "memory"
  | Validation -> "validation"
  | Lifecycle -> "lifecycle"
  | Concurrency -> "concurrency"
  | Canceled_err -> "canceled"

(** Formats a [kind] as a descriptive human-readable string.
    @param k Error kind to format.
    @return Human-readable kind summary. *)
let kind_to_string (k : kind) : string =
  match k with
  | Invalid_argument -> "invalid_argument"
  | Out_of_memory -> "out_of_memory"
  | Io -> "io_error"
  | Not_supported -> "not_supported"
  | Timeout -> "timeout"
  | Syscall -> "syscall_error"
  | Ws_framing -> "ws_framing_error"
  | Ws_handshake -> "ws_handshake_error"
  | Sse_parse -> "sse_parse_error"
  | Sse_oom -> "sse_out_of_memory"
  | Ws_closed -> "ws_closed"
  | Access_denied -> "access_denied"
  | Already_exists -> "already_exists"
  | Redirect_loop -> "redirect_loop"
  | Message_too_large -> "message_too_large"
  | Connection_refused -> "connection_refused"
  | Host_unreachable -> "host_unreachable"
  | Canceled -> "canceled"
  | Unknown_c_code { code } -> Printf.sprintf "unknown_c_code(%d)" code
  | Closed_handle { resource } -> Printf.sprintf "closed_handle(%s)" resource
  | Null_pointer { parameter } -> Printf.sprintf "null_pointer(%s)" parameter
  | Invalid_value { field; reason } ->
      Printf.sprintf "invalid_value(%s: %s)" field reason
  | Buffer_bounds { offset; length; capacity } ->
      Printf.sprintf "buffer_bounds(offset=%d, length=%d, capacity=%d)" offset
        length capacity
  | Callback_failed { callback; detail } ->
      Printf.sprintf "callback_failed(%s: %s)" callback detail
  | Type_witness_mismatch { resource; slot_id } ->
      Printf.sprintf "type_witness_mismatch(%s#%d)" resource slot_id
  | Domain_violation { expected_domain; actual_domain } ->
      Printf.sprintf "domain_violation(expected=%d, actual=%d)" expected_domain
        actual_domain
  | Dynamic_symbol_missing { library; symbol } ->
      Printf.sprintf "dynamic_symbol_missing(%s::%s)" library symbol

(** Tests structural equality between two [kind] values.
    @param a First error kind.
    @param b Second error kind.
    @return [true] when [a] and [b] carry identical variants and payloads. *)
let equal_kind a b = String.equal (kind_to_string a) (kind_to_string b)

(** Formats an [Error.t] into a complete diagnostic string.
    @param err Error value to format.
    @return Formatted diagnostic text including operation, kind, and optional detail. *)
let to_string err =
  let base =
    Printf.sprintf "[%s] %s: %s"
      (category_to_string (category err))
      err.operation (kind_to_string err.kind)
  in
  match err.detail with None -> base | Some d -> base ^ " (" ^ d ^ ")"

(** Total deterministic ordering over [Error.t] records.
    @param a First error record.
    @param b Second error record.
    @return Negative, zero, or positive ordering integer. *)
let compare a b =
  let c1 = String.compare (kind_to_string a.kind) (kind_to_string b.kind) in
  if c1 <> 0 then c1
  else
    let c2 = String.compare a.operation b.operation in
    if c2 <> 0 then c2 else Option.compare String.compare a.detail b.detail

(** Tests structural equality between two [Error.t] records.
    @param a First error record.
    @param b Second error record.
    @return [true] when [kind], [operation], and [detail] all match. *)
let equal a b = compare a b = 0

(** Pretty-prints an [Error.t] onto a [Format.formatter].
    @param fmt Destination formatter.
    @param err Error value to render.
    @return [()]. *)
let pp fmt err = Format.pp_print_string fmt (to_string err)
