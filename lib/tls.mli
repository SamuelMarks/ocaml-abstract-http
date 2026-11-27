(** Strongly-typed OS thread-local storage (`c_abstract_http_tls.h`) backed by
    [Stdlib.Type.Id] witnesses with zero [Obj.magic]. *)

(** Abstract strongly-typed thread-local storage key for values of type ['a]. *)
type 'a key

(** Allocates a new OS thread-local storage key (`abstract_http_tls_key_create`).
    @param destructor Optional destructor invoked with the stored ['a] value when
    a non-main OS thread exits with a non-empty slot.
    @param () Unit argument.
    @return [Ok key] or [Error err]. *)
val key_create : ?destructor:('a -> unit) -> unit -> ('a key, Error.t) result

(** Idempotently deletes and closes [k] (`abstract_http_tls_key_delete`).
    @param k TLS key handle to delete.
    @return [Ok ()] or [Error err]. *)
val key_delete : 'a key -> (unit, Error.t) result

(** Checks whether [k] has been deleted/closed.
    @param k TLS key handle to inspect.
    @return [true] when closed. *)
val is_closed : 'a key -> bool

(** Stores [value] in the calling OS thread's slot for [k]
    (`abstract_http_tls_set`), releasing any previously stored slot on this
    thread.
    @param k Target open ['a key].
    @param value Value of type ['a] to associate with the calling thread.
    @return [Ok ()] or [Error err]. *)
val set : 'a key -> 'a -> (unit, Error.t) result

(** Clears the calling OS thread's slot for [k] (`abstract_http_tls_set(NULL)`).
    @param k Target open ['a key].
    @return [Ok ()] or [Error err]. *)
val clear : 'a key -> (unit, Error.t) result

(** Retrieves the calling OS thread's value for [k] (`abstract_http_tls_get`),
    proving type equality via [Stdlib.Type.Id.provably_equal].
    @param k Target open ['a key].
    @return [Ok (Some v)] when set, [Ok None] when unset, or
    [Error Type_witness_mismatch] on witness mismatch. *)
val get : 'a key -> ('a option, Error.t) result

(** Bracketed helper creating a ['a key], running [f], and deleting [k]
    unconditionally.
    @param destructor Optional per-thread exit destructor.
    @param f Computation receiving the open ['a key].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
val with_key :
  ?destructor:('a -> unit) ->
  ('a key -> ('b, Error.t) result) ->
  ('b, Error.t) result

(** Diagnostic test helper binding a raw [Ffi_bridge.Registry] integer [slot_id]
    directly onto [k] so test suites can verify [Type_witness_mismatch] handling.
    @param slot_id Raw registry slot identifier (`>= 0`).
    @param k Target open ['a key].
    @return [Ok ()] or [Error err]. *)
val test_bind_raw_slot : int -> 'a key -> (unit, Error.t) result
