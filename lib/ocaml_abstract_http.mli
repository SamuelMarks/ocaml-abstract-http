(** Idiomatic, strongly-typed OCaml 5.5 SDK over [c-abstract-http] covering
    HTTP/1.1–HTTP/3, mTLS/SPKI pinning, RFC 6265 cookies, RFC 7578 multipart,
    OAuth 2.0 (9 grants + PKCE + localhost intercept), RFC 6455 WebSockets,
    WHATWG Server-Sent Events, all 7 C execution modalities, multicore
    [Domains], algebraic [Effects], and object-oriented [Classes].

    Every fallible operation returns [('a, Error.t) result] over the single
    closed sum type {!Error.t} with zero exceptions raised across public
    boundaries and zero [Obj.magic]. *)

(** Unified closed error sum type (`27` variants across `9` categories). *)
module Error = Error

(** Monadic [let*]/[let+] result binding operators and [protect] bracket. *)
module Result_syntax = Result_syntax

(** Validated domain newtypes ([Port], [Timeout_ms], [Status_code],
    [Header_name], [Method], [Retry_policy], [Modality], [Http_version],
    [Tls_version]). *)
module Types = Types

(** Binary-safe payload slices over [string], [bytes], and C-layout [Bigstring]. *)
module Payload = Payload

(** Low-level C89 FFI custom-block handle primitives and lifecycle guards. *)
module Ffi_bridge = Ffi_bridge

(** Thread-safe heterogeneous value slot registry backed by [Stdlib.Type.Id]. *)
module Registry = Ffi_bridge.Registry

(** Validated RFC 9110 HTTP header collection (`struct HttpHeaders`). *)
module Headers = Headers

(** RFC 6265 cookie records and persistent cookie jar (`struct HttpCookieJar`). *)
module Cookie_jar = Cookie_jar

(** RFC 7578 `multipart/form-data` part builders and standalone part lists. *)
module Multipart = Multipart

(** Thread-safe cooperative cancellation token (`volatile int` C slot). *)
module Cancel_token = Cancel_token

(** Strongly-typed 30-field HTTP & TLS client configuration (`struct HttpConfig`). *)
module Config = Config

(** Outgoing HTTP request builder, streaming hooks, and cancellation attachment. *)
module Request = Request

(** Incoming HTTP response reader, file persistence, and immutable [snapshot]. *)
module Response = Response

(** Deferred asynchronous HTTP response handle (`struct HttpFuture`). *)
module Future = Future

(** Direct raw socket transport context and custom OCaml TLS session hooks. *)
module Raw_transport = Raw_transport

(** High-level HTTP client context, global init, and REST verb helpers. *)
module Client = Client

(** Batch multi-request builders and concurrent execution (`http_client_send_multi`). *)
module Multi = Multi

(** HTTP Bearer and Basic request authentication helpers. *)
module Auth = Auth

(** OAuth 2.0 grants, PKCE authorization URL builder, and localhost intercept. *)
module Oauth2 = Oauth2

(** RFC 6455 WebSocket upgrade, frame streaming, and async reactor integration. *)
module Ws = Ws

(** WHATWG Server-Sent Events parser and sync/async stream readers. *)
module Sse = Sse

(** Format-string-safe debug logging bridge (`c_abstract_http_log_debug`). *)
module Log = Log

(** Cross-platform asynchronous I/O event loop, timers, and external hooks. *)
module Event_loop = Event_loop

(** OS mutexes, condition variables, and worker thread pools. *)
module Thread_pool = Thread_pool

(** Strongly-typed OS thread-local storage backed by [Stdlib.Type.Id]. *)
module Tls = Tls

(** Stackful/pthread C coroutines and pluggable coroutine hooks. *)
module Coroutine = Coroutine

(** Strongly-typed Actor & Message Bus modality backed by [Stdlib.Type.Id]. *)
module Actor = Actor

(** Child worker processes, anonymous IPC pipes, and request/response IPC codecs. *)
module Process = Process

(** `c-multiplatform` (`CMP`) modality adapter, config injection, and UI bindings. *)
module Cmp = Cmp

(** OCaml 5.5 multicore [Domain] worker pools with domain-local [Client.t] handles. *)
module Domains = Domains

(** OCaml 5.5 algebraic [Effect.Deep] cooperative fiber scheduler on [Event_loop.t]. *)
module Effects = Effects

(** Strongly-typed object-oriented class layer (`closable`, `client_obj`, etc.). *)
module Classes = Classes
