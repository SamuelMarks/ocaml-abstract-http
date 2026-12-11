# `ocaml-abstract-http`

> Strongly-typed, zero-runtime-dependency OCaml 5.5 networking, HTTP/1.0–HTTP/3, OAuth 2.0, RFC 6455 WebSocket, WHATWG Server-Sent Events, Multicore `Domains`, Algebraic `Effects`, and Object-Oriented SDK over `c-abstract-http` — with optional `Ctypes` bindings.

[![Doc Coverage: 100%](https://img.shields.io/badge/doc%20coverage-100%25-brightgreen.svg)](#quality-gates--verification)
[![Test Coverage: 100%](https://img.shields.io/badge/test%20coverage-100%25-brightgreen.svg)](#quality-gates--verification)
[![CI](https://github.com/SamuelMarks/ocaml-abstract-http/actions/workflows/ci.yml/badge.svg)](.github/workflows/ci.yml)
[![Pre-Commit](https://github.com/SamuelMarks/ocaml-abstract-http/actions/workflows/pre-commit.yml/badge.svg)](.github/workflows/pre-commit.yml)
[![Release](https://github.com/SamuelMarks/ocaml-abstract-http/actions/workflows/release.yml/badge.svg)](.github/workflows/release.yml)
[![OCaml: >= 5.5.0](https://img.shields.io/badge/OCaml-%3E%3D%205.5.0-EC6813.svg)](https://ocaml.org)
[![C Standard: ISO C89](https://img.shields.io/badge/C-ISO%20C89-00599C.svg)](ARCHITECTURE.md)
[![License: Apache-2.0 OR MIT](https://img.shields.io/badge/License-Apache--2.0%20OR%20MIT-blue.svg)](#license)

---

## Table of Contents

1. [Overview](#overview)
2. [Feature Matrix](#feature-matrix)
3. [Architecture at a Glance](#architecture-at-a-glance)
4. [Packages](#packages)
5. [Supported Platforms & Transports](#supported-platforms--transports)
6. [Prerequisites & Installation](#prerequisites--installation)
7. [Quickstart Examples](#quickstart-examples)
8. [Complete Public Module Catalog](#complete-public-module-catalog)
9. [Quality Gates & Verification](#quality-gates--verification)
10. [Repository Structure](#repository-structure)
11. [Documentation](#documentation)
12. [Contributing](#contributing)
13. [License](#license)

---

## Overview

`ocaml-abstract-http` brings native operating-system HTTP/1.0–HTTP/3 stacks (`NSURLSession`/`CFNetwork` on macOS & iOS, `WinHTTP`/`WinINet` on Windows, `libcurl` + QUIC engines on Linux/BSD, and direct raw sockets everywhere) to **OCaml 5.5+** with **zero external OCaml runtime dependencies**.

Rather than forcing applications into a single opinionated async framework, `ocaml-abstract-http` exposes:
- **Ergonomic Functional Modules** (`Client`, `Request`, `Response`, `Headers`, `Cookie_jar`, `Multipart`, `Config`, `Multi`, `Future`, `Auth`, `Oauth2`, `Ws`, `Sse`),
- **OCaml 5.5 Multicore Parallelism** (`Domains` worker pools with domain-local `Client.t` handles and zero data races),
- **OCaml 5.5 Algebraic Effects** (`Effects.run` cooperative `Effect.Deep` fiber scheduler multiplexed over `Event_loop.t` with `await_future`, `sleep`, and `yield_fiber`),
- **All 7 Native C Execution Modalities** (`Event_loop`, `Thread_pool`, `Tls`, `Coroutine`, `Actor`, `Process` + IPC codecs, and `Cmp` `c-multiplatform` UI bindings),
- **Strongly-Typed Object-Oriented Classes** (`Classes.closable`, `client_obj`, `request_obj`, `response_obj`, `ws_session_obj`, `sse_session_obj`, `event_loop_obj`), and
- **Optional `Ctypes` / `Ctypes.Foreign` Bindings** (`ocaml-abstract-http-ctypes`) deterministically generated alongside static C89 stubs via `cdd-c`.

Every fallible function and method across the entire codebase returns `('a, Ocaml_abstract_http.Error.t) result` over a **single closed 27-variant error sum type** — with **zero exceptions** raised across public boundaries, **zero `unwrap` calls**, and **zero `Obj.magic`**.

---

## Feature Matrix

| Subsystem | Capabilities | Key Modules |
| :--- | :--- | :--- |
| **HTTP/1.0 – HTTP/3 & TLS** | `GET`, `POST`, `PUT`, `DELETE`, `PATCH`, `HEAD`, `OPTIONS`, `TRACE`, `QUERY` (IETF SAFE-QUERY), `CONNECT`; HTTP version bitmasks; TLS 1.0–1.3 bitmasks; HTTP/3 fallback; PEM/DER CA paths & in-memory CA buffers; mTLS client certificates; SPKI SHA-256 public-key pinning; HTTP/SOCKS proxies; linear & exponential retries; keep-alive pooling | `Client`, `Config`, `Request`, `Response`, `Types` |
| **Zero-Truncation Binary Payloads** | Embedded `\x00`-safe bodies across `string`, bounds-checked `bytes` slices, and C-layout `Bigarray.Array1` `Bigstring` slices; streaming chunked uploads (`set_read_chunk`), streaming downloads (`set_on_chunk`), progress hooks (`set_on_progress`), and direct disk streaming (`Response.save_to_file`) | `Payload`, `Request`, `Response` |
| **Headers, Cookies & Multipart** | RFC 9110 `tchar`-validated header names (CRLF/NUL injection-proof); RFC 6265 stateful `Cookie_jar` (`Set-Cookie` parsing, URL Domain/Path/Secure filtering); RFC 7578 `multipart/form-data` text & binary file parts with per-part custom headers | `Headers`, `Cookie_jar`, `Multipart` |
| **Auth & Full OAuth 2.0 Suite** | RFC 6750 Bearer & RFC 7617 Basic auth; 9 OAuth 2.0 flows: Authorization Code + RFC 7636 PKCE (`S256`), Client Credentials, Refresh Token, Resource Owner Password, RFC 7523 JWT Bearer, RFC 8628 Device Authorization & Polling, RFC 7009 Token Revocation, RFC 7662 Token Introspection, URL builder, and `127.0.0.1` redirect interceptor | `Auth`, `Oauth2` |
| **Real-Time Streaming** | RFC 6455 WebSockets (`Text`, `Binary`, `Ping`, `Pong`, `Close`, `Continuation`, subprotocols, masking, sync loop & non-blocking `Event_loop` mode, custom `wss://` TLS hooks); WHATWG Server-Sent Events (`text/event-stream`, `Last-Event-ID` resumption, `retry:` backoff, sync & async readers) | `Ws`, `Sse` |
| **Batch & Cooperative Cancellation** | Concurrent multi-request batches (`http_client_send_multi`) returning `Future.t list` (`poll`, `await`, `cancel`); lock-free cross-domain `Cancel_token.t` (`Atomic.t` + pinned C `volatile int`) | `Multi`, `Future`, `Cancel_token` |
| **Raw Sockets & Pluggable TLS** | Direct POSIX/WinSock HTTP transport (`http_raw.h`) with custom OCaml TLS session engines (`open_session`, `handshake`, `read`, `write`, `close_session`) typed via `Stdlib.Type.Id` | `Raw_transport` |
| **OCaml 5.5 Multicore & Effects** | Parallel multi-domain worker pools (`Domains.run_pool`, `map_parallel`, `send_batch`); zero-dependency `Effect.Deep` cooperative fiber scheduler (`Effects.run`, `await_future`, `sleep`, `yield_fiber`) | `Domains`, `Effects` |
| **7 Native C Modalities** | Reactor `Event_loop` (`kqueue`, `epoll`, `select`, `IOCP`, external proxy hooks, min-heap timers); OS `Thread_pool` + `Mutex_handle` + `Cond_handle`; typed OS `'a Tls.key`; stackful `Coroutine`; typed `'state Actor.t` & `Message_bus`; child `Process` + `Ipc_pipe` + `Ipc_codec`; `Cmp` UI progress bindings | `Event_loop`, `Thread_pool`, `Tls`, `Coroutine`, `Actor`, `Process`, `Cmp` |
| **Object-Oriented Layer & Ctypes** | Structural `#Classes.closable` & `resource_base` hierarchy wrapping core handles; optional `Ocaml_abstract_http_ctypes` exposing all 13 C enums, 26 C structs, and foreign bindings unified with `Error.t` | `Classes`, `Ocaml_abstract_http_ctypes` |

---

## Architecture at a Glance

```mermaid
flowchart LR
    CAH["c-abstract-http (ISO C89)"] --> CMake["CMake Foreign Archive Bundle"]
    CAH --> CDDC["cdd-c FFI Compiler"]
    CDDC --> Raw["ocaml-abstract-http.raw (Static Stubs)"]
    CDDC --> Ctypes["ocaml-abstract-http-ctypes (Optional)"]
    CMake --> Raw
    CMake --> Ctypes
    Raw --> Bridge["ISO C89 Runtime Bridge (src/ffi/)"]
    Bridge --> SDK["Ocaml_abstract_http SDK (lib/)"]
    SDK --> Domains["OCaml 5.5 Domains & Effects"]
    SDK --> OO["Object-Oriented Classes"]
    SDK --> Ctypes
```

See **[ARCHITECTURE.md](ARCHITECTURE.md)** for deep-dive architectural documentation, handle state machines, per-thread domain-lock transition diagrams, `Stdlib.Type.Id` existential GADT proofs, and the static verification pipeline.

---

## Packages

| OPAM Package | Dune Public Library | Runtime Dependencies | Description |
| :--- | :--- | :--- | :--- |
| `ocaml-abstract-http` | `ocaml-abstract-http` (`Ocaml_abstract_http`) | `ocaml >= 5.5.0` (`unix`, `threads`, `bigarray` stdlib only) | Idiomatic strongly-typed functional SDK, `Domains`, `Effects`, 7 C modalities, and OO `Classes`. |
| `ocaml-abstract-http` | `ocaml-abstract-http.raw` (`Cah_raw`) | `ocaml >= 5.5.0` (`bigarray`) | Low-level `cdd-c`-generated static C89 `external` bindings, enum modules, and `sizeof`/`offsetof` ABI probes. |
| `ocaml-abstract-http-ctypes` | `ocaml-abstract-http-ctypes` (`Ocaml_abstract_http_ctypes`) | `ocaml-abstract-http`, `ctypes >= 0.21.0`, `ctypes-foreign >= 0.21.0` | Optional `(optional)` `Ctypes` struct/enum layouts, `Ctypes.Foreign` function bindings, and `check_rc` adapter into `Ocaml_abstract_http.Error.t`. |

---

## Supported Platforms & Transports

The CMake foreign archive bundle (`CMakeLists.txt` + `src/CMakeLists.txt`) automatically links the optimal native transport and TLS stack on each host operating system while keeping raw POSIX/WinSock sockets available everywhere:

| Platform | Default Native HTTP/TLS Frameworks | Reactor Backend (`Event_loop`) | Bundled Linker Flags (`c_library_flags.sexp`) |
| :--- | :--- | :--- | :--- |
| **macOS / Darwin** (`>= 10.15`) | `NSURLSession`, `CFNetwork`, `Security` (`CommonCrypto` / SecureTransport) | `kqueue` (+ `select`) | `-Wl,-framework,Foundation -Wl,-framework,CFNetwork -Wl,-framework,Security -lpthread` |
| **Linux** | `libcurl` + OpenSSL / mbedTLS / wolfSSL / BoringSSL / GnuTLS + optional QUIC (`msh3`, `picoquic`, `lsquic`, `nghttp3`) | `epoll` (+ `select`) | `-lcurl -lpthread -ldl -lm` |
| **FreeBSD / OpenBSD / NetBSD** | `libcurl` / `libfetch` + system TLS | `kqueue` (+ `select`) | `-lcurl -lpthread -ldl -lm` |
| **Windows (MSVC / MinGW)** | `WinHTTP`, `WinINet`, `Schannel`, `WinCrypt`, `WinSock2` | `IOCP` / `WSAPoll` (+ `select`) | `-lwinhttp -lwininet -lws2_32 -lcrypt32 -lsecur32 -ladvapi32 -lshlwapi -lbcrypt -lpthread` |

---

## Prerequisites & Installation

### Toolchain Prerequisites

- **OCaml** `>= 5.5.0` (verified on OCaml `5.5.2`)
- **OPAM** `>= 2.1` and **Dune** `>= 3.17`
- **CMake** `>= 3.15` and an ISO C89-capable compiler (`clang`, `gcc`, or `cl`)
- Sibling checkout of upstream **`c-abstract-http`** at `../c-abstract-http` (or custom `-DC_ABSTRACT_HTTP_SOURCE_DIR=/path/to/c-abstract-http`)
- *(Optional, for regenerating FFI bindings)* **`cdd-c`** at `../cdd-c/bin/cdd-c`
- *(Optional, for quality gates)* `odoc`, `bisect_ppx_ng`, `doxygen`, `clang-format`, `gcovr`, `ctypes`, `ctypes-foreign`

### Local Bootstrap & Build

`Makefile` automatically reuses your active OPAM switch if `dune` is present, or bootstraps a hermetic repo-local switch inside `_opam/opam-root`:

```sh
# 1. Bootstrap repo-local OPAM dependencies (if not already installed in active switch)
make bootstrap

# 2. Compile the CMake C89 foreign archive bundle + all OCaml libraries and tools
make build

# 3. Execute the loopback test suite (offline HTTP/OAuth2/WS/SSE server on 127.0.0.1:0)
make test
```

### Adding to Your `dune` Project

```lisp
(executable
 (name app)
 (libraries ocaml-abstract-http))
```

Or with optional `Ctypes` bindings:

```lisp
(executable
 (name raw_inspector)
 (libraries ocaml-abstract-http ocaml-abstract-http-ctypes))
```

---

## Quickstart Examples

All examples follow the SDK's **zero-`unwrap`, zero-exception** discipline using `Ocaml_abstract_http.Result_syntax`. For comprehensive recipes across every module, see **[USAGE.md](USAGE.md)**.

### 1. Synchronous HTTPS `GET` & `POST` with Validated Headers & Timeouts

```ocaml
open Ocaml_abstract_http
open Result_syntax

let fetch_profile () : (string, Error.t) result =
  let* timeout = Types.Timeout_ms.of_int 5_000 in
  let* accept = Types.Header_name.of_string "Accept" in
  let cfg =
    Config.default
    |> Config.with_timeouts timeout
    |> Config.with_tls ~tls_versions:Types.Tls_version.Set.modern
    |> Config.with_retries ~count:2 ~policy:Types.Retry_policy.Exponential
  in
  Client.with_global (fun () ->
      Client.with_client ~base_url:"https://api.example.com" ~config:cfg
        (fun client ->
          let* snap =
            Client.get ~headers:[ (accept, "application/json") ] "/v1/profile"
              client
          in
          let* () =
            Result_syntax.guard
              (Types.Status_code.is_success snap.status)
              (fun () ->
                Error.make ~operation:"fetch_profile"
                  ~detail:(Types.Status_code.to_string snap.status)
                  Error.Io)
          in
          return (Bytes.to_string snap.body)))
```

### 2. True Multicore Parallel Batch Requests (`OCaml 5.5 Domains`)

```ocaml
open Ocaml_abstract_http
open Result_syntax

let fetch_parallel_endpoints (urls : string list) :
    (int list, Error.t) result =
  let specs =
    List.map
      (fun url ->
        {
          Domains.method_ = Types.Method.Get;
          url;
          headers = [];
          body = Payload.empty;
        })
      urls
  in
  let+ snapshots = Domains.send_batch ~domains:4 specs in
  List.map (fun (s : Response.snapshot) -> Types.Status_code.to_int s.status) snapshots
```

### 3. Direct-Style Cooperative Fibers via Algebraic Effects (`OCaml 5.5 Effect.Deep`)

```ocaml
open Ocaml_abstract_http
open Result_syntax

let run_concurrent_fibers (url_a : string) (url_b : string) :
    (string list, Error.t) result =
  let* pause = Types.Timeout_ms.of_int 25 in
  Client.with_global (fun () ->
      Event_loop.with_loop (fun loop ->
          let cfg = Config.default |> Config.with_modality Types.Modality.Async in
          Client.with_client ~config:cfg (fun client ->
              let* () = Client.attach_loop (Some loop) client in
              Request.with_request url_a (fun req_a ->
                  Request.with_request url_b (fun req_b ->
                      let* futures = Multi.send_multi client [ req_a; req_b ] in
                      match futures with
                      | [ fut_a; fut_b ] ->
                          Future.with_future fut_a (fun fa ->
                              Future.with_future fut_b (fun fb ->
                                  Effects.run loop
                                    [
                                      (fun () ->
                                        Effects.yield_fiber ();
                                        let+ snap = Effects.await_future fa in
                                        Bytes.to_string snap.body);
                                      (fun () ->
                                        let* () = Effects.sleep pause in
                                        let+ snap = Effects.await_future fb in
                                        Bytes.to_string snap.body);
                                    ]))
                      | _ ->
                          fail
                            (Error.make ~operation:"Multi.send_multi"
                               (Error.Invalid_value
                                  {
                                    field = "futures";
                                    reason = "expected 2 futures";
                                  })))))))
```

---

## Complete Public Module Catalog

All primary SDK modules live under the top-level `Ocaml_abstract_http` namespace (`lib/ocaml_abstract_http.mli`):

| Module | Summary |
| :--- | :--- |
| `Ocaml_abstract_http.Error` | Closed 27-variant error algebra (`kind`, `category`, `of_c_rc`, `is_retryable`, `keep_first`, `pp`). |
| `Ocaml_abstract_http.Result_syntax` | Monadic `let*`, applicative `let+`/`and+`, `guard`, `map_list`, `fold_list`, and `protect` resource bracket. |
| `Ocaml_abstract_http.Types` | Validated `Port`, `Timeout_ms`, `Status_code`, `Header_name`, `Method`, `Retry_policy`, `Modality`, `Http_version.Set`, `Tls_version.Set`. |
| `Ocaml_abstract_http.Payload` | Binary-safe `Empty`, `String`, `Bytes_slice`, and C-layout `Bigstring_slice` (`Payload.Bigstring`). |
| `Ocaml_abstract_http.Registry` | Thread-safe heterogeneous value slot registry backed by `Stdlib.Type.Id` (zero `Obj.magic`). |
| `Ocaml_abstract_http.Headers` | Validated RFC 9110 `HttpHeaders` handle (`create`, `with_headers`, `add`, `get`, `remove`, `to_list`, `of_list`). |
| `Ocaml_abstract_http.Cookie_jar` | RFC 6265 `Cookie` snapshots and stateful `HttpCookieJar` (`set`, `get`, `parse_set_cookie`, `build_header`, `cookies`). |
| `Ocaml_abstract_http.Multipart` | RFC 7578 `Part_spec.text`, `Part_spec.file`, and standalone `Parts` containers. |
| `Ocaml_abstract_http.Cancel_token` | Lock-free cross-domain cooperative cancellation token (`Atomic.t` + pinned C `volatile int`). |
| `Ocaml_abstract_http.Config` | 30-field immutable `Config.spec`, functional builders (`with_timeouts`, `with_tls`, `with_retries`, `with_modality`), and boxed `Config.t`. |
| `Ocaml_abstract_http.Request` | Outgoing HTTP request builder, multipart attachment, streaming `on_chunk`/`read_chunk`/`on_progress` hooks, and cancellation. |
| `Ocaml_abstract_http.Response` | Incoming HTTP response reader, binary `body_string`/`body_bytes`/`body_bigstring`, `save_to_file`, and immutable `snapshot`. |
| `Ocaml_abstract_http.Future` | Deferred async HTTP handle (`poll`, `is_ready`, `await`, `cancel`, `with_future`). |
| `Ocaml_abstract_http.Raw_transport` | Direct raw socket `HttpTransportContext` and `Stdlib.Type.Id`-typed pluggable `Tls_hooks`. |
| `Ocaml_abstract_http.Client` | Global transport init, domain-affine `Client.t`, `send`, `send_snapshot`, and `get`/`post`/`put`/`delete`/`patch`/`head`/`options`/`trace`/`query`. |
| `Ocaml_abstract_http.Multi` | Multi-request batch builder and modality-aware `Multi.send_multi` (`?on_progress`, `?fail_fast`). |
| `Ocaml_abstract_http.Auth` | HTTP Bearer (`set_bearer`) and Basic (`set_basic_credentials`, `set_basic_encoded`) request helpers. |
| `Ocaml_abstract_http.Oauth2` | 9 RFC OAuth 2.0 grants/operations, PKCE authorization URL builder, and `localhost_intercept` redirect server. |
| `Ocaml_abstract_http.Ws` | RFC 6455 WebSocket upgrade, `Opcode`, `State`, `Event`, `Handlers`, sync/async read loops, `send_text`/`send_binary`/`send_async`, `close_frame`. |
| `Ocaml_abstract_http.Sse` | WHATWG Server-Sent Events `State`, `Event`, `Config`, `Handlers`, `sync_read_loop`, and `async_register`. |
| `Ocaml_abstract_http.Log` | Format-string-safe C debug logging (`Log.debug`, `Log.debugf`). |
| `Ocaml_abstract_http.Event_loop` | Reactor event loop (`Auto`, `Kqueue`, `Epoll`, `Select`, `Iocp`, `External_hooks`), FD watchers, and min-heap timers. |
| `Ocaml_abstract_http.Thread_pool` | Native OS `Mutex_handle`, `Cond_handle`, and worker `Pool` (with foreign-thread OCaml runtime auto-registration). |
| `Ocaml_abstract_http.Tls` | Strongly-typed OS thread-local storage (`'a Tls.key`) with optional thread-exit destructors. |
| `Ocaml_abstract_http.Coroutine` | Stackful C coroutines (`init`, `resume`, `yield`, `is_done`) and custom global `Coroutine.Hooks`. |
| `Ocaml_abstract_http.Actor` | Typed `'state Actor.t`, `'msg Actor.Message.key`, `Message_bus.t`, and custom `Actor.Hooks`. |
| `Ocaml_abstract_http.Process` | Child worker processes (`Child.spawn`), `Ipc_pipe`, and binary `Ipc_codec` for `Request.t`/`Response.t`. |
| `Ocaml_abstract_http.Cmp` | `c-multiplatform` modality adapter, `inject_config`, and `Stdlib.Type.Id`-typed UI `Progress_binding`. |
| `Ocaml_abstract_http.Domains` | OCaml 5.5 multicore `Domain` worker pools (`recommended_domains`, `run_pool`, `map_parallel`, `send_batch`). |
| `Ocaml_abstract_http.Effects` | OCaml 5.5 `Effect.Deep` cooperative fiber scheduler (`Await_future`, `Sleep`, `Yield_fiber`, `Effects.run`). |
| `Ocaml_abstract_http.Classes` | OO wrapper hierarchy (`closable`, `resource_base`, `client_obj`, `request_obj`, `response_obj`, `headers_obj`, `cookie_jar_obj`, `event_loop_obj`, `ws_session_obj`, `sse_session_obj`). |
| `Cah_raw` | Low-level static `external` C89 bindings (`ocaml-abstract-http.raw`). |
| `Ocaml_abstract_http_ctypes` | Optional `Ctypes` & `Ctypes.Foreign` bindings (`ocaml-abstract-http-ctypes`). |

---

## Quality Gates & Verification

`ocaml-abstract-http` enforces strict automated quality gates across every OCaml `.ml`/`.mli` file and every ISO C89 `.c`/`.h` file:

1. **100% Documentation Coverage (`make doc-check`):**
   - `dune build @doc` runs `odoc` with `(warnings fatal)`.
   - `doxygen Doxyfile` audits `src/ffi/` and `tests/c/*.h` with `WARN_IF_UNDOCUMENTED = YES`, `WARN_NO_PARAMDOC = YES`, `EXTRACT_PRIVATE = YES`, `EXTRACT_STATIC = YES`, and `WARN_AS_ERROR = YES`.
   - `tools/check_doc_coverage_main.exe` statically verifies that **100.00%** of OCaml files, modules, module types, classes, methods, types, record fields, variant constructors, functions, `@param` tags (including labeled, optional, and `()`), and `@return` tags are documented across `lib/`, `lib_ctypes/`, `tools/`, and `test/`.
2. **100% OCaml & ISO C89 Function, Line, and Branch Test Coverage (`make coverage` & `make c-coverage`):**
   - `bisect_ppx_ng` instruments `lib/`, `lib_ctypes/`, and `tools/`, and `tools/check_coverage_main.exe` enforces `100.00%` line, function, and expression/branch point coverage with zero uninstrumented modules and zero `[@coverage off]` / `BISECT-IGNORE` directives.
   - `scripts/run-c-coverage.sh` compiles `src/ffi/*.c` and `src/ffi/generated/cah_raw_stubs.c` with `--coverage -O0 -g`, executes deterministic `CAH_OCAML_MALLOC` OOM countdown sweeps and loopback protocol tests, and enforces `100.00%` function, line, and branch coverage via `gcovr`.
3. **Strongest Compiler Warnings & Zero-`unwrap` AST Linting (`make lint`):**
   - OCaml compiles under `-w +A-4-40-42-44 -warn-error +A-4-40-42-44 -strict-sequence -strict-formats -short-paths -bin-annot`.
   - ISO C89 compiles under `-std=c89 -pedantic -Wall -Wextra -Werror -Wstrict-prototypes -Wmissing-prototypes -Wold-style-definition -Wdeclaration-after-statement -Wnested-externs -Wshadow -Wpointer-arith`.
   - `tools/check_lint_main.exe` bans `Obj.*`, `%identity`, `Option.get`, `Result.get_ok`, `Result.get_error`, `List.hd`/`tl`/`nth`/`assoc`, `unsafe_get`/`unsafe_set`, library `raise`/`failwith`/`invalid_arg`/`assert`/`exit`, warning/coverage suppressions, and any `.mli` `result` error parameter other than `Error.t`.

### `Makefile` Targets Reference

| Target | Command Action |
| :--- | :--- |
| `make all` | Runs the complete verification suite: `lint`, `regen-ffi-check`, `c-coverage`, and `coverage`. |
| `make bootstrap` | Provisions the repo-local OPAM switch in `_opam/opam-root` when needed. |
| `make build` | Builds the CMake C89 bundle and compiles all OCaml libraries, executables, and tests (`dune build @all`). |
| `make test` | Runs the OCaml loopback test suite (`dune runtest`). |
| `make doc` | Builds `odoc` HTML docs and `doxygen` C89 API docs. |
| `make doc-check` | Runs `make doc` followed by `check_doc_coverage_main.exe` (`100.00%` gate). |
| `make coverage` | Runs `bisect_ppx_ng` tests and verifies `100.00%` OCaml fn/line/branch coverage via `check_coverage_main.exe`. |
| `make c-coverage` | Builds standalone C89 fault-injection tests and verifies `100.00%` C89 fn/line/branch coverage via `gcovr`. |
| `make lint` | Runs `build`, `doc-check`, `fmt-check`, `check_lint_main.exe`, and `clang-format --dry-run --Werror`. |
| `make regen-ffi` | Deterministically regenerates `lib/raw/`, `src/ffi/generated/`, and `lib_ctypes/` via `cdd-c`. |
| `make regen-ffi-check` | Runs `regen-ffi` and verifies zero `git diff` drift on generated bindings. |
| `make fmt` | Formats all OCaml/Dune/OPAM files (`dune build @fmt --auto-promote`) and C89 files (`clang-format -i`). |
| `make shields` | Recomputes doc and test coverage percentages and updates the Shields.io badges in `README.md`. |
| `make clean` | Removes `_build`, `build-dune-c`, `build-c-cov`, `docs/doxygen`, and temporary coverage artifacts. |

---

## Repository Structure

```text
ocaml-abstract-http/
├── .github/workflows/
│   ├── ci.yml                    # Cross-OS/arch build, test, 100% C89/OCaml coverage & FFI drift CI
│   ├── pre-commit.yml            # Full pre-commit + PyPI hook package (100% doc/branch cov) workflow
│   └── release.yml               # Multi-OS + multi-arch binary & SDK release workflow on `v*` tags
├── .pre-commit-config.yaml       # Upstream PyPI + local ocah-precommit format/lint/build/test hooks
├── .pre-commit-hooks.yaml        # Reusable pre-commit hook manifest exported by this repository
├── ARCHITECTURE.md               # System, FFI bridge, concurrency & verification architecture (with Mermaid diagrams)
├── README.md                     # Project overview, quickstart, module catalog & quality gates
├── USAGE.md                      # Exhaustive API manual & cookbook across all 30+ modules
├── CMakeLists.txt                # Top-level CMake configuration locating c-abstract-http & OCaml 5.5 headers
├── Doxyfile                      # Strict Doxygen configuration (WARN_AS_ERROR = YES) for ISO C89 FFI sources
├── Makefile                      # Unified build, test, doc, lint, FFI regen, coverage & shields automation
├── dune                          # Workspace-wide strict compiler & odoc flags (-w +A -warn-error +A)
├── dune-project                  # Package definitions for ocaml-abstract-http & ocaml-abstract-http-ctypes
├── ocaml-abstract-http.opam      # Generated zero-runtime-dependency OPAM manifest
├── ocaml-abstract-http-ctypes.opam # Generated optional Ctypes OPAM manifest
├── pypi_hooks/                   # PyPI package `ocaml-abstract-http-precommit` (format, lint, build, test)
├── scripts/
│   ├── build-c-bundle.sh         # Invoked by Dune to build static/shared C89 foreign archives via CMake
│   ├── package-release.sh        # Assembles & smoke-tests OS+arch release tarballs/zips + SHA-256 digests
│   ├── regen-ffi.sh              # Deterministic dual-mode FFI codegen via cdd-c
│   └── run-c-coverage.sh         # Standalone C89 OOM fault-injection & 100% gcovr gate
├── src/
│   ├── CMakeLists.txt            # Strict ISO C89 flags & static/shared archive bundling rules
│   └── ffi/
│       ├── cah_ocaml_alloc.{h,c}     # Tracked C89 heap wrappers & countdown OOM fault injection
│       ├── cah_ocaml_bridge.{h,c}    # 22 custom_operations boxed handles & binary-safe marshaling
│       ├── cah_ocaml_callbacks.{h,c} # Per-thread runtime lock TLS, global roots & 18 callback trampolines
│       └── generated/
│           └── cah_raw_stubs.{h,c}   # cdd-c generated C89 external & >5-arg bytecode stubs
├── lib/
│   ├── raw/                      # Layer 1A: ocaml-abstract-http.raw (Cah_raw)
│   └── *.{mli,ml}                # Layer 3: Ocaml_abstract_http SDK (29 strongly-typed modules)
├── lib_ctypes/
│   └── ocaml_abstract_http_ctypes.{mli,ml} # Layer 1B: Optional Ctypes & Ctypes.Foreign bindings
├── tools/
│   ├── check_doc_coverage*.{mli,ml}  # 100% OCaml doc & @param/@return coverage verifier
│   ├── check_coverage*.{mli,ml}      # 100% Bisect/Cobertura line, fn & branch coverage verifier
│   ├── check_lint*.{mli,ml}          # Zero-Obj.magic, zero-unwrap, unified-Error.t AST/token linter
│   └── update_shields*.{mli,ml}      # Automated README coverage badge updater
├── test/                         # Ephemeral loopback server & OCaml 5.5 SDK test suite
└── tests/c/                      # Standalone ISO C89 ABI parity, mock OCaml runtime & OOM bridge tests
```

---

## Documentation

- **[ARCHITECTURE.md](ARCHITECTURE.md)** — End-to-end architecture, Mermaid sequence/state/class/flowchart diagrams, C89 custom-block memory layout, multicore domain-lock protocol, and `Stdlib.Type.Id` existential registry design.
- **[USAGE.md](USAGE.md)** — Complete developer guide and copy-pasteable examples for HTTP/1.1–HTTP/3, mTLS/SPKI pinning, cookies, multipart uploads, all 9 OAuth 2.0 flows, WebSockets, SSE, `Raw_transport` custom TLS hooks, `Domains`, `Effects`, all 7 C modalities, OO `Classes`, and `Ocaml_abstract_http_ctypes`.
- **Generated API Reference (`make doc`)** — Builds full HTML documentation for OCaml (`_build/default/_doc/_html/index.html`) via `odoc` and ISO C89 (`docs/doxygen/xml` / HTML) via `doxygen`.

---

## Contributing

1. Every new function, method, type, record field, and variant constructor must carry complete OCamldoc (`@param` for every argument, `@return`) or Doxygen comments (`100%` doc coverage).
2. Every branch, error path, and edge case in both OCaml and ISO C89 must be covered by deterministic offline loopback or fault-injection tests (`100%` test coverage).
3. Never introduce `Obj.magic`, `%identity`, `Option.get`, `Result.get_ok`, `raise`, `failwith`, `assert`, or secondary error types — return `('a, Error.t) result`.
4. Run `make all` and `pre-commit run --all-files` locally before committing.

---

## License

Dual-licensed under your choice of either:

- **Apache License, Version 2.0** ([LICENSE-APACHE](LICENSE-APACHE) or <http://www.apache.org/licenses/LICENSE-2.0>)
- **MIT License** ([LICENSE-MIT](LICENSE-MIT) or <http://opensource.org/licenses/MIT>)
