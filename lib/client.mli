(** High-level HTTP/1.1–HTTP/3 client context (`struct HttpClient`), global
    transport bootstrap, and ergonomic REST verb helpers. *)

(** Reference-counted mutex-protected wrapper around [transport_global_init].
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
val global_init : unit -> (unit, Error.t) result

(** Reference-counted mutex-protected wrapper around [transport_global_cleanup].
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
val global_cleanup : unit -> (unit, Error.t) result

(** Bracketed helper initializing global transport state for the duration of [f].
    @param f Computation executed with global transport initialized.
    @return Result of [f] combined with [global_cleanup] via [Error.keep_first]. *)
val with_global : (unit -> ('a, Error.t) result) -> ('a, Error.t) result

(** Abstract domain-affine handle to a C [HttpClient] + OS transport backend. *)
type t

(** Allocates and initializes an [HttpClient] with active backend transport.
    @param base_url Optional base URL resolved against relative request paths.
    @param config Optional [Config.spec] (defaults to [Config.default]).
    @param () Unit argument.
    @return [Ok client] or [Error err]. *)
val create : ?base_url:string -> ?config:Config.spec -> unit -> (t, Error.t) result

(** Idempotently cleans up active transport resources and closes [cli].
    @param cli Client handle to close.
    @return [Ok ()] or [Error err]. *)
val close : t -> (unit, Error.t) result

(** Checks whether [cli] has been closed.
    @param cli Client handle to inspect.
    @return [true] when closed. *)
val is_closed : t -> bool

(** Bracketed helper creating a [Client.t], running [f], and closing
    unconditionally.
    @param base_url Optional base URL.
    @param config Optional [Config.spec].
    @param f Computation receiving the open [Client.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
val with_client :
  ?base_url:string ->
  ?config:Config.spec ->
  (t -> ('a, Error.t) result) ->
  ('a, Error.t) result

(** Reads the optional [base_url] configured on [cli].
    @param cli Client handle to inspect.
    @return [Ok (Some base_url)], [Ok None], or [Error err]. *)
val base_url : t -> (string option, Error.t) result

(** Updates or clears [base_url] on [cli].
    @param base_url_opt New optional base URL (`None` clears).
    @param cli Target client handle.
    @return [Ok ()] or [Error err]. *)
val set_base_url : string option -> t -> (unit, Error.t) result

(** Attaches or detaches an asynchronous [Event_loop.t] on [cli] (`client->loop`).
    @param loop_opt Optional event loop handle (`None` detaches).
    @param cli Target client handle.
    @return [Ok ()] or [Error err]. *)
val attach_loop : Event_loop.t option -> t -> (unit, Error.t) result

(** Selects between modern `NSURLSession` and legacy `CFStream` on macOS Apple
    transports (returns [Error Not_supported] on non-Apple backends or when
    `CFStream` is omitted by the deployment target).
    @param enabled [true] for `NSURLSession`, [false] for `CFStream`.
    @param cli Target client handle.
    @return [Ok ()] or [Error err]. *)
val set_apple_use_nsurlsession : bool -> t -> (unit, Error.t) result

(** Executes [req] through the unified middleware pipeline (URL resolution,
    cookie jar injection/extraction, multipart flattening, retries) with the
    OCaml 5.5 runtime lock released.
    @param req Configured [Request.t] to execute.
    @param cli Active [Client.t] (must be called on its owning OCaml 5.5 domain).
    @return [Ok response] or [Error err]. *)
val send : Request.t -> t -> (Response.t, Error.t) result

(** Executes [req] on [cli], materializes an immutable [Response.snapshot], and
    closes the underlying C [Response.t] immediately.
    @param req Configured [Request.t] to execute.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
val send_snapshot : Request.t -> t -> (Response.snapshot, Error.t) result

(** Performs an HTTP `GET` and returns an immutable [Response.snapshot].
    @param headers Optional request headers.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
val get :
  ?headers:(Types.Header_name.t * string) list ->
  ?cancel_token:Cancel_token.t ->
  string ->
  t ->
  (Response.snapshot, Error.t) result

(** Performs an HTTP `POST` and returns an immutable [Response.snapshot].
    @param headers Optional request headers.
    @param body Optional binary payload (defaults to [Payload.empty]).
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
val post :
  ?headers:(Types.Header_name.t * string) list ->
  ?body:Payload.t ->
  ?cancel_token:Cancel_token.t ->
  string ->
  t ->
  (Response.snapshot, Error.t) result

(** Performs an HTTP `PUT` and returns an immutable [Response.snapshot].
    @param headers Optional request headers.
    @param body Optional binary payload.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
val put :
  ?headers:(Types.Header_name.t * string) list ->
  ?body:Payload.t ->
  ?cancel_token:Cancel_token.t ->
  string ->
  t ->
  (Response.snapshot, Error.t) result

(** Performs an HTTP `DELETE` and returns an immutable [Response.snapshot].
    @param headers Optional request headers.
    @param body Optional binary payload.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
val delete :
  ?headers:(Types.Header_name.t * string) list ->
  ?body:Payload.t ->
  ?cancel_token:Cancel_token.t ->
  string ->
  t ->
  (Response.snapshot, Error.t) result

(** Performs an HTTP `PATCH` and returns an immutable [Response.snapshot].
    @param headers Optional request headers.
    @param body Optional binary payload.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
val patch :
  ?headers:(Types.Header_name.t * string) list ->
  ?body:Payload.t ->
  ?cancel_token:Cancel_token.t ->
  string ->
  t ->
  (Response.snapshot, Error.t) result

(** Performs an HTTP `HEAD` and returns an immutable [Response.snapshot].
    @param headers Optional request headers.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
val head :
  ?headers:(Types.Header_name.t * string) list ->
  ?cancel_token:Cancel_token.t ->
  string ->
  t ->
  (Response.snapshot, Error.t) result

(** Performs an HTTP `OPTIONS` and returns an immutable [Response.snapshot].
    @param headers Optional request headers.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
val options :
  ?headers:(Types.Header_name.t * string) list ->
  ?cancel_token:Cancel_token.t ->
  string ->
  t ->
  (Response.snapshot, Error.t) result

(** Performs an HTTP `TRACE` and returns an immutable [Response.snapshot].
    @param headers Optional request headers.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
val trace :
  ?headers:(Types.Header_name.t * string) list ->
  ?cancel_token:Cancel_token.t ->
  string ->
  t ->
  (Response.snapshot, Error.t) result

(** Performs an HTTP `QUERY` (IETF SAFE-QUERY) and returns an immutable
    [Response.snapshot].
    @param headers Optional request headers.
    @param body Optional binary query payload.
    @param cancel_token Optional cooperative cancellation token.
    @param url Absolute or relative target URL.
    @param cli Active [Client.t].
    @return [Ok snapshot] or [Error err]. *)
val query :
  ?headers:(Types.Header_name.t * string) list ->
  ?body:Payload.t ->
  ?cancel_token:Cancel_token.t ->
  string ->
  t ->
  (Response.snapshot, Error.t) result

(** Internal domain-checked accessor returning the underlying
    [Ffi_bridge.client_box].
    @param cli Client handle.
    @return [Ok client_box] or [Error] if closed or accessed from another domain. *)
val to_raw_box : t -> (Ffi_bridge.client_box, Error.t) result
