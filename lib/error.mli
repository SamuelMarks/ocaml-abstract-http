(** Unified closed error algebra for [Ocaml_abstract_http] and [Ocaml_abstract_http_ctypes].

    Every fallible operation across the SDK returns [('a, Error.t) result] with zero
    exceptions raised across public boundaries. *)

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
val make : ?detail:string -> operation:string -> kind -> t

(** Translates a non-zero C [c_abstract_http_error_t] integer into [Error.t].
    @param detail Optional diagnostic context string.
    @param operation Name of the C function returning [rc].
    @param rc Non-zero C integer status code.
    @return Constructed [t] value mapped to the host OS [errno] table. *)
val of_c_rc : ?detail:string -> operation:string -> int -> t

(** Converts a C integer return code into [(unit, t) result] ([0] -> [Ok ()]).
    @param detail Optional diagnostic context string.
    @param operation Name of the C function returning [rc].
    @param rc Raw C integer status code ([0] indicates success).
    @return [Ok ()] when [rc = 0], or [Error err] otherwise. *)
val check_c_rc : ?detail:string -> operation:string -> int -> (unit, t) result

(** Maps an [Error.t] back to its canonical non-zero C [c_abstract_http_error_t] integer.
    @param err Error value to encode.
    @return Non-zero C status code suitable for returning from C callbacks. *)
val to_c_rc : t -> int

(** Classifies [err] into its high-level [category].
    @param err Error value to classify.
    @return High-level [category] variant. *)
val category : t -> category

(** Determines whether a failed operation is transiently retryable.
    @param err Error value to inspect.
    @return [true] for transient [Io], [Timeout], [Syscall], [Connection_refused], or [Host_unreachable] errors. *)
val is_retryable : t -> bool

(** Replaces [err.operation] while preserving [kind] and [detail].
    @param operation New operation label.
    @param err Existing error value.
    @return Updated [t] record. *)
val with_operation : string -> t -> t

(** Replaces [err.detail] with [Some detail].
    @param detail Diagnostic detail string to attach.
    @param err Existing error value.
    @return Updated [t] record. *)
val with_detail : string -> t -> t

(** Combines a primary result with a cleanup result, preserving the primary failure if both fail.
    @param primary Primary operation result.
    @param cleanup Cleanup/release result executed unconditionally.
    @return [Ok v] only when both succeed, otherwise the first [Error] encountered. *)
val keep_first : ('a, t) result -> (unit, t) result -> ('a, t) result

(** Tests equality between two [category] values.
    @param a First category.
    @param b Second category.
    @return [true] when [a] and [b] are identical. *)
val equal_category : category -> category -> bool

(** Tests structural equality between two [kind] values.
    @param a First error kind.
    @param b Second error kind.
    @return [true] when [a] and [b] carry identical variants and payloads. *)
val equal_kind : kind -> kind -> bool

(** Tests structural equality between two [Error.t] records.
    @param a First error record.
    @param b Second error record.
    @return [true] when [kind], [operation], and [detail] all match. *)
val equal : t -> t -> bool

(** Total deterministic ordering over [Error.t] records.
    @param a First error record.
    @param b Second error record.
    @return Negative, zero, or positive ordering integer. *)
val compare : t -> t -> int

(** Formats a [category] as a stable lowercase identifier string.
    @param cat Category value to format.
    @return Lowercase string label. *)
val category_to_string : category -> string

(** Formats a [kind] as a descriptive human-readable string.
    @param k Error kind to format.
    @return Human-readable kind summary. *)
val kind_to_string : kind -> string

(** Formats an [Error.t] into a complete diagnostic string.
    @param err Error value to format.
    @return Formatted diagnostic text including operation, kind, and optional detail. *)
val to_string : t -> string

(** Pretty-prints an [Error.t] onto a [Format.formatter].
    @param fmt Destination formatter.
    @param err Error value to render.
    @return [()]. *)
val pp : Format.formatter -> t -> unit
