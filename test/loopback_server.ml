(** Deterministic in-process loopback HTTP/1.1, Chunked, Redirect, Retry,
    Cookie, Multipart, OAuth 2.0, WebSocket, and SSE test server (`127.0.0.1:0`). *)

(** Starts C loopback server returning [(rc, ptr)].
    @param () Unit argument.
    @return [(rc, nativeint_ptr)]. *)
external raw_start : unit -> int * nativeint = "cah_test_loopback_start"

(** Queries bound TCP port of C loopback server.
    @param ptr Native server pointer.
    @return Port integer. *)
external raw_port : nativeint -> int = "cah_test_loopback_port"

(** Resets flaky route counter on C loopback server.
    @param ptr Native server pointer.
    @return [()]. *)
external raw_reset_flaky : nativeint -> unit = "cah_test_loopback_reset_flaky"

(** Stops and frees C loopback server.
    @param ptr Native server pointer.
    @return [()]. *)
external raw_stop : nativeint -> unit = "cah_test_loopback_stop"

(** Mutable loopback server wrapper ensuring idempotent [stop]. *)
type t = {
  mutable ptr : nativeint;  (** Native C pointer (`0n` once stopped). *)
  bound_port : int;  (** Cached ephemeral TCP port. *)
}

(** Starts a background loopback server bound to `127.0.0.1:0`.
    @param () Unit argument.
    @return [Ok server] or [Error err]. *)
let start () =
  let rc, ptr = raw_start () in
  if rc <> 0 || Nativeint.equal ptr 0n then
    Error
      (Ocaml_abstract_http.Error.make ~operation:"Loopback_server.start"
         Ocaml_abstract_http.Error.Io)
  else Ok { ptr; bound_port = raw_port ptr }

(** Stops [srv] idempotently and joins all background threads.
    @param srv Running loopback server handle.
    @return [()]. *)
let stop srv =
  let p = srv.ptr in
  if not (Nativeint.equal p 0n) then (
    srv.ptr <- 0n;
    raw_stop p)

(** Queries the bound TCP port (`1..65535`) of [srv].
    @param srv Running loopback server handle.
    @return TCP port integer. *)
let port srv = srv.bound_port

(** Builds an `http://127.0.0.1:<port><path>` URL targeting [srv].
    @param path Request path starting with `'/'`.
    @param srv Running loopback server handle.
    @return Full HTTP loopback URL. *)
let url path srv = Printf.sprintf "http://127.0.0.1:%d%s" srv.bound_port path

(** Builds a `ws://127.0.0.1:<port><path>` WebSocket URL targeting [srv].
    @param path WebSocket path starting with `'/'`.
    @param srv Running loopback server handle.
    @return Full WebSocket loopback URL. *)
let ws_url path srv = Printf.sprintf "ws://127.0.0.1:%d%s" srv.bound_port path

(** Resets the `/flaky/<fail_count>` attempt counter on [srv] to `0`.
    @param srv Running loopback server handle.
    @return [()]. *)
let reset_flaky srv =
  if not (Nativeint.equal srv.ptr 0n) then raw_reset_flaky srv.ptr

(** Bracketed helper starting a loopback server, running [f], and stopping
    unconditionally.
    @param f Test computation receiving the running [t].
    @return Result of [f]. *)
let with_server f =
  match start () with
  | Error e -> Error e
  | Ok srv ->
      let res =
        try f srv
        with exn ->
          stop srv;
          raise exn
      in
      stop srv;
      res
