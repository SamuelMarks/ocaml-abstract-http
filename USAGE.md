# `ocaml-abstract-http` — Comprehensive Usage Guide & Cookbook

> Complete, strongly-typed, zero-`unwrap` developer manual for `Ocaml_abstract_http` (`ocaml-abstract-http`), `Cah_raw` (`ocaml-abstract-http.raw`), and `Ocaml_abstract_http_ctypes` (`ocaml-abstract-http-ctypes`) on **OCaml 5.5+**.

---

## Table of Contents

1. [Project Setup & Dune Configuration](#1-project-setup--dune-configuration)
2. [Core Idioms: `Error.t`, `Result_syntax`, and Resource Lifecycle](#2-core-idioms-errort-result_syntax-and-resource-lifecycle)
3. [Validated Domain Newtypes & Binary-Safe Payloads (`Types` & `Payload`)](#3-validated-domain-newtypes--binary-safe-payloads-types--payload)
4. [Synchronous HTTP Client & REST Verb Helpers (`Client`, `Request`, `Response`)](#4-synchronous-http-client--rest-verb-helpers-client-request-response)
5. [Client Configuration: Timeouts, mTLS, SPKI Pinning, Proxies & Retries (`Config`)](#5-client-configuration-timeouts-mtls-spki-pinning-proxies--retries-config)
6. [Headers, RFC 6265 Cookie Jars & RFC 7578 Multipart Uploads](#6-headers-rfc-6265-cookie-jars--rfc-7578-multipart-uploads)
7. [Streaming Transfers, Progress Callbacks & Cooperative Cancellation](#7-streaming-transfers-progress-callbacks--cooperative-cancellation)
8. [Authentication & Complete OAuth 2.0 Suite (`Auth` & `Oauth2`)](#8-authentication--complete-oauth-20-suite-auth--oauth2)
9. [RFC 6455 WebSockets (`Ws`)](#9-rfc-6455-websockets-ws)
10. [WHATWG Server-Sent Events (`Sse`)](#10-whatwg-server-sent-events-sse)
11. [Batch Multi-Requests & Deferred Futures (`Multi` & `Future`)](#11-batch-multi-requests--deferred-futures-multi--future)
12. [Raw Socket Transport & Pluggable `Stdlib.Type.Id` TLS Engines (`Raw_transport`)](#12-raw-socket-transport--pluggable-stdlibtypeid-tls-engines-raw_transport)
13. [OCaml 5.5 Multicore Parallelism (`Domains`)](#13-ocaml-55-multicore-parallelism-domains)
14. [OCaml 5.5 Algebraic Effects Fiber Scheduler (`Effects`)](#14-ocaml-55-algebraic-effects-fiber-scheduler-effects)
15. [Native C Execution Modalities (`Event_loop`, `Thread_pool`, `Tls`, `Coroutine`, `Actor`, `Process`, `Cmp`)](#15-native-c-execution-modalities-event_loop-thread_pool-tls-coroutine-actor-process-cmp)
16. [Object-Oriented Class Layer (`Classes`)](#16-object-oriented-class-layer-classes)
17. [Debug Logging, Raw FFI & Optional `Ctypes` Bindings](#17-debug-logging-raw-ffi--optional-ctypes-bindings)
18. [Troubleshooting & Error Reference](#18-troubleshooting--error-reference)

---

## 1. Project Setup & Dune Configuration

### Standard Zero-Dependency SDK (`ocaml-abstract-http`)

Add `ocaml-abstract-http` to your `dune` stanza. Native executables (`ocamlopt`) statically link `libc_abstract_http_bundle.a` and the host OS frameworks automatically via `c_library_flags.sexp`:

```lisp
(executable
 (name my_service)
 (public_name my-service)
 (libraries ocaml-abstract-http))
```

### Optional `Ctypes` / `Ctypes.Foreign` Subpackage (`ocaml-abstract-http-ctypes`)

When you need direct `Ctypes.structure` field access or dynamic symbol inspection alongside the high-level SDK:

```lisp
(executable
 (name raw_probe)
 (libraries ocaml-abstract-http ocaml-abstract-http-ctypes ctypes ctypes.foreign))
```

> **Note on Bytecode & `Ctypes.Foreign` Shared Library Paths:**
> Native binaries (`dune exec ./my_service.exe`) are statically linked and need no extra environment variables. When running bytecode tests (`ocamlc`) or `Ocaml_abstract_http_ctypes` (`Dl.dlopen`) inside a local checkout prior to `opam install`, include `build-dune-c/src` in `DYLD_LIBRARY_PATH` (macOS) or `LD_LIBRARY_PATH` (Linux/BSD), exactly as `make test` does.

---

## 2. Core Idioms: `Error.t`, `Result_syntax`, and Resource Lifecycle

### Monadic Result Binding (`Result_syntax`)

Every fallible API across `Ocaml_abstract_http` returns `('a, Error.t) result` with zero exceptions raised across public boundaries. Open `Ocaml_abstract_http` and `Result_syntax` to compose operations cleanly without `Result.get_ok` or `Option.get`:

```ocaml
open Ocaml_abstract_http
open Result_syntax

(* Available operators and combinators in Result_syntax:
   - ( let* ) : ('a, Error.t) result -> ('a -> ('b, Error.t) result) -> ('b, Error.t) result
   - ( let+ ) : ('a, Error.t) result -> ('a -> 'b) -> ('b, Error.t) result
   - ( and+ ) : ('a, Error.t) result -> ('b, Error.t) result -> ('a * 'b, Error.t) result
   - return   : 'a -> ('a, Error.t) result
   - fail     : Error.t -> ('a, Error.t) result
   - guard    : bool -> (unit -> Error.t) -> (unit, Error.t) result
   - map_list / iter_list / fold_list / filter_map_list
   - protect  : acquire:(unit -> ('r, Error.t) result)
             -> release:('r -> (unit, Error.t) result)
             -> ('r -> ('a, Error.t) result)
             -> ('a, Error.t) result *)

let parse_endpoint_pair (raw_port : int) (raw_timeout_ms : int) :
    (Types.Port.t * Types.Timeout_ms.t, Error.t) result =
  let+ port = Types.Port.of_int raw_port
  and+ timeout = Types.Timeout_ms.of_int raw_timeout_ms in
  (port, timeout)
```

### Inspecting, Classifying & Retrying `Error.t`

`Error.t` pairs a closed 27-variant `Error.kind` sum type with the originating `operation : string` and optional `detail : string option`:

```ocaml
open Ocaml_abstract_http

let describe_failure (err : Error.t) : string =
  let retry_tag =
    if Error.is_retryable err then "retryable" else "permanent"
  in
  match Error.category err with
  | Error.Timeout_err ->
      Format.asprintf "[%s timeout] %a" retry_tag Error.pp err
  | Error.Transport ->
      Format.asprintf "[%s transport] %a" retry_tag Error.pp err
  | Error.Tls_or_auth ->
      Format.asprintf "[auth/tls rejected] %a" Error.pp err
  | Error.Validation ->
      Format.asprintf "[invalid input] %a" Error.pp err
  | Error.Canceled_err ->
      Format.asprintf "[canceled] %a" Error.pp err
  | Error.Protocol | Error.Memory | Error.Lifecycle | Error.Concurrency ->
      Error.to_string err
```

### Deterministic Resource Brackets (`with_*` vs. `close`)

All C-backed handles (`Client.t`, `Request.t`, `Response.t`, `Headers.t`, `Cookie_jar.t`, `Config.t`, `Future.t`, `Multi.t`, `Cancel_token.t`, `Event_loop.t`, `Thread_pool.Pool.t`, `Tls.key`, `Coroutine.t`, `Actor.Message_bus.t`, `Process.Ipc_pipe.t`, `Cmp.Progress_binding.t`) have:
1. **Scoped `with_*` brackets** (built on `Result_syntax.protect` + `Error.keep_first`) that deterministically release OS sockets, threads, and generational callback roots as soon as the scope exits while preserving any primary `Error.t`.
2. **Idempotent `close` functions** (`close h` returns `Ok ()` even if called multiple times; using a closed handle returns `Error (Closed_handle { resource })` rather than crashing).
3. **GC Finalizers** as a leak-prevention safety net if a handle becomes unreachable before `close`.

Always prefer `Client.with_global` at application startup/scope and `with_*` brackets for deterministic cleanup.

---

## 3. Validated Domain Newtypes & Binary-Safe Payloads (`Types` & `Payload`)

### Validated Ports, Timeouts, Status Codes, Header Names & Bitmask Sets

Raw integers and unvalidated header keys cannot be passed accidentally; smart constructors validate invariants up front:

```ocaml
open Ocaml_abstract_http
open Result_syntax

let build_validated_primitives () =
  (* 1. Explicit TCP/UDP ports (1..65535) or OS-assigned ephemeral port 0 *)
  let* https_port = Types.Port.of_int 8443 in
  let ephemeral_port = Types.Port.ephemeral in

  (* 2. Non-negative millisecond durations (0ms = transport default) *)
  let* connect_to = Types.Timeout_ms.of_int 2_500 in
  let* overall_to = Types.Timeout_ms.of_int64 15_000L in

  (* 3. RFC 9110 Section 5.1 tchar-validated header field names (rejects CR/LF/NUL/spaces) *)
  let* trace_hdr = Types.Header_name.of_string "X-Trace-Id" in

  (* 4. Validated HTTP status codes (100..599) and RFC 9110 classification *)
  let* created = Types.Status_code.of_int 201 in
  let is_2xx = Types.Status_code.is_success created in

  (* 5. Immutable HTTP & TLS protocol bitmask sets *)
  let http_versions =
    Types.Http_version.Set.of_list
      [ Types.Http_version.Http_2; Types.Http_version.Http_3 ]
  in
  let tls_versions = Types.Tls_version.Set.modern in
  return
    ( https_port,
      ephemeral_port,
      connect_to,
      overall_to,
      trace_hdr,
      is_2xx,
      http_versions,
      tls_versions )
```

### Zero-Truncation Binary Payloads (`Payload` & `Payload.Bigstring`)

`Payload.t` preserves embedded `\x00` bytes across `string`, mutable `bytes` slices, and C-layout `Bigarray.Array1` `Bigstring` buffers:

```ocaml
open Ocaml_abstract_http
open Result_syntax

let prepare_binary_payloads () :
    (Payload.t * Payload.t * Payload.t, Error.t) result =
  (* 1. Binary OCaml string containing embedded NUL bytes *)
  let p_str = Payload.of_string "\x00\x01\x02protobuf-frame\x00\xff" in

  (* 2. Bounds-checked slice into a mutable bytes buffer *)
  let raw_bytes = Bytes.of_string "HEADER:PAYLOAD_BYTES:TRAILER" in
  let* p_bytes = Payload.of_bytes ~offset:7 ~length:13 raw_bytes in

  (* 3. Zero-copy C-layout Bigstring sub-slice *)
  let* big = Payload.Bigstring.create 64 in
  let* () = Payload.Bigstring.set big 0 '\xca' in
  let* () = Payload.Bigstring.set big 1 '\xfe' in
  let* p_big = Payload.of_bigstring ~offset:0 ~length:2 big in

  return (p_str, p_bytes, p_big)
```

---

## 4. Synchronous HTTP Client & REST Verb Helpers (`Client`, `Request`, `Response`)

### Ergonomic REST Verb Helpers (`Response.snapshot`)

`Client.get`, `post`, `put`, `delete`, `patch`, `head`, `options`, `trace`, and `query` execute a request (releasing the OCaml 5.5 runtime lock during network I/O), materialize an immutable `Response.snapshot`, and immediately free the underlying C `HttpResponse`:

```ocaml
open Ocaml_abstract_http
open Result_syntax

let create_item_and_verify (api_base : string) :
    (Response.snapshot * Response.snapshot, Error.t) result =
  let* content_type = Types.Header_name.of_string "Content-Type" in
  Client.with_global (fun () ->
      Client.with_client ~base_url:api_base (fun cli ->
          let payload = Payload.of_string {|{"name":"widget","qty":3}|} in
          let* created =
            Client.post
              ~headers:[ (content_type, "application/json") ]
              ~body:payload "/items" cli
          in
          let* fetched = Client.get "/items/widget" cli in
          (* IETF SAFE-QUERY verb carrying a structured query body *)
          let* _queried =
            Client.query
              ~headers:[ (content_type, "application/json") ]
              ~body:(Payload.of_string {|{"filter":"active"}|})
              "/items" cli
          in
          return (created, fetched)))
```

### Fine-Grained `Request.t` & Streaming Disk Persistence (`Response.save_to_file`)

When downloading large artifacts directly to disk or inspecting individual headers before copying the body into OCaml memory, use `Client.send` + `Response.with_response`:

```ocaml
open Ocaml_abstract_http
open Result_syntax

let download_release_archive ~url ~dest_path : (int, Error.t) result =
  let* etag_hdr = Types.Header_name.of_string "ETag" in
  Client.with_global (fun () ->
      Client.with_client (fun cli ->
          Request.with_request ~method_:Types.Method.Get url (fun req ->
              let* resp = Client.send req cli in
              Response.with_response resp (fun r ->
                  let* ok = Response.is_success r in
                  let* () =
                    guard ok (fun () ->
                        Error.make ~operation:"download_release_archive"
                          Error.Io)
                  in
                  let* _etag_opt = Response.header etag_hdr r in
                  let* len = Response.body_length r in
                  (* Writes directly from C buffer to disk with OCaml lock released *)
                  let* () = Response.save_to_file dest_path r in
                  return len))))
```

---

## 5. Client Configuration: Timeouts, mTLS, SPKI Pinning, Proxies & Retries (`Config`)

`Config.spec` models all 30 fields of `struct HttpConfig` as a pure, immutable OCaml record with functional builders:

```ocaml
open Ocaml_abstract_http
open Result_syntax

let build_hardened_mtls_config (jar : Cookie_jar.t) :
    (Config.spec, Error.t) result =
  let* total_to = Types.Timeout_ms.of_int 30_000 in
  let* conn_to = Types.Timeout_ms.of_int 5_000 in
  let* rw_to = Types.Timeout_ms.of_int 10_000 in
  let* idle_to = Types.Timeout_ms.of_int 60_000 in
  let spec =
    {
      (Config.default
      |> Config.with_timeouts ~connect:conn_to ~read:rw_to ~write:rw_to total_to
      |> Config.with_tls ~verify_peer:true ~verify_host:true
           ~ca_path:"/etc/ssl/certs/ca-certificates.crt"
           ~client_cert_path:"/etc/certs/service.crt"
           ~client_key_path:"/etc/certs/service.key"
           ~cert_pin_sha256:
             "sha256//YhKJKSzoTt2b5FP18fvpHo7fJYqQCjAa3HWY3tvRMwE="
           ~tls_versions:Types.Tls_version.Set.modern
      |> Config.with_retries ~count:3 ~policy:Types.Retry_policy.Exponential)
      with
      follow_redirects = true;
      user_agent = Some "my-ocaml5-service/1.0";
      cookie_jar = Some jar;
      versions =
        Types.Http_version.Set.of_list
          [ Types.Http_version.Http_2; Types.Http_version.Http_3 ];
      http3_fallback = true;
      keep_alive_enabled = true;
      keep_alive_idle = idle_to;
      max_idle_conns = 32;
    }
  in
  (* Optionally materialize & round-trip verify against C struct HttpConfig *)
  Config.with_config spec (fun c_cfg -> Config.to_spec c_cfg)
```

On macOS/Apple targets, you can also toggle between `NSURLSession` (default) and legacy `CFStream` (when supported by deployment target) via `Client.set_apple_use_nsurlsession true client`.

---

## 6. Headers, RFC 6265 Cookie Jars & RFC 7578 Multipart Uploads

### Standalone `Headers.t` Collections

```ocaml
open Ocaml_abstract_http
open Result_syntax

let inspect_headers () : ((string * string) list, Error.t) result =
  let* hdrs =
    Headers.of_list
      [ ("Accept", "application/json"); ("Cache-Control", "no-cache") ]
  in
  Result_syntax.protect
    ~acquire:(fun () -> Ok hdrs)
    ~release:Headers.close
    (fun h ->
      let* accept_key = Types.Header_name.of_string "accept" in
      (* Case-insensitive lookup per RFC 9110 *)
      let* _accept_val = Headers.get_required accept_key h in
      Headers.to_list h)
```

### RFC 6265 Persistent `Cookie_jar.t`

```ocaml
open Ocaml_abstract_http
open Result_syntax

let manage_session_cookies () :
    (string option * Cookie_jar.Cookie.t list, Error.t) result =
  Cookie_jar.with_jar (fun jar ->
      let* () =
        Cookie_jar.parse_set_cookie
          "sid=xyz987; Domain=example.com; Path=/app; Secure; HttpOnly; SameSite=Strict"
          jar
      in
      let* () = Cookie_jar.set "theme" "dark" jar in
      (* Filter outgoing Cookie header by Domain, Path, and Secure scheme *)
      let* hdr_opt =
        Cookie_jar.build_header ~request_url:"https://example.com/app/dashboard"
          jar
      in
      let* all_cookies = Cookie_jar.cookies jar in
      return (hdr_opt, all_cookies))
```

### RFC 7578 `multipart/form-data` Uploads (`Multipart` & `Request`)

```ocaml
open Ocaml_abstract_http
open Result_syntax

let upload_multipart_document (cli : Client.t) (url : string) :
    (Response.snapshot, Error.t) result =
  let* checksum_hdr = Types.Header_name.of_string "X-Part-SHA256" in
  Request.with_request ~method_:Types.Method.Post url (fun req ->
      let meta_part =
        Multipart.Part_spec.text ~content_type:"application/json"
          ~name:"metadata" {|{"title":"Q4 Report"}|}
      in
      let pdf_part =
        Multipart.Part_spec.file ~content_type:"application/pdf"
          ~headers:[ (checksum_hdr, "e3b0c44298fc1c149afbf4c8996fb924") ]
          ~name:"attachment" ~filename:"report.pdf"
          (Payload.of_string "%PDF-1.7\x00binary-stream")
      in
      let* () = Request.add_part meta_part req in
      let* () = Request.add_part pdf_part req in
      let* () = Request.flatten_parts req in
      Client.send_snapshot req cli)
```

---

## 7. Streaming Transfers, Progress Callbacks & Cooperative Cancellation

### Streaming Download Chunks, Streaming Upload Chunks & Progress

Callbacks return `('a, Error.t) result`. Returning `Error err` immediately aborts the C transfer cleanly and surfaces `Error (Callback_failed { callback; detail })`:

```ocaml
open Ocaml_abstract_http
open Result_syntax

let stream_upload_and_download (cli : Client.t) (url : string) :
    (int * int64, Error.t) result =
  let source = "streaming request payload body" in
  let src_len = String.length source in
  let upload_pos = ref 0 in
  let downloaded_bytes = ref 0 in
  let last_progress = ref 0L in

  Request.with_request ~method_:Types.Method.Post url (fun req ->
      (* 1. Streaming request-body producer *)
      let* () =
        Request.set_read_chunk ~expected_body_len:src_len
          (Some
             (fun dst max_len ->
               let rem = src_len - !upload_pos in
               let n = min rem max_len in
               if n > 0 then (
                 Bytes.blit_string source !upload_pos dst 0 n;
                 upload_pos := !upload_pos + n);
               Ok n))
          req
      in
      (* 2. Streaming response-body consumer *)
      let* () =
        Request.set_on_chunk
          (Some
             (fun chunk ->
               downloaded_bytes := !downloaded_bytes + Bytes.length chunk;
               Ok ()))
          req
      in
      (* 3. Real-time transfer progress observer *)
      let* () =
        Request.set_on_progress
          (Some
             (fun current _total ->
               last_progress := current;
               Ok ()))
          req
      in
      let* _snap = Client.send_snapshot req cli in
      return (!downloaded_bytes, !last_progress))
```

### Cross-Domain Lock-Free Cooperative Cancellation (`Cancel_token`)

`Cancel_token.t` pairs an OCaml 5.5 `bool Atomic.t` with a C-pinned `volatile int` slot, making `Cancel_token.cancel` safe to trigger from another `Domain`, timer, or signal handler while a request or WebSocket/SSE read loop is blocked in C:

```ocaml
open Ocaml_abstract_http

let cancel_from_watchdog_domain (cli : Client.t) (slow_url : string) :
    (Response.snapshot, Error.t) result =
  Cancel_token.with_token (fun token ->
      let watchdog =
        Domain.spawn (fun () ->
            Unix.sleepf 0.050;
            Cancel_token.cancel token)
      in
      let transfer_res = Client.get ~cancel_token:token slow_url cli in
      let _watchdog_res : (unit, Error.t) result = Domain.join watchdog in
      transfer_res)
```

---

## 8. Authentication & Complete OAuth 2.0 Suite (`Auth` & `Oauth2`)

### HTTP Bearer & Basic Authentication (`Auth`)

```ocaml
open Ocaml_abstract_http
open Result_syntax

let attach_auth_headers (req_api : Request.t) (req_admin : Request.t) :
    (unit, Error.t) result =
  let* () = Auth.set_bearer "eyJhbGciOiJFUzI1NiIsInR5cCI6IkpXVCJ9..." req_api in
  Auth.set_basic_credentials ~username:"svc-account" ~password:"s3cr3t!"
    req_admin
```

### OAuth 2.0 Authorization Code + PKCE + Localhost Redirect Interceptor

```ocaml
open Ocaml_abstract_http
open Result_syntax

let build_pkce_login_and_exchange (cli : Client.t) :
    (string * Response.snapshot, Error.t) result =
  let* callback_port = Types.Port.of_int 18_420 in
  let redirect_uri =
    "http://127.0.0.1:" ^ Types.Port.to_string callback_port ^ "/callback"
  in
  (* 1. Build RFC 6749 / RFC 7636 S256 PKCE authorization URL *)
  let* login_url =
    Oauth2.build_authorization_url
      {
        auth_endpoint = "https://idp.example.com/oauth2/authorize";
        client_id = "desktop-cli";
        response_type = "code";
        redirect_uri = Some redirect_uri;
        scope = Some "openid profile offline_access";
        state = Some "csrf-nonce-42";
        code_challenge = Some "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM";
        code_challenge_method = Some "S256";
      }
  in
  (* 2. After redirecting browser (or test client) to login_url, intercept callback:
        let* intercepted = Oauth2.localhost_intercept callback_port in ...
     3. Exchange authorization code + PKCE code_verifier at token endpoint: *)
  Request.with_request "https://idp.example.com/oauth2/token" (fun token_req ->
      let* () =
        Oauth2.init_authorization_code_grant
          {
            token_endpoint = "https://idp.example.com/oauth2/token";
            code = "issued-auth-code";
            redirect_uri = Some redirect_uri;
            client_id = Some "desktop-cli";
            client_secret = None;
            code_verifier =
              Some "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk";
          }
          token_req
      in
      let+ token_snap = Client.send_snapshot token_req cli in
      (login_url, token_snap))
```

### Machine-to-Machine, Device Flow, JWT Bearer, Introspection & Revocation

All remaining RFC OAuth 2.0 operations follow the exact same `Request.with_request` + `Oauth2.init_*` pattern:

| OAuth 2.0 / RFC Operation | Function (`Ocaml_abstract_http.Oauth2`) | Parameter Record |
| :--- | :--- | :--- |
| RFC 6749 Client Credentials | `init_client_credentials_grant` | `Oauth2.client_credentials_grant` |
| RFC 6749 Refresh Token | `init_refresh_token_grant` | `Oauth2.refresh_grant` |
| RFC 6749 Password Credentials | `init_password_grant` | `Oauth2.password_grant` |
| RFC 7523 JWT Bearer Assertion | `init_jwt_bearer_grant` | `Oauth2.jwt_bearer_grant` |
| RFC 8628 Device Authorization | `init_device_authorization` | `Oauth2.device_authorization_params` |
| RFC 8628 Device Token Poll | `init_device_access_token` | `Oauth2.device_token_params` |
| RFC 7009 Token Revocation | `init_token_revocation` | `Oauth2.token_endpoint_op` |
| RFC 7662 Token Introspection | `init_token_introspection` | `Oauth2.token_endpoint_op` |

---

## 9. RFC 6455 WebSockets (`Ws`)

### Synchronous WebSocket Session

```ocaml
open Ocaml_abstract_http
open Result_syntax

let run_websocket_echo (cli : Client.t) (ws_url : string) :
    (string list, Error.t) result =
  let received = ref [] in
  Cancel_token.with_token (fun stop_tok ->
      Request.with_request ws_url (fun req ->
          let ws_cfg =
            {
              Ws.Config.default with
              subprotocols = [ "chat.v1" ];
              masking_preference = true;
            }
          in
          let* () = Ws.init ~config:ws_cfg req in
          (* Perform initial upgrade handshake via Client.send or async_connect *)
          let* handshake_resp = Client.send req cli in
          let* () = Response.close handshake_resp in
          let* () = Ws.send_text "hello over RFC 6455" req in
          let* () =
            Ws.send_binary (Payload.of_string "\x01\x02\x03") req
          in
          let handlers : Ws.Handlers.t =
            {
              on_message =
                (fun ev ->
                  if Ws.Opcode.equal ev.opcode Ws.Opcode.Text then
                    received := Bytes.to_string ev.payload :: !received;
                  let* () = Ws.close_frame ~status_code:1000 req in
                  Cancel_token.cancel stop_tok);
              on_error = (fun err -> Error err);
              on_close = (fun _code -> Ok ());
            }
          in
          let* () =
            Ws.sync_read_loop ~cancel_token:stop_tok ~handlers cli req
          in
          let* () = Ws.free req in
          return (List.rev !received)))
```

For event-loop driven full-duplex WebSockets, attach an `Event_loop.t` to `cli` (`Client.attach_loop (Some loop) cli`), call `Ws.async_connect ~handlers cli req`, transmit frames non-blockingly via `Ws.send_async`, and drive `Event_loop.run loop`.

---

## 10. WHATWG Server-Sent Events (`Sse`)

```ocaml
open Ocaml_abstract_http
open Result_syntax

let consume_sse_stream (cli : Client.t) (sse_url : string) ~max_events :
    (Sse.Event.t list, Error.t) result =
  let* retry_delay = Types.Timeout_ms.of_int 2_000 in
  let events = ref [] in
  let count = ref 0 in
  Cancel_token.with_token (fun cancel_tok ->
      Request.with_request sse_url (fun req ->
          let sse_cfg : Sse.Config.t =
            { last_event_id = Some "cursor-100"; retry_timeout = retry_delay }
          in
          let* () = Sse.init ~config:sse_cfg req in
          let handlers : Sse.Handlers.t =
            {
              on_event =
                (fun ev ->
                  events := ev :: !events;
                  incr count;
                  if !count >= max_events then Cancel_token.cancel cancel_tok
                  else Ok ());
              on_error = (fun err -> Error err);
              on_close = (fun () -> Ok ());
            }
          in
          let* () =
            Sse.sync_read_loop ~cancel_token:cancel_tok ~handlers cli req
          in
          let* () = Sse.free req in
          return (List.rev !events)))
```

---

## 11. Batch Multi-Requests & Deferred Futures (`Multi` & `Future`)

`Multi.send_multi` dispatches a batch of `Request.t` handles concurrently using the client's configured `Types.Modality.t` (`Sync`, `Async`, `Thread_pool`, `Multiprocess`, `Greenthread`, or `Message_passing`) and returns a 1-to-1 list of `Future.t` handles:

```ocaml
open Ocaml_abstract_http
open Result_syntax

let execute_multi_batch (url_1 : string) (url_2 : string) :
    (Response.snapshot list, Error.t) result =
  let cfg =
    Config.default
    |> Config.with_modality ~min_threads:2 ~max_threads:4
         Types.Modality.Thread_pool
  in
  Client.with_global (fun () ->
      Client.with_client ~config:cfg (fun cli ->
          Request.with_request url_1 (fun r1 ->
              Request.with_request url_2 (fun r2 ->
                  let* futures =
                    Multi.send_multi ~fail_fast:true
                      ~on_progress:(fun _done _total -> Ok ())
                      cli [ r1; r2 ]
                  in
                  Result_syntax.map_list
                    (fun fut ->
                      Future.with_future fut (fun f ->
                          let* resp = Future.await f in
                          Response.with_response resp Response.to_snapshot))
                    futures))))
```

---

## 12. Raw Socket Transport & Pluggable `Stdlib.Type.Id` TLS Engines (`Raw_transport`)

`Raw_transport` exposes direct HTTP execution over raw OS sockets (`http_raw.h`) and lets you plug in a custom pure-OCaml or custom C TLS engine (`Raw_transport.Tls_hooks.t`) parameterized over any session state `'s` using `Stdlib.Type.Id` — with **zero `Obj.magic`**:

```ocaml
open Ocaml_abstract_http
open Result_syntax

type custom_tls_session = {
  fd : int;
  peer_host : string;
  mutable handshake_complete : bool;
}

let custom_tls_provider : Raw_transport.Tls_hooks.packed =
  let session_id : custom_tls_session Type.Id.t = Type.Id.make () in
  Raw_transport.Tls_hooks.Pack
    {
      session_id;
      open_session =
        (fun ~sock_fd ~host ->
          Ok { fd = sock_fd; peer_host = host; handshake_complete = false });
      handshake =
        (fun sess ->
          sess.handshake_complete <- true;
          Ok Raw_transport.Tls_hooks.Done);
      read =
        (fun _sess _cap ->
          Ok ("HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nOK", Done));
      write =
        (fun _sess plaintext ->
          Ok (String.length plaintext, Raw_transport.Tls_hooks.Done));
      close_session = (fun _sess -> Ok ());
    }

let send_with_custom_tls_hooks (url : string) :
    (Response.snapshot, Error.t) result =
  let* () = Raw_transport.global_init () in
  Result_syntax.protect
    ~acquire:Raw_transport.create
    ~release:(fun ctx ->
      Error.keep_first (Raw_transport.close ctx)
        (Raw_transport.global_cleanup ()))
    (fun ctx ->
      let* () = Raw_transport.set_tls_hooks (Some custom_tls_provider) ctx in
      Request.with_request url (fun req ->
          let* resp = Raw_transport.send req ctx in
          Response.with_response resp Response.to_snapshot))
```

---

## 13. OCaml 5.5 Multicore Parallelism (`Domains`)

> **Domain-Affinity Rule:** Individual `Client.t` handles are bound to the OCaml 5.5 `Domain` that created them. Calling `Client.send` on a `Client.t` from another domain deterministically returns `Error (Domain_violation { expected_domain; actual_domain })`.

Use `Domains.run_pool`, `Domains.map_parallel`, or `Domains.send_batch` to spawn parallel worker domains where each worker automatically owns a dedicated domain-local `Client.t`:

```ocaml
open Ocaml_abstract_http
open Result_syntax

let parallel_domain_scrape (paths : string list) :
    ((string * int) list, Error.t) result =
  let workers = Domains.recommended_domains () in
  Domains.map_parallel ~domains:workers ~base_url:"https://example.org"
    (fun domain_client path ->
      let+ snap = Client.get path domain_client in
      (path, Bytes.length snap.body))
    paths
```

---

## 14. OCaml 5.5 Algebraic Effects Fiber Scheduler (`Effects`)

`Effects` provides a zero-dependency deep effect handler (`Effect.Deep`) that schedules direct-style OCaml 5.5 fibers over `Event_loop.t` using three effects:
- `Effects.await_future : Future.t -> (Response.snapshot, Error.t) result`
- `Effects.sleep : Types.Timeout_ms.t -> (unit, Error.t) result`
- `Effects.yield_fiber : unit -> unit`

```ocaml
open Ocaml_abstract_http
open Result_syntax

let scheduled_timers_example () : (string list, Error.t) result =
  let* t10 = Types.Timeout_ms.of_int 10 in
  let* t20 = Types.Timeout_ms.of_int 20 in
  Event_loop.with_loop (fun loop ->
      Effects.run loop
        [
          (fun () ->
            let* () = Effects.sleep t20 in
            return "fiber-slow-done");
          (fun () ->
            Effects.yield_fiber ();
            let* () = Effects.sleep t10 in
            return "fiber-fast-done");
        ])
```

---

## 15. Native C Execution Modalities (`Event_loop`, `Thread_pool`, `Tls`, `Coroutine`, `Actor`, `Process`, `Cmp`)

### 15.1 Event Loop, File Descriptors & Min-Heap Timers (`Event_loop`)

```ocaml
open Ocaml_abstract_http
open Result_syntax

let run_timer_and_pipe_watch () : (bool, Error.t) result =
  let fired = ref false in
  let* delay = Types.Timeout_ms.of_int 5 in
  Event_loop.with_loop (fun loop ->
      let r_fd, w_fd = Unix.pipe () in
      let cleanup_fds () =
        Unix.close r_fd;
        Unix.close w_fd;
        Ok ()
      in
      Result_syntax.protect
        ~acquire:(fun () -> Ok ())
        ~release:cleanup_fds
        (fun () ->
          let watch_mask =
            Event_loop.Event_mask.singleton Event_loop.Event_flag.Read
          in
          let* () =
            Event_loop.add_unix_fd ~fd:r_fd ~events:watch_mask
              (fun fd_int _ev ->
                fired := true;
                let* () = Event_loop.remove_fd ~fd:fd_int loop in
                Event_loop.stop loop)
              loop
          in
          let* _tid =
            Event_loop.add_timer ~timeout:delay
              (fun _id ->
                let _written : int = Unix.write_substring w_fd "!" 0 1 in
                Ok ())
              loop
          in
          let* () = Event_loop.run loop in
          return !fired))
```

### 15.2 OS Worker Thread Pools, Mutexes & Condition Variables (`Thread_pool`)

Foreign C worker threads inside `Thread_pool.Pool.t` automatically register with the OCaml 5.5 runtime before invoking OCaml closures and unregister on thread exit:

```ocaml
open Ocaml_abstract_http
open Result_syntax

let run_on_c_thread_pool () : (int, Error.t) result =
  let counter = Atomic.make 0 in
  let* () =
    Thread_pool.Pool.with_pool ~num_threads:4 (fun pool ->
        let push_increment () =
          Thread_pool.Pool.push
            (fun () ->
              Atomic.incr counter;
              Ok ())
            pool
        in
        let* () = push_increment () in
        let* () = push_increment () in
        push_increment ())
  in
  return (Atomic.get counter)
```

### 15.3 Strongly-Typed OS Thread-Local Storage (`Tls`)

```ocaml
open Ocaml_abstract_http
open Result_syntax

let per_thread_request_id () : (string option, Error.t) result =
  Tls.with_key ~destructor:(fun _old -> ()) (fun (key : string Tls.key) ->
      let* () = Tls.set key "req-correlation-991" in
      Tls.get key)
```

### 15.4 Cooperative Stackful C Coroutines (`Coroutine`)

```ocaml
open Ocaml_abstract_http
open Result_syntax

let step_stackful_coroutine () : (int list, Error.t) result =
  let trace = ref [] in
  Coroutine.with_coroutine
    (fun () ->
      trace := 1 :: !trace;
      let* () = Coroutine.yield () in
      trace := 2 :: !trace;
      Ok ())
    (fun co ->
      let* () = Coroutine.resume co in
      let* done_mid = Coroutine.is_done co in
      let* () =
        guard (not done_mid) (fun () ->
            Error.make ~operation:"step_stackful_coroutine" Error.Io)
      in
      let* () = Coroutine.resume co in
      return (List.rev !trace))
```

### 15.5 Typed Actors & Message Bus (`Actor`)

Actor states (`'state Actor.t`) and message envelopes (`'msg Actor.Message.key`) are type-checked at runtime via `Stdlib.Type.Id` with zero `Obj.magic`:

```ocaml
open Ocaml_abstract_http
open Result_syntax

let run_counter_actor () : (int * int, Error.t) result =
  let add_key : int Actor.Message.key = Actor.Message.create_key () in
  Actor.Message_bus.with_bus (fun bus ->
      let* counter_actor =
        Actor.spawn ~name:"accumulator" ~state:0
          ~handler:(fun current_total env ->
            match Actor.Message.kind env with
            | Actor.Message_kind.Shutdown -> Ok current_total
            | _ -> (
                let* delta_opt = Actor.Message.unpack add_key env in
                match delta_opt with
                | Some delta -> Ok (current_total + delta)
                | None -> Ok current_total))
          bus
      in
      let* () =
        Actor.send bus counter_actor (Actor.Message.make add_key 15)
      in
      let* () =
        Actor.send bus counter_actor (Actor.Message.make add_key 27)
      in
      let* processed = Actor.Message_bus.process bus in
      let* final_state = Actor.get_state counter_actor in
      let* () = Actor.close counter_actor in
      return (processed, final_state))
```

### 15.6 Child Processes, IPC Pipes & Request/Response Wire Codecs (`Process`)

```ocaml
open Ocaml_abstract_http
open Result_syntax

let roundtrip_ipc_codec () : (string option, Error.t) result =
  Request.with_request ~method_:Types.Method.Post
    ~body:(Payload.of_string "ipc-binary\x00frame")
    "https://internal.service/rpc"
    (fun src_req ->
      let* wire_bytes = Process.Ipc_codec.serialize_request src_req in
      Process.Ipc_pipe.with_pipe (fun pipe ->
          let* payload = Payload.of_bytes wire_bytes in
          let* () = Process.Ipc_pipe.write payload pipe in
          let* recv_bytes =
            Process.Ipc_pipe.read ~len:(Bytes.length wire_bytes) pipe
          in
          let* recv_payload = Payload.of_bytes recv_bytes in
          Request.with_request "https://placeholder" (fun dst_req ->
              let* () =
                Process.Ipc_codec.deserialize_request recv_payload dst_req
              in
              Request.url dst_req)))
```

### 15.7 `c-multiplatform` (`CMP`) Adapter & Typed UI Progress Bindings (`Cmp`)

```ocaml
open Ocaml_abstract_http
open Result_syntax

type progress_bar = { mutable pct : float }

let bind_ui_progress_to_request (req : Request.t) : (float, Error.t) result =
  let widget = { pct = 0.0 } in
  Config.with_config Config.default (fun cfg ->
      let* () =
        Cmp.inject_config
          {
            modality = Cmp.Cmp_modality.Async_multi;
            min_threads = 2;
            max_threads = 8;
          }
          cfg
      in
      Cmp.Progress_binding.with_binding
        ~update_progress:(fun ui frac ->
          ui.pct <- frac;
          Ok ())
        ~ui:widget ~ctx:"main-window"
        (fun binding ->
          let* () = Cmp.Progress_binding.bind_request (Some binding) req in
          let* () =
            Cmp.Progress_binding.progress_adapter ~current_bytes:50L
              ~total_bytes:100L (Some binding)
          in
          let* () = Cmp.Progress_binding.bind_request None req in
          return widget.pct))
```

---

## 16. Object-Oriented Class Layer (`Classes`)

Every concrete class in `Ocaml_abstract_http.Classes` inherits `Classes.resource_base` and satisfies the structural `Classes.closable` class type (`method is_closed : bool` and `method close : (unit, Error.t) result`), enabling heterogeneous cleanup collections `(objs : Classes.closable list)`:

```ocaml
open Ocaml_abstract_http
open Result_syntax

let close_all (resources : Classes.closable list) : (unit, Error.t) result =
  Result_syntax.iter_list (fun r -> r#close) resources

let oo_workflow_example (url : string) : (Response.snapshot, Error.t) result =
  Client.with_global (fun () ->
      let* raw_cli = Client.create () in
      let* raw_req = Request.create ~method_:Types.Method.Get url in
      let cli_obj = new Classes.client_obj raw_cli in
      let req_obj = new Classes.request_obj raw_req in
      Result_syntax.protect
        ~acquire:(fun () -> Ok ())
        ~release:(fun () ->
          close_all
            [ (req_obj :> Classes.closable); (cli_obj :> Classes.closable) ])
        (fun () ->
          let* resp_obj = cli_obj#send_obj req_obj in
          Result_syntax.protect
            ~acquire:(fun () -> Ok resp_obj)
            ~release:(fun ro -> ro#close)
            (fun ro -> ro#to_snapshot)))
```

Available classes in `Ocaml_abstract_http.Classes`:
- `headers_obj` (wraps `Headers.t`)
- `cookie_jar_obj` (wraps `Cookie_jar.t`)
- `request_obj` (wraps `Request.t`)
- `response_obj` (wraps `Response.t`)
- `event_loop_obj` (wraps `Event_loop.t`)
- `client_obj` (wraps `Client.t`)
- `ws_session_obj` (wraps `Client.t` + `Request.t` WebSocket session)
- `sse_session_obj` (wraps `Client.t` + `Request.t` SSE session)

---

## 17. Debug Logging, Raw FFI & Optional `Ctypes` Bindings

### Format-Safe Debug Logging (`Log`)

```ocaml
open Ocaml_abstract_http

let () =
  (* Safe even when user input contains "%s" or "%n" tokens *)
  Log.debug "user query = 100%s literal";
  Log.debugf "dispatching request #%d to %s" 1 "https://example.com"
```

### Optional `Ocaml_abstract_http_ctypes` Integration

`Ocaml_abstract_http_ctypes` provides `Ctypes` structure descriptors, enum views, and `Ctypes.Foreign` function bindings, plus `Ocaml_abstract_http_ctypes.check_rc` to lift any Ctypes status return directly into `Ocaml_abstract_http.Error.t`:

```ocaml
open Ocaml_abstract_http
open Result_syntax

let ctypes_config_roundtrip () : (unit, Error.t) result =
  let cfg_struct =
    Ctypes.make Ocaml_abstract_http_ctypes.http_config
  in
  let cfg_ptr = Ctypes.addr cfg_struct in
  let rc_init = Ocaml_abstract_http_ctypes.http_config_init cfg_ptr in
  let* () =
    Ocaml_abstract_http_ctypes.check_rc ~operation:"http_config_init" rc_init
  in
  let rc_free = Ocaml_abstract_http_ctypes.http_config_free cfg_ptr in
  Ocaml_abstract_http_ctypes.check_rc ~operation:"http_config_free" rc_free
```

---

## 18. Troubleshooting & Error Reference

| `Error.kind` Variant | Common Root Cause | Recommended Resolution |
| :--- | :--- | :--- |
| `Domain_violation { expected_domain; actual_domain }` | A domain-affine handle (`Client.t`) created on `expected_domain` was called on `actual_domain`. | Use `Domains.run_pool` / `Domains.map_parallel` / `Domains.send_batch` (which allocate one `Client.t` per worker domain), or create a dedicated `Client.t` inside your spawned `Domain`. |
| `Closed_handle { resource }` | An operation was attempted after `close` or outside a `with_*` bracket. | Keep handle usage inside its `with_*` scope; materialize data out of `Response.t` via `Response.to_snapshot` before exiting `Response.with_response`. |
| `Invalid_value { field; reason }` | Port outside `1..65535`, negative `Timeout_ms`, HTTP status outside `100..599`, non-`tchar` byte in `Header_name`, or CR/LF/NUL in header/cookie string. | Sanitize untrusted input and handle the validation `Error.t` at the boundary. |
| `Buffer_bounds { offset; length; capacity }` | `Payload.of_bytes`, `Payload.of_bigstring`, or `Bigstring.sub` slice exceeded buffer bounds. | Check `Bytes.length` / `Bigstring.length` before constructing sub-slices. |
| `Callback_failed { callback; detail }` | A user-supplied callback (`on_chunk`, `read_chunk`, `on_progress`, `Ws.Handlers`, `Sse.Handlers`, fiber, or domain task) returned `Error _` or raised an exception. | Inspect `detail` for the exact inner `Error.t` diagnostic or formatted exception string. |
| `Type_witness_mismatch { resource; slot_id }` | Mismatched `Stdlib.Type.Id` key used to unpack an `Actor.Message.envelope` or `Tls.key` slot. | Match `Actor.Message.kind env` before unpacking with the corresponding `'a Actor.Message.key`. |
| `Not_supported` | Requested `Event_loop.Backend.t` (e.g. `Epoll` on macOS or `Kqueue` on Linux) or `CFStream` toggle is unavailable on the host OS. | Prefer `Event_loop.Backend.Auto` for portable code. |
| `Timeout` / `Connection_refused` / `Io` | Transient network or upstream server failure (`Error.is_retryable err = true`). | Configure `Config.with_retries ~count:3 ~policy:Exponential` or retry at the application layer when `Error.is_retryable err` is `true`. |
