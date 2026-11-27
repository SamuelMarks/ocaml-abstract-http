(** Multi-request batch container (`struct HttpMultiRequest`) and modality-aware
    concurrent dispatch (`http_client_send_multi`). *)

(** Abstract handle to a C [HttpMultiRequest] container. *)
type t

(** Allocates an empty [Multi.t] request batch container.
    @param () Unit argument.
    @return [Ok multi] or [Error Out_of_memory]. *)
val create : unit -> (t, Error.t) result

(** Idempotently closes and releases [multi].
    @param multi Multi-request handle to close.
    @return [Ok ()] or [Error err]. *)
val close : t -> (unit, Error.t) result

(** Checks whether [multi] has been closed.
    @param multi Multi-request handle to inspect.
    @return [true] when closed. *)
val is_closed : t -> bool

(** Bracketed helper allocating a [Multi.t], running [f], and closing
    unconditionally.
    @param f Computation receiving the open [Multi.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
val with_multi : (t -> ('a, Error.t) result) -> ('a, Error.t) result

(** Appends an open [Request.t] to [multi] (`http_multi_request_add`).
    @param req Open request handle to append.
    @param multi Target multi-request container.
    @return [Ok ()] or [Error err]. *)
val add : Request.t -> t -> (unit, Error.t) result

(** Queries the number of requests registered in [multi].
    @param multi Multi-request handle to inspect.
    @return [Ok count] or [Error Closed_handle]. *)
val count : t -> (int, Error.t) result

(** Dispatches a non-empty list of [Request.t] handles concurrently according
    to [client]'s configured [Types.Modality.t] (`http_client_send_multi`).
    @param on_progress Optional batch progress callback `(completed -> total -> (unit, Error.t) result)`.
    @param fail_fast Abort remaining requests when one fails (defaults to [false]).
    @param client Active [Client.t].
    @param requests Non-empty list of open [Request.t] handles.
    @return [Ok futures] (matching [requests] 1-to-1) or [Error err]. *)
val send_multi :
  ?on_progress:(int64 -> int64 -> (unit, Error.t) result) ->
  ?fail_fast:bool ->
  Client.t ->
  Request.t list ->
  (Future.t list, Error.t) result
