(** Deterministic in-process loopback HTTP/1.1, Chunked, Redirect, Retry,
    Cookie, Multipart, OAuth 2.0, WebSocket, and SSE test server (`127.0.0.1:0`). *)

(** Abstract handle to a running in-process loopback server. *)
type t

(** Starts a background loopback server bound to an ephemeral port on
    `127.0.0.1`.
    @param () Unit argument.
    @return [Ok server] or [Error err]. *)
val start : unit -> (t, Ocaml_abstract_http.Error.t) result

(** Stops [srv] idempotently and joins all background threads.
    @param srv Running loopback server handle.
    @return [()]. *)
val stop : t -> unit

(** Queries the bound TCP port (`1..65535`) of [srv].
    @param srv Running loopback server handle.
    @return TCP port integer. *)
val port : t -> int

(** Builds an `http://127.0.0.1:<port><path>` URL targeting [srv].
    @param path Request path starting with `'/'` (e.g. `"/echo"`).
    @param srv Running loopback server handle.
    @return Full HTTP loopback URL. *)
val url : string -> t -> string

(** Builds a `ws://127.0.0.1:<port><path>` WebSocket URL targeting [srv].
    @param path WebSocket path starting with `'/'` (e.g. `"/ws"`).
    @param srv Running loopback server handle.
    @return Full WebSocket loopback URL. *)
val ws_url : string -> t -> string

(** Resets the `/flaky/<fail_count>` attempt counter on [srv] to `0`.
    @param srv Running loopback server handle.
    @return [()]. *)
val reset_flaky : t -> unit

(** Bracketed helper starting a loopback server, running [f], and stopping the
    server unconditionally.
    @param f Test computation receiving the running [t].
    @return Result of [f]. *)
val with_server :
  (t -> ('a, Ocaml_abstract_http.Error.t) result) ->
  ('a, Ocaml_abstract_http.Error.t) result
