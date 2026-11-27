# `ocaml-abstract-http` — System & Runtime Architecture

> **Compiler & Runtime Baseline:** OCaml `>= 5.5.0` (Multicore `Domain` + `Effect.Deep`) paired with Strict ISO C89 (`-std=c89 -pedantic -Wall -Wextra -Werror`)
> **Upstream Foundations:** `c-abstract-http` (30 ISO C89 headers & multi-transport networking runtime) and `cdd-c` (CST/IR extractor & dual-mode OCaml 5.5 emitter)
> **Published Packages:** `ocaml-abstract-http` (zero-runtime-dependency static SDK) and `ocaml-abstract-http-ctypes` (optional `Ctypes` / `Ctypes.Foreign` subpackage)

---

## Table of Contents

1. [Executive Overview & Core Architectural Invariants](#1-executive-overview--core-architectural-invariants)
2. [End-to-End Multi-Layer Topology](#2-end-to-end-multi-layer-topology)
3. [Deterministic FFI Extraction & Dual-Mode Codegen Pipeline](#3-deterministic-ffi-extraction--dual-mode-codegen-pipeline)
4. [Hybrid Dune + CMake Foreign Archive Bundling](#4-hybrid-dune--cmake-foreign-archive-bundling)
5. [ISO C89 OCaml 5.5 Runtime Bridge & Boxed Handle Lifecycle](#5-iso-c89-ocaml-55-runtime-bridge--boxed-handle-lifecycle)
6. [Multicore Domain Lock Discipline & Re-Entrant Callback Trampolines](#6-multicore-domain-lock-discipline--re-entrant-callback-trampolines)
7. [Zero-`Obj.magic` Parametric Polymorphism via `Stdlib.Type.Id`](#7-zero-objmagic-parametric-polymorphism-via-stdlibtypeid)
8. [Concurrency Architecture: `Domains`, Algebraic `Effects`, and C Modalities](#8-concurrency-architecture-domains-algebraic-effects-and-c-modalities)
9. [SDK Module Dependency DAG & Object-Oriented Class Hierarchy](#9-sdk-module-dependency-dag--object-oriented-class-hierarchy)
10. [Unified Error Algebra, Binary-Safe Memory Model & Security Hardening](#10-unified-error-algebra-binary-safe-memory-model--security-hardening)
11. [Static Verification, Fault-Injection Testing & Quality Gate Pipeline](#11-static-verification-fault-injection-testing--quality-gate-pipeline)

---

## 1. Executive Overview & Core Architectural Invariants

`ocaml-abstract-http` exports the complete networking, authentication, streaming, and multi-modality execution surface of `c-abstract-http` to OCaml 5.5 while preserving native OS transport integration (`NSURLSession`/`CFNetwork` on macOS/iOS, `WinHTTP`/`WinINet` on Windows, `libcurl`/QUIC engines on POSIX, and raw sockets everywhere).

Every layer of the repository is governed by six non-negotiable engineering invariants:

| Invariant | Enforcement Mechanism | Architectural Consequence |
| :--- | :--- | :--- |
| **Zero External Runtime Dependencies** | `dune-project` (`ocaml-abstract-http` depends solely on `ocaml >= 5.5.0`, `unix`, `threads`, `bigarray`) | Static `external` C89 stubs (`lib/raw` + `src/ffi`) require no `ctypes`, `lwt`, or `eio` runtime dependencies; `ocaml-abstract-http-ctypes` is isolated in an `(optional)` subpackage. |
| **Single Closed Error Sum Type (`Error.t`)** | `lib/error.mli` + `tools/check_lint.exe` (`unified-error-enum` rule across all `.mli` files) | Every fallible function and method across `Ocaml_abstract_http` and `Ocaml_abstract_http_ctypes` returns `('a, Ocaml_abstract_http.Error.t) result` (`27` closed variants across `9` categories). |
| **Zero `unwrap`, Zero Exceptions, Zero `Obj.magic`** | `tools/check_lint.exe` (`no-obj-magic`, `no-unwrap`, `no-unsafe-access`, `no-panic`) + `-w +A -warn-error +A` | Partial standard library calls (`Option.get`, `Result.get_ok`, `List.hd`), exception primitives (`raise`, `failwith`, `invalid_arg`, `assert`), and `%identity`/`Obj.*` casts are statically rejected. |
| **Strict ISO C89 FFI Bridge** | `src/CMakeLists.txt` (`-std=c89 -pedantic -Wall -Wextra -Werror -Wdeclaration-after-statement ...`) | All handwritten and generated C stubs compile cleanly as strict ANSI C89/ISO C90 while interoperating with OCaml 5.5's multicore C runtime (`<caml/mlvalues.h>`, `<caml/threads.h>`). |
| **100% Documentation Coverage** | `odoc` (`(warnings fatal)`), `tools/check_doc_coverage.exe`, and `doxygen Doxyfile` (`WARN_AS_ERROR = YES`) | Every file, module, module type, class, method, record field, variant constructor, C struct/enum/macro, function, `@param`, and `@return` is documented and verified in CI/local builds. |
| **100% Function, Line & Branch Test Coverage** | `bisect_ppx_ng` + `tools/check_coverage.exe` (OCaml) and `gcovr` + `CAH_OCAML_MALLOC` fault injection (C89) | Every OCaml expression point and every ISO C89 function, line, and branch (including OOM rollback paths and foreign-thread registration failures) achieves `100.00%` coverage with zero suppression pragmas. |

---

## 2. End-to-End Multi-Layer Topology

The system is structured into four vertical runtime layers plus an offline/check-time codegen pipeline (`cdd-c`) and a static quality gate suite (`tools/`).

```mermaid
flowchart TD
    subgraph Upstream["Upstream ISO C89 Foundations"]
        CAH["c-abstract-http (30 ISO C89 Headers) — HTTP/1.0-HTTP/3, OAuth2, WS, SSE, 7 Modalities"]
        Transports["Native & Pluggable Transports — NSURLSession, libcurl, WinHTTP, Raw Sockets, QUIC"]
        CDDC["cdd-c FFI Compiler — cdd_ffi_ir_extractor.c + cdd_ffi_emit_ocaml.c"]
        Transports --> CAH
    end

    subgraph Build["CMake Foreign Archive Bundle (build-dune-c)"]
        StaticLib["libc_abstract_http_bundle.a — c-abstract-http + c89stringutils + cfs + FFI objs"]
        SharedLib["dllc_abstract_http_bundle.so / .dylib — Bytecode + Ctypes.Foreign Dl.dlopen"]
        FlagsSexp["c_library_flags.sexp — OS Frameworks & System Link Flags"]
    end

    subgraph Layer1["Layer 1: Deterministic Generated FFI Bindings"]
        L1A["Layer 1A: ocaml-abstract-http.raw — lib/raw/cah_raw.ml + cah_raw_stubs.c"]
        L1B["Layer 1B: ocaml-abstract-http-ctypes (optional) — lib_ctypes/ocaml_abstract_http_ctypes.ml"]
    end

    subgraph Layer2["Layer 2: ISO C89 OCaml 5.5 Runtime Bridge (src/ffi/)"]
        Alloc["cah_ocaml_alloc.c — Heap Wrappers & Countdown OOM Fault Injection"]
        Bridge["cah_ocaml_bridge.c — 22 CahOcamlBox Custom Blocks & Binary Marshaling"]
        Callbacks["cah_ocaml_callbacks.c — TLS Lock State, Global Roots & 18 Trampolines"]
        FfiBridge["lib/ffi_bridge.ml — Lifecycle Guards, Domain Checks & Type.Id Registry"]
        Alloc --> Bridge
        Bridge <--> Callbacks
        Bridge --> FfiBridge
        Callbacks --> FfiBridge
    end

    subgraph Layer3["Layer 3: Idiomatic OCaml 5.5 SDK (Ocaml_abstract_http)"]
        CoreTypes["Foundation Algebra — Error, Result_syntax, Types, Payload"]
        HttpCore["HTTP & Data Containers — Headers, Cookie_jar, Multipart, Config, Cancel_token"]
        ClientLayer["Client, Auth & Batch — Request, Response, Client, Raw_transport, Multi, Future, Auth, Oauth2"]
        StreamLayer["Real-Time Streaming — Ws (RFC 6455), Sse (WHATWG), Log"]
        ModalityLayer["7 C Execution Modalities — Event_loop, Thread_pool, Tls, Coroutine, Actor, Process, Cmp"]
        OCaml5Layer["OCaml 5.5 Native Paradigms — Domains (Multicore), Effects (Effect.Deep), Classes (OO)"]
        CoreTypes --> HttpCore --> ClientLayer
        ClientLayer --> StreamLayer
        ClientLayer --> ModalityLayer
        ModalityLayer --> OCaml5Layer
        StreamLayer --> OCaml5Layer
    end

    subgraph Layer4["Layer 4: Static Quality Gates (tools/ & tests/c/)"]
        Gates["check_doc_coverage, check_coverage, check_lint, update_shields — Doxygen + Bisect + gcovr 100%"]
    end

    CAH -->|"Recursive Header CST Parse"| CDDC
    CAH -->|"Out-of-Source CMake"| StaticLib
    CAH -->|"Out-of-Source CMake"| SharedLib
    CDDC -->|"-l ocaml5"| L1A
    CDDC -->|"-l ocaml"| L1B
    StaticLib --> L1A
    SharedLib --> L1A
    SharedLib --> L1B
    FlagsSexp --> L1A
    L1A --> Bridge
    FfiBridge --> CoreTypes
    CoreTypes -->|"Unified Error.t"| L1B
    OCaml5Layer --> Gates
    L1B --> Gates
```

---

## 3. Deterministic FFI Extraction & Dual-Mode Codegen Pipeline

`scripts/regen-ffi.sh` orchestrates `cdd-c` to parse the umbrella header `c_abstract_http/c_abstract_http.h` recursively across all 30 upstream headers and emit two synchronized OCaml binding surfaces with zero manual drift (verified by `make regen-ffi-check`).

```mermaid
flowchart LR
    Headers["30 Upstream C89 Headers — http_types.h .. cmp_integration.h"] --> Extractor["cdd_ffi_ir_extractor.c — Recursive CST & Macro Evaluator"]

    subgraph IR["Normalized FFI Intermediate Representation"]
        Enums["13 C Enums + Host errno Probes"]
        Structs["26 Non-Opaque Structs — sizeof + offsetof Probes"]
        Funcs["Public C API Signatures — >5-arg Arity & GIL Metadata"]
    end

    Extractor --> Enums
    Extractor --> Structs
    Extractor --> Funcs

    Enums --> Emitter["cdd_ffi_emit_ocaml.c"]
    Structs --> Emitter
    Funcs --> Emitter

    Emitter -->|"Mode: -l ocaml5"| RawML["lib/raw/cah_raw.ml + .mli — Zero-Dep Static Externals"]
    Emitter -->|"Mode: -l ocaml5"| RawC["src/ffi/generated/cah_raw_stubs.h + .c — Native + _bc Bytecode C89 Stubs"]
    Emitter -->|"Mode: -l ocaml"| CtypesML["lib_ctypes/ocaml_abstract_http_ctypes.ml + .mli — Ctypes.Foreign + check_rc Adapter"]

    RawC --> ClangFmt["clang-format --style=LLVM"]
    RawML --> DiffCheck["make regen-ffi-check — git diff --exit-code"]
    ClangFmt --> DiffCheck
    CtypesML --> DiffCheck
```

### Key Codegen Mechanisms

1. **Cross-Platform `<errno.h>` Constant Probes:**
   Upstream `enum c_abstract_http_error` maps six transport/OS error variants directly to host `<errno.h>` macros (`EACCES`, `EEXIST`, `ELOOP`, `ECONNREFUSED`, `EHOSTUNREACH`, `ECANCELED`). Because numeric `errno` values differ across kernels (for example, `ECONNREFUSED` is `61` on Darwin/macOS and `111` on Linux), hardcoding literals in `.ml` would break cross-platform error decoding. Instead, `cdd-c` emits C89 runtime constant probes (`cdd_ocaml_const_c_abstract_http_error_C_ABSTRACT_HTTP_ERR_CONNREFUSED : unit -> int`) evaluated once at module initialization so `Error.of_c_rc` always matches the exact host C ABI.
2. **Automatic Bytecode + Native Arity Trampolines (`> 5` Arguments):**
   OCaml's native calling convention passes arguments directly in registers/stack, whereas the bytecode interpreter (`ocamlc` / `utop`) passes `value *argv, int argn` whenever a C primitive takes more than 5 parameters (such as 6- to 8-argument OAuth 2.0 grant initializers and WebSocket/SSE read loops). Both `cah_raw_stubs.c` and `cah_ocaml_bridge.c` / `cah_ocaml_callbacks.c` provide paired `"<fn>_bc" "<fn>"` entry points so native (`ocamlopt`) and bytecode (`ocamlc`) builds behave identically.
3. **Compile-Time & Runtime ABI Parity Probes:**
   For all **13 C enums** and all **non-opaque C structs** (`HttpHeader`, `HttpHeaders`, `HttpPart`, `HttpParts`, `HttpRequest`, `HttpResponse`, `HttpCookie`, `HttpCookieJar`, `HttpConfig`, `HttpClient`, `HttpFuture`, `HttpMultiRequest`, `c_abstract_http_ws_event`, `c_abstract_http_ws_config`, `c_abstract_http_sse_event`, `c_abstract_http_sse_config`, hook tables, etc.), `Cah_raw` exposes `sizeof_<struct> : unit -> int` and `offsetof_<struct>_<field> : unit -> int` probes cross-checked against `Ctypes` layout descriptors in `tests/c/test_abi_parity.c`.
4. **Standalone Mock Runtime Recompilation (`CDD_OCAML_STUB_STANDALONE`):**
   `scripts/regen-ffi.sh` wraps `<caml/*.h>` includes in `#if defined(CDD_OCAML_STUB_STANDALONE)` guards so `cah_raw_stubs.c`, `cah_ocaml_bridge.c`, and `cah_ocaml_callbacks.c` can also be linked against `tests/c/mock_ocaml_runtime.c` for deterministic C89 OOM countdown sweeps without GC interference.

---

## 4. Hybrid Dune + CMake Foreign Archive Bundling

Dune orchestrates OCaml compilation while delegating C89 compilation, upstream transport configuration, and static/shared library archiving to a hermetic out-of-source CMake build (`lib/raw/dune` -> `scripts/build-c-bundle.sh` -> `build-dune-c/`).

```mermaid
flowchart LR
    DuneRule["lib/raw/dune — foreign_archives c_abstract_http_bundle"] --> Script["scripts/build-c-bundle.sh"]
    Script --> CMake["CMake (build-dune-c) — CMakeLists.txt + src/CMakeLists.txt"]

    subgraph Objects["Compiled Static Archives & PIC Objects"]
        CAHLib["libc-abstract-http.a"]
        StrLib["libc89stringutils.a"]
        CfsLib["libcfs.a"]
        FfiObjs["cah_ocaml_ffi_objs — alloc, bridge, callbacks, raw_stubs"]
    end

    CMake --> CAHLib
    CMake --> StrLib
    CMake --> CfsLib
    CMake --> FfiObjs

    CAHLib --> Bundler["Platform Archive Merger — macOS libtool -static / POSIX ar -M"]
    StrLib --> Bundler
    CfsLib --> Bundler
    FfiObjs --> Bundler

    Bundler --> StaticOut["libc_abstract_http_bundle.a — Linked into ocamlopt binaries"]
    FfiObjs --> SharedLinker["Shared Linker (-fPIC)"]
    CAHLib --> SharedLinker
    SharedLinker --> SharedOut["dllc_abstract_http_bundle.so + libc_abstract_http_bundle.dylib/.so"]
    CMake --> SexpOut["c_library_flags.sexp — Apple Frameworks / WinHTTP / POSIX libcurl"]

    StaticOut --> DuneLib["ocaml-abstract-http.raw"]
    SharedOut --> DuneLib
    SexpOut --> DuneLib
    SharedOut --> CtypesPkg["ocaml-abstract-http-ctypes — Dl.dlopen"]
```

This hybrid design solves three classic multi-library FFI problems:
- **Single Self-Contained Foreign Archive:** Merging `libc-abstract-http.a`, `libc89stringutils.a`, `libcfs.a`, and `cah_ocaml_ffi_objs` into a single `libc_abstract_http_bundle.a` ensures downstream OPAM consumers link one archive without transitive static-archive ordering issues.
- **Bytecode + `Ctypes.Foreign` Compatibility:** Emitting both OCaml's `dllc_abstract_http_bundle.so` stub convention and the host's native `libc_abstract_http_bundle.dylib`/`.so` allows `dune runtest` bytecode runners, `utop`, and `Ocaml_abstract_http_ctypes._open_lib` (`Dl.dlopen`) to load symbols seamlessly.
- **Zero Hardcoded Linker Flags:** Platform-specific frameworks (`Foundation`, `CFNetwork`, `Security` on Apple; `winhttp`, `wininet`, `ws2_32`, `crypt32`, `advapi32` on Windows; `curl`, `pthread`, `dl`, `m` on Linux/BSD) are emitted by CMake into `c_library_flags.sexp` and ingested via `(:include c_library_flags.sexp)`.

---

## 5. ISO C89 OCaml 5.5 Runtime Bridge & Boxed Handle Lifecycle

### `struct CahOcamlBox` Custom-Block Representation

Every C pointer managed by the SDK is encapsulated inside an OCaml `Custom_tag` block (`cah_handle_custom_ops` in `src/ffi/cah_ocaml_bridge.c`) carrying a `struct CahOcamlBox` header:

```c
struct CahOcamlBox {
  unsigned int magic;          /* Active discriminant from enum CahOcamlHandleKind (1..22) */
  volatile int is_closed;      /* 0 while open; 1 once closed or GC-finalized */
  int owner_domain_id;         /* Owning OCaml 5.5 Domain.id integer */
  int c_ptr_owned_by_cah;      /* 1 if outer struct was allocated via CAH_OCAML_* */
  void *c_ptr;                 /* Underlying C struct pointer (NULL once closed) */
  void *aux_root;              /* Optional generational callback/hook auxiliary state */
  void (*aux_free_fn)(void *); /* Optional destructor invoked on aux_root at close */
};
```

Custom operations provide:
- **`cah_handle_finalize`:** Invokes `cah_box_close_internal(box)` if the user dropped a handle without calling `close`, guaranteeing zero C memory, socket, or generational-root leaks.
- **`cah_handle_compare` & `cah_handle_hash`:** Deterministic total ordering and hashing over `(magic, pointer_identity)` so handles never trigger OCaml's `Invalid_argument("compare: abstract value")` runtime trap even if placed in generic containers, while OCaml `.mli` types remain abstract (`type t`).

### Complete Catalog of the 22 `CahOcamlHandleKind` Handle Tags

| Tag ID | `enum CahOcamlHandleKind` | OCaml Box Type (`Ffi_bridge`) | Public SDK Module | Underlying C Type | Releases Lock on Close? |
| :---: | :--- | :--- | :--- | :--- | :---: |
| `1` | `CAH_HDL_CONFIG` | `config_box` | `Config.t` | `struct HttpConfig *` | No |
| `2` | `CAH_HDL_CLIENT` | `client_box` | `Client.t` | `struct HttpClient *` | No |
| `3` | `CAH_HDL_HEADERS` | `headers_box` | `Headers.t` | `struct HttpHeaders *` | No |
| `4` | `CAH_HDL_COOKIE_JAR` | `cookie_jar_box` | `Cookie_jar.t` | `struct HttpCookieJar *` | No |
| `5` | `CAH_HDL_PARTS` | `parts_box` | `Multipart.Parts.t` | `struct HttpParts *` | No |
| `6` | `CAH_HDL_REQUEST` | `request_box` | `Request.t` | `struct HttpRequest *` (+ WS/SSE state) | No |
| `7` | `CAH_HDL_RESPONSE` | `response_box` | `Response.t` | `struct HttpResponse *` | No |
| `8` | `CAH_HDL_RAW_TRANSPORT` | `raw_transport_box` | `Raw_transport.t` | `struct HttpTransportContext *` | No |
| `9` | `CAH_HDL_MULTI` | `multi_box` | `Multi.t` | `struct HttpMultiRequest *` | No |
| `10` | `CAH_HDL_FUTURE` | `future_box` | `Future.t` | `struct HttpFuture *` | No |
| `11` | `CAH_HDL_CANCEL_FLAG` | `cancel_flag_box` | `Cancel_token.t` | `volatile int *` | No |
| `12` | `CAH_HDL_EVENT_LOOP` | `event_loop_box` | `Event_loop.t` | `struct ModalityEventLoop *` | No |
| `13` | `CAH_HDL_MUTEX` | `mutex_box` | `Thread_pool.Mutex_handle.t` | `struct AbstractHttpMutex *` | No |
| `14` | `CAH_HDL_COND` | `cond_box` | `Thread_pool.Cond_handle.t` | `struct AbstractHttpCond *` | No |
| `15` | `CAH_HDL_THREAD_POOL` | `thread_pool_box` | `Thread_pool.Pool.t` | `struct AbstractHttpThreadPool *` | **Yes** (joins worker threads) |
| `16` | `CAH_HDL_TLS_KEY` | `tls_key_box` | `'a Tls.key` | `struct AbstractHttpTlsKey *` | No |
| `17` | `CAH_HDL_COROUTINE` | `coroutine_box` | `Coroutine.t` | `struct AbstractHttpCoroutine *` | **Yes** (joins coroutine thread) |
| `18` | `CAH_HDL_MESSAGE_BUS` | `message_bus_box` | `Actor.Message_bus.t` | `struct AbstractHttpMessageBus *` | No |
| `19` | `CAH_HDL_ACTOR` | `actor_box` | `'state Actor.t` | `struct AbstractHttpActor *` (bus-owned) | No |
| `20` | `CAH_HDL_PROCESS` | `process_box` | `Process.Child.t` | `struct AbstractHttpProcess *` | **Yes** (`waitpid` / `WaitForSingleObject`) |
| `21` | `CAH_HDL_IPC_PIPE` | `ipc_pipe_box` | `Process.Ipc_pipe.t` | `struct AbstractHttpIpcPipe *` | No |
| `22` | `CAH_HDL_CMP_BINDING` | `cmp_binding_box` | `Cmp.Progress_binding.t` | `struct CmpProgressBinding *` | No |

### Deterministic Handle State Machine

```mermaid
stateDiagram-v2
    [*] --> Unallocated
    Unallocated --> Open : create / init (rc == 0, magic = CAH_HDL_*, is_closed = 0)
    Unallocated --> AllocationError : OOM or invalid spec -> Error Out_of_memory or Invalid_value

    state Open {
        [*] --> Ready
        Ready --> DomainChecked : Ffi_bridge.ensure_domain_open
        DomainChecked --> Ready : Owner domain matches -> execute C call
        DomainChecked --> DomainRejected : Foreign domain -> Error Domain_violation
        Ready --> AuxAttached : Attach callbacks / WS / SSE via cah_box_set_aux
        AuxAttached --> Ready : Replace or detach callbacks -> prior aux_free_fn invoked
    }

    Open --> Closed : Explicit Module.close or with_* bracket (is_closed = 1, c_ptr = NULL)
    Open --> Closed : OCaml GC Finalizer cah_handle_finalize when unreachable

    Closed --> Closed : Subsequent close() -> Idempotent Ok () (zero double-free)
    Closed --> UseAfterCloseRejected : Any operation on closed handle -> Error Closed_handle
```

Notice why `CAH_HDL_THREAD_POOL`, `CAH_HDL_COROUTINE`, and `CAH_HDL_PROCESS` release the OCaml 5.5 runtime lock inside `cah_box_close_internal`: joining worker threads or waiting on a child process may block until an in-flight C callback finishes acquiring the domain lock. Releasing the runtime lock prior to joining prevents lock-inversion deadlocks.

---

## 6. Multicore Domain Lock Discipline & Re-Entrant Callback Trampolines

`c-abstract-http` exposes **18 distinct callback and hook interfaces** (request `on_chunk`, `read_chunk`, `on_progress`; batch `http_multi_progress_cb`; WebSocket `on_message`, `on_error`, `on_close`; SSE `on_event`, `on_error`, `on_close`; event-loop FD & timer callbacks; external `HttpLoopHooks`; `AbstractHttpThreadPool` tasks & external push hooks; `AbstractHttpTlsKey` thread-exit destructors; `AbstractHttpCoroutine` entries & hooks; `AbstractHttpActor` handlers & hooks; `AbstractHttpProcessHooks`; `HttpRawTlsHooks`; and `CmpProgressBinding` UI/framework hooks).

Because callbacks can fire from **three different thread contexts**:
1. **Synchronous Re-Entrant Same-Thread** (e.g., an external event-loop hook called while OCaml still holds the domain lock),
2. **Blocking Same-Thread After Lock Release** (e.g., `Client.send`, `Ws.sync_read_loop`, or `Event_loop.run` after `caml_release_runtime_system()`), or
3. **Foreign C Worker Thread** (e.g., `pthread` worker inside `AbstractHttpThreadPool`, Apple `NSURLSession` GCD queue, or `Coroutine` thread that OCaml never spawned),

`src/ffi/cah_ocaml_callbacks.c` maintains a **per-OS-thread TLS state machine** (`pthread_key_t` on POSIX, `TlsAlloc` on Windows):

```mermaid
stateDiagram-v2
    [*] --> CAH_LOCK_UNREGISTERED : Fresh OS / C pthread or GCD worker (TLS = 0)
    [*] --> CAH_LOCK_HELD : OCaml-created Domain / Thread entering C stub (cah_runtime_mark_held)

    CAH_LOCK_HELD --> CAH_LOCK_RELEASED : cah_runtime_release() -> caml_release_runtime_system()
    CAH_LOCK_RELEASED --> CAH_LOCK_HELD : cah_runtime_acquire() -> caml_acquire_runtime_system()

    CAH_LOCK_HELD --> CAH_LOCK_HELD : Re-entrant C-to-OCaml callback -> cah_cb_enter_ocaml() sees HELD (no-op)

    CAH_LOCK_RELEASED --> CAH_LOCK_HELD : Callback on released thread -> caml_acquire_runtime_system()
    CAH_LOCK_UNREGISTERED --> CAH_LOCK_HELD : Callback on foreign C thread -> caml_c_thread_register() + acquire

    CAH_LOCK_RELEASED --> [*] : Foreign pthread exits -> cah_foreign_thread_dtor -> caml_c_thread_unregister()
```

### End-to-End Blocking I/O + Callback Trampoline Sequence

```mermaid
sequenceDiagram
    autonumber
    participant App as "OCaml 5.5 Caller"
    participant SDK as "Request / Client (lib/)"
    participant Bridge as "cah_ocaml_bridge.c"
    participant CB as "cah_ocaml_callbacks.c"
    participant CAH as "c-abstract-http Transport"

    App->>SDK: Request.set_on_chunk (Some fn) req
    SDK->>CB: cah_ocaml_request_set_on_chunk(req_box, wire_closure)
    CB->>CB: cah_cb_slot_init + caml_register_generational_global_root
    CB-->>SDK: rc = 0 (Ok ())

    App->>SDK: Client.send req cli
    SDK->>Bridge: ensure_domain_open(cli); cah_ocaml_client_send(dom, cli_box, req_box)
    Bridge->>CB: cah_runtime_release() (TLS = RELEASED, caml_release_runtime_system)
    Bridge->>CAH: http_client_send(cli, req, &resp)

    loop Each incoming HTTP body chunk
        CAH->>CB: cah_on_chunk_trampoline(user_data, chunk_ptr, chunk_len)
        CB->>CB: cah_cb_enter_ocaml(&prev_state) (register foreign thread if needed + acquire lock)
        CB->>App: caml_callback_exn(slot->closure, bytes_copy)
        alt Callback returns Ok ()
            App-->>CB: Ok 0
            CB->>CB: cah_cb_leave_ocaml(prev_state) (caml_release_runtime_system)
            CB-->>CAH: C_ABSTRACT_HTTP_SUCCESS (0)
        else Callback returns Error err or raises exn
            App-->>CB: Error (c_rc, detail) or exception result
            CB->>CB: slot->aborted = 1; record callback_name and error_detail
            CB->>CB: cah_cb_leave_ocaml(prev_state)
            CB-->>CAH: Non-zero abort_rc (halts transfer cleanly)
        end
    end

    CAH-->>Bridge: Final C rc
    Bridge->>CB: cah_runtime_acquire() (caml_acquire_runtime_system, TLS = HELD)
    Bridge-->>SDK: (rc, resp_box_opt)
    SDK->>CB: Request.take_callback_error req
    CB-->>SDK: Some ("Request.on_chunk", detail) or None
    SDK-->>App: Ok resp OR Error (Callback_failed { callback; detail })
```

**Exception Containment Guarantee:** Every trampoline invokes OCaml exclusively via `caml_callback_exn` / `caml_callback2_exn` / `caml_callback3_exn` / `caml_callbackN_exn`. Uncaught OCaml exceptions are never allowed to unwind across ISO C89 stack frames (`longjmp` over C frames would corrupt C mutexes, sockets, and `NSURLSession`/`libcurl` state); instead, `Is_exception_result` captures `caml_format_exception(Extract_exception(res))` into `slot->error_detail`, returns a clean C error code to `c-abstract-http`, and surfaces `Error (Callback_failed { callback; detail })` once control returns to OCaml.

---

## 7. Zero-`Obj.magic` Parametric Polymorphism via `Stdlib.Type.Id`

Several C subsystems store arbitrary caller pointers inside `void *` slots:
- `c_abstract_http_tls.h`: OS thread-local storage (`abstract_http_tls_set(key, void *value)` / `abstract_http_tls_get(key)`).
- `actor.h`: Actor state (`void *state`) and message payloads (`const void *payload`).
- `http_raw.h` / `http_ws.h`: Custom OCaml TLS session state (`void **out_session`) inside `struct HttpRawTlsHooks`.
- `cmp_integration.h`: Typed UI widget (`void *ui_component`) and framework context (`void *user_data`) inside `struct CmpProgressBinding`.

Rather than casting OCaml values to/from `void *` with `Obj.magic` (which violates type safety and breaks under OCaml 5's multicore moving GC), `Ffi_bridge.Registry` implements an **existential GADT slot table** keyed by `Stdlib.Type.Id.t`:

```ocaml
type packed =
  | Pack : 'a Type.Id.t * 'a -> packed
```

```mermaid
flowchart LR
    subgraph OCamlTyped["Typed OCaml Caller ('a)"]
        Key["'a Tls.key / 'a Actor.Message.key — carries witness : 'a Type.Id.t"]
        ValIn["Typed Value (v : 'a)"]
        ValOut["Verified Result — Ok (Some v) or Error Type_witness_mismatch"]
    end

    subgraph Registry["Ffi_bridge.Registry (Mutex-Protected)"]
        Table["(int, packed) Hashtbl.t — slot_id -> Pack (stored_id, v)"]
        Proof["Type.Id.provably_equal id stored_id : ('a, 'b) Type.eq option"]
        Table --> Proof
    end

    subgraph CWorld["ISO C89 Layer (void * / uintptr_t)"]
        CSlot["C void * field stores (void *)(uintptr_t)slot_id — GC-immune integer"]
    end

    Key -->|"Registry.alloc id v"| Table
    ValIn -->|"Pack (id, v)"| Table
    Table -->|"slot_id : int (>= 1)"| CSlot
    CSlot -->|"slot_id : int"| Table
    Proof -->|"Some Type.Equal -> v : 'a; None -> Type_witness_mismatch"| ValOut
```

This pattern provides three simultaneous guarantees:
1. **Complete Static & Runtime Type Soundness:** Extracting a value proves `('a, 'b) Type.eq` via `Stdlib.Type.Id.provably_equal`; mismatched witnesses deterministically return `Error (Type_witness_mismatch { resource; slot_id })` without memory unsafety.
2. **Multicore Moving-GC Immunity:** C code only ever holds an integer `slot_id` encoded as `(void *)(uintptr_t)slot_id`, while the actual OCaml value lives inside an OCaml `Hashtbl.t` traced naturally by the OCaml 5.5 minor and major collectors.
3. **Deterministic Slot Reclamation:** Closing a `Tls.key`, `Actor.Message_bus.t`, `Raw_transport.t`, or `Cmp.Progress_binding.t` removes all owned `slot_id` entries from `Ffi_bridge.Registry`.

---

## 8. Concurrency Architecture: `Domains`, Algebraic `Effects`, and C Modalities

`ocaml-abstract-http` uniquely unifies **OCaml 5.5's two native concurrency primitives** (`Domain` parallelism and `Effect.Deep` fibers) with **all 7 C execution modalities** in `c-abstract-http`.

### Concurrency Model Selection Matrix

| Concurrency Model | Primary Module(s) | OS Threads / Processes | Handle Sharing Model | Best Suited For |
| :--- | :--- | :--- | :--- | :--- |
| **Blocking Synchronous** | `Client`, `Ws`, `Sse` | Calling thread (releases OCaml domain lock during I/O) | Single-domain `Client.t` | CLI tools, scripts, straightforward sequential pipelines |
| **OCaml 5.5 Multicore `Domains`** | `Domains` (`run_pool`, `map_parallel`, `send_batch`) | `N` parallel OCaml 5.5 `Domain`s | One domain-local `Client.t` per worker; pure `request_spec` / `Response.snapshot` cross domains | CPU + I/O parallel batch scraping, parallel API fan-out across cores |
| **OCaml 5.5 Algebraic `Effects`** | `Effects` + `Event_loop` + `Multi` / `Future` | Single domain + non-blocking reactor (`kqueue`/`epoll`/`select`/`IOCP`) | Cooperative fibers sharing one `Event_loop.t` | Direct-style async I/O (`await_future`, `sleep`, `yield_fiber`) with zero monadic callback nesting and zero external fiber libraries |
| **C Event Loop (`Async`)** | `Event_loop`, `Ws.async_connect`, `Sse.async_register` | Reactor thread (`kqueue`, `epoll`, `select`, `IOCP`, or `External_hooks`) | Reactor-driven callbacks | Integrating with custom file descriptors, timers, or embedding into an existing host event loop |
| **C Worker Thread Pool** | `Thread_pool.Pool`, `Mutex_handle`, `Cond_handle` | `N` native C `pthread` / Win32 threads | Foreign C workers auto-register with OCaml 5.5 runtime | Offloading work onto C-managed OS thread pools or external C executors |
| **C Stackful Coroutines** | `Coroutine` | Dedicated stackful/pthread coroutine contexts | Cooperative `resume` / `yield` | Interoperating with C greenthread / coroutine schedulers |
| **C Actor & Message Bus** | `Actor`, `Actor.Message_bus` | Message-bus driven | Typed `'state Actor.t` mailboxes + `'msg Actor.Message.t` envelopes | State-isolated actor pipelines and `MODALITY_MESSAGE_PASSING` clients |
| **C Multiprocess + IPC** | `Process.Child`, `Ipc_pipe`, `Ipc_codec` | Separate OS child processes + anonymous pipes | Wire-serialized `Request.t` / `Response.t` frames | Address-space isolation and privilege-separated HTTP workers |
| **`c-multiplatform` (`CMP`)** | `Cmp` | Adapts all 6 `Cmp_modality.t` modes | Typed UI `Progress_binding.t` | Binding HTTP progress & cancellation directly to cross-platform UI widgets |

### `Effects.run` Algebraic Effect Scheduler Sequence

`lib/effects.ml` implements a self-contained OCaml 5.5 deep effect handler (`Effect.Deep.match_with`) that multiplexes arbitrary numbers of direct-style fibers onto `Event_loop.t`:

```mermaid
sequenceDiagram
    autonumber
    participant Caller as "Application"
    participant Sched as "Effects.run (Effect.Deep)"
    participant ReadyQ as "Ready Queue & Wait Lists"
    participant Fut as "Future.t"
    participant Loop as "Event_loop.t (kqueue/epoll)"

    Caller->>Sched: Effects.run loop [fiber_1; fiber_2]
    Sched->>ReadyQ: Enqueue initial continuations for fiber_1, fiber_2

    loop Drive until ReadyQ, waiting_futures, and pending_timers are empty
        Sched->>ReadyQ: Drain ReadyQ (Effect.Deep.match_with / continue k)
        alt Fiber performs Yield_fiber
            ReadyQ->>ReadyQ: Capture continuation k -> push back of ReadyQ
        else Fiber performs Sleep(timeout)
            ReadyQ->>Loop: Event_loop.add_timer ~timeout (enqueue k on expiry)
            ReadyQ->>ReadyQ: incr pending_timers
        else Fiber performs Await_future(fut)
            ReadyQ->>ReadyQ: Append (fut, continue k) to waiting_futures
        else Fiber returns Ok v / Error e (or raises exn)
            ReadyQ->>Sched: Record outcome.(idx) (exn -> Error Callback_failed)
        end

        Sched->>Fut: Future.poll on each (fut, resume) in waiting_futures
        alt Poll returns Completed resp
            Fut-->>Sched: Response.with_response resp Response.to_snapshot
            Sched->>ReadyQ: Enqueue (fun () -> resume (Ok snapshot))
        else Poll returns Pending
            Fut-->>Sched: Keep in waiting_futures
        end

        opt ReadyQ empty AND (waiting_futures <> [] OR pending_timers > 0)
            Sched->>Loop: Event_loop.tick loop (single non-blocking reactor step)
            Loop-->>ReadyQ: Fire expired timer callbacks / advance socket readiness
        end
    end

    Sched-->>Caller: Ok [result_1; result_2] (or first Error.t)
```

### Multicore Domain-Affinity Safety (`Domains`)

Transport handles such as `Client.t` own mutable connection pools and backend state (`NSURLSession`, `CURL *`, socket tables) that are intentionally bound to the OCaml 5.5 domain that created them (`owner_domain_id`).
- If user code accidentally passes a `Client.t` to another `Domain` and invokes `Client.send`, `Ffi_bridge.ensure_domain_open` compares `Ffi_bridge.current_domain_id ()` against `box_owner_domain` and immediately returns `Error (Domain_violation { expected_domain; actual_domain })` with zero data races.
- `Domains.run_pool`, `Domains.map_parallel`, and `Domains.send_batch` satisfy domain affinity by construction: `Client.with_global` reference-counts global transport initialization under a `Mutex.t`, and each spawned `Domain` allocates its own scoped `Client.with_client` worker instance while exchanging immutable `Domains.request_spec` inputs and `Response.snapshot` outputs.

---

## 9. SDK Module Dependency DAG & Object-Oriented Class Hierarchy

### Internal Module Dependency Graph (`lib/`)

OCaml forbids cyclic module dependencies; `lib/` is organized as a strict bottom-up Directed Acyclic Graph culminating in the public facade `Ocaml_abstract_http`:

```mermaid
flowchart TD
    CahRaw["Cah_raw (lib/raw)"]
    Error["Error"]
    ResSyn["Result_syntax"]
    Types["Types"]
    Payload["Payload"]
    FfiBridge["Ffi_bridge (+ Registry)"]

    Error --> ResSyn
    Error --> Types
    Error --> Payload
    Error --> FfiBridge
    Payload --> FfiBridge
    CahRaw -.->|"ABI Constants & Raw Stubs"| Error

    Headers["Headers"]
    CookieJar["Cookie_jar"]
    Multipart["Multipart"]
    CancelTok["Cancel_token"]

    FfiBridge --> Headers
    FfiBridge --> CookieJar
    FfiBridge --> Multipart
    FfiBridge --> CancelTok
    Types --> Headers
    Types --> Multipart
    Payload --> Multipart

    Config["Config"]
    Request["Request"]
    Response["Response"]
    Future["Future"]
    EventLoop["Event_loop"]

    CookieJar --> Config
    Types --> Config
    Payload --> Config
    Multipart --> Request
    CancelTok --> Request
    Types --> Response
    Payload --> Response
    Response --> Future
    Types --> EventLoop
    FfiBridge --> EventLoop

    Client["Client"]
    RawTrans["Raw_transport"]
    Multi["Multi"]
    Auth["Auth"]
    Oauth2["Oauth2"]
    Ws["Ws"]
    Sse["Sse"]
    Log["Log"]

    Config --> Client
    Request --> Client
    Response --> Client
    EventLoop --> Client
    Config --> RawTrans
    EventLoop --> RawTrans
    Future --> RawTrans
    Client --> Multi
    Future --> Multi
    Request --> Auth
    Request --> Oauth2
    Types --> Oauth2
    Client --> Ws
    RawTrans --> Ws
    Client --> Sse

    ThreadPool["Thread_pool"]
    TlsMod["Tls"]
    Coroutine["Coroutine"]
    Actor["Actor"]
    Process["Process"]
    Cmp["Cmp"]

    Client --> ThreadPool
    FfiBridge --> TlsMod
    FfiBridge --> Coroutine
    Client --> Actor
    Request --> Process
    Response --> Process
    Config --> Cmp
    Request --> Cmp

    Domains["Domains"]
    Effects["Effects"]
    Classes["Classes"]
    Facade["Ocaml_abstract_http"]

    Client --> Domains
    EventLoop --> Effects
    Future --> Effects
    Client --> Classes
    Headers --> Classes
    CookieJar --> Classes
    Ws --> Classes
    Sse --> Classes

    Domains --> Facade
    Effects --> Facade
    Classes --> Facade
    ThreadPool --> Facade
    TlsMod --> Facade
    Coroutine --> Facade
    Actor --> Facade
    Process --> Facade
    Cmp --> Facade
    Multi --> Facade
    Auth --> Facade
    Oauth2 --> Facade
    Log --> Facade
```

### Object-Oriented Class Layer (`Ocaml_abstract_http.Classes`)

For codebases that prefer object-oriented encapsulation and structural subtyping (`#Classes.closable`), `lib/classes.ml` wraps the functional handles in strongly-typed OCaml classes sharing a common `closable` class type and `resource_base` virtual base class:

```mermaid
classDiagram
    class closable {
        <<interface>>
        +is_closed() bool
        +close() Result~unit, Error_t~
    }

    class resource_base {
        <<abstract>>
        +is_closed()* bool
        +close()* Result~unit, Error_t~
    }

    class headers_obj {
        +raw_handle() Headers_t
        +add(name, value) Result~unit, Error_t~
        +add_raw(key, value) Result~unit, Error_t~
        +get(name) Result~string_option, Error_t~
        +remove(name) Result~unit, Error_t~
        +count() Result~int, Error_t~
        +to_list() Result~header_list, Error_t~
    }

    class cookie_jar_obj {
        +raw_handle() Cookie_jar_t
        +set(name, value) Result~unit, Error_t~
        +get(name) Result~string_option, Error_t~
        +parse_set_cookie(raw) Result~unit, Error_t~
        +build_header(request_url_opt, unit) Result~string_option, Error_t~
        +count() Result~int, Error_t~
        +cookies() Result~cookie_list, Error_t~
    }

    class request_obj {
        +raw_handle() Request_t
        +url() Result~string_option, Error_t~
        +set_url(url) Result~unit, Error_t~
        +method_() Result~Method_t, Error_t~
        +set_method(m) Result~unit, Error_t~
        +add_header(name, value) Result~unit, Error_t~
        +header(name) Result~string_option, Error_t~
        +headers() Result~header_list, Error_t~
        +set_body(payload) Result~unit, Error_t~
        +body_length() Result~int, Error_t~
    }

    class response_obj {
        +raw_handle() Response_t
        +status() Result~Status_code_t, Error_t~
        +is_success() Result~bool, Error_t~
        +header(name) Result~string_option, Error_t~
        +headers_list() Result~header_list, Error_t~
        +body_string() Result~string, Error_t~
        +body_bytes() Result~bytes, Error_t~
        +to_snapshot() Result~snapshot, Error_t~
    }

    class event_loop_obj {
        +raw_handle() Event_loop_t
        +backend() Result~Backend_t, Error_t~
        +run() Result~unit, Error_t~
        +tick() Result~unit, Error_t~
        +stop() Result~unit, Error_t~
        +wakeup() Result~unit, Error_t~
        +add_timer(timeout, cb) Result~Timer_id_t, Error_t~
        +cancel_timer(timer_id) Result~unit, Error_t~
    }

    class client_obj {
        +raw_handle() Client_t
        +base_url() Result~string_option, Error_t~
        +set_base_url(url_opt) Result~unit, Error_t~
        +attach_loop(loop_opt) Result~unit, Error_t~
        +send_obj(req_obj) Result~response_obj, Error_t~
        +get(headers_opt, cancel_opt, url) Result~snapshot, Error_t~
        +post(headers_opt, body_opt, cancel_opt, url) Result~snapshot, Error_t~
    }

    class ws_session_obj {
        +init(config_opt, unit) Result~unit, Error_t~
        +sync_read_loop(cancel_opt, handlers, unit) Result~unit, Error_t~
        +send_text(text) Result~unit, Error_t~
        +send_binary(payload) Result~unit, Error_t~
        +close_frame(status_code_opt, unit) Result~unit, Error_t~
    }

    class sse_session_obj {
        +init(config_opt, unit) Result~unit, Error_t~
        +sync_read_loop(cancel_opt, handlers, unit) Result~unit, Error_t~
        +async_register(handlers) Result~unit, Error_t~
    }

    closable <|.. resource_base
    resource_base <|-- headers_obj
    resource_base <|-- cookie_jar_obj
    resource_base <|-- request_obj
    resource_base <|-- response_obj
    resource_base <|-- event_loop_obj
    resource_base <|-- client_obj
    resource_base <|-- ws_session_obj
    resource_base <|-- sse_session_obj
    client_obj --> event_loop_obj : attach_loop
    client_obj --> request_obj : send_obj
    client_obj --> response_obj : returns
```

---

## 10. Unified Error Algebra, Binary-Safe Memory Model & Security Hardening

### Single Closed Error Sum Type (`Error.t`)

Every error across both `ocaml-abstract-http` and `ocaml-abstract-http-ctypes` is represented by:

```ocaml
type t = {
  kind : kind;            (* Closed 27-variant discriminant *)
  operation : string;     (* Originating C or OCaml function name *)
  detail : string option; (* Optional contextual diagnostic *)
}
```

| `Error.category` (`9`) | `Error.kind` Variants (`27` Total: `19` C Codes + `8` SDK/FFI Variants) | Retryable (`Error.is_retryable`)? |
| :--- | :--- | :---: |
| `Transport` | `Io` (`-3`), `Syscall` (`-6`), `Connection_refused` (`ECONNREFUSED`), `Host_unreachable` (`EHOSTUNREACH`), `Unknown_c_code { code }` | `Io`, `Syscall`, `Connection_refused`, `Host_unreachable`: **Yes** |
| `Protocol` | `Not_supported` (`-4`), `Ws_framing` (`-1001`), `Ws_handshake` (`-1002`), `Ws_closed` (`-1005`), `Sse_parse` (`-1003`), `Redirect_loop` (`ELOOP`), `Message_too_large` (`90`) | No |
| `Tls_or_auth` | `Access_denied` (`EACCES`) | No |
| `Timeout_err` | `Timeout` (`-5`) | **Yes** |
| `Memory` | `Out_of_memory` (`-2`), `Sse_oom` (`-1004`) | No |
| `Validation` | `Invalid_argument` (`-1`), `Null_pointer { parameter }`, `Invalid_value { field; reason }`, `Buffer_bounds { offset; length; capacity }` | No |
| `Lifecycle` | `Already_exists` (`EEXIST`), `Closed_handle { resource }`, `Dynamic_symbol_missing { library; symbol }` | No |
| `Concurrency` | `Callback_failed { callback; detail }`, `Type_witness_mismatch { resource; slot_id }`, `Domain_violation { expected_domain; actual_domain }` | No |
| `Canceled_err` | `Canceled` (`ECANCELED`) | No |

### Binary-Safe Zero-Truncation Payloads & Injection Defenses

1. **Embedded `NUL` (`\x00`) Preservation:**
   HTTP bodies, multipart file uploads, WebSocket binary frames, in-memory DER/PEM CA bundles (`Config.ca_buffer`), and IPC frames never use `strlen()` in `cah_ocaml_bridge.c`. Instead, `Payload.t` (`Empty`, `String`, `Bytes_slice`, `Bigstring_slice`) passes explicit `(ptr, offset, length)` bounds using `caml_string_length` and `Caml_ba_data_val`, preserving arbitrary `\x00` bytes end-to-end.
2. **GC-Safe C Heap Staging Across Blocking Calls:**
   OCaml `string` and `bytes` blocks live on the movable OCaml 5.5 heap and must never be read by C after `caml_release_runtime_system()`. Bridge setters copy payload slices into `CAH_OCAML_MALLOC`-managed buffers owned by `HttpRequest` / `HttpConfig` while holding the domain lock, then release the lock for network I/O.
3. **RFC 9110 Header & Cookie Injection Prevention:**
   - `Types.Header_name.of_string` validates that every byte is a legal RFC 9110 Section 5.1 `tchar` token character.
   - `Ffi_bridge.ensure_no_crlf_nul` rejects `\r`, `\n`, and `\x00` in header values, cookie names/values, and auth tokens before any C call, eliminating CRLF header-splitting and NUL-truncation vulnerabilities.
   - `Auth.set_basic_credentials` rejects `:` inside usernames per RFC 7617.
4. **Format-String Hardening:**
   `Log.debug` never passes user text as the format string to C variadic `c_abstract_http_log_debug(const char *fmt, ...)`; the C stub always invokes `c_abstract_http_log_debug("%s", msg)`.

---

## 11. Static Verification, Fault-Injection Testing & Quality Gate Pipeline

Running `make all` executes a multi-stage verification pipeline across both OCaml 5.5 and ISO C89:

```mermaid
flowchart LR
    MakeAll["make all"] --> Lint["make lint"]
    MakeAll --> RegenCheck["make regen-ffi-check"]
    MakeAll --> CCov["make c-coverage"]
    MakeAll --> OCamlCov["make coverage"]

    subgraph Stage1["1. Static Typing, Formatting & 100% Docs"]
        Build["dune build @all — -w +A -warn-error +A"]
        Odoc["dune build @doc — odoc fatal warnings"]
        Dox["doxygen Doxyfile — WARN_AS_ERROR = YES"]
        DocGate["check_doc_coverage.exe — 100% file/mod/type/fn/@param/@return"]
        AstLint["check_lint.exe — Zero Obj.magic / unwrap / panic; Single Error.t"]
        Fmt["dune build @fmt + clang-format --Werror"]
        Build --> Odoc --> Dox --> DocGate --> AstLint --> Fmt
    end

    subgraph Stage2["2. FFI Determinism"]
        Regen["scripts/regen-ffi.sh + git diff --exit-code"]
    end

    subgraph Stage3["3. ISO C89 100% Fn/Line/Branch Coverage"]
        MockRun["mock_ocaml_runtime.c + mock_loopback_server.c"]
        OomSweep["CAH_OCAML_MALLOC Countdown OOM & Thread-Reg Sweeps"]
        Gcovr["gcovr --filter src/ffi/ — 100.00% fn, line & branch"]
        MockRun --> OomSweep --> Gcovr
    end

    subgraph Stage4["4. OCaml 5.5 100% Fn/Line/Branch Coverage"]
        Bisect["dune runtest --instrument-with bisect_ppx_ng"]
        CovGate["check_coverage.exe — Cobertura XML + Bisect 100.00%"]
        Bisect --> CovGate
    end

    Lint --> Stage1
    RegenCheck --> Stage2
    CCov --> Stage3
    OCamlCov --> Stage4
```

### Deterministic ISO C89 OOM & Fault-Injection Harness (`tests/c/`)

Achieving `100.00%` branch coverage in C FFI glue code is notoriously difficult when relying on a live garbage collector because `malloc`/`calloc`/`realloc` and `caml_c_thread_register` rarely fail under normal conditions. `ocaml-abstract-http` solves this cleanly via `src/ffi/cah_ocaml_alloc.h` and `tests/c/mock_ocaml_runtime.c`:
1. Every heap allocation in `src/ffi/` and `src/ffi/generated/cah_raw_stubs.c` routes through `CAH_OCAML_MALLOC` / `CAH_OCAML_CALLOC` / `CAH_OCAML_REALLOC` / `CAH_OCAML_FREE`.
2. In `OCAH_ENABLE_C_COVERAGE=ON` builds (`scripts/run-c-coverage.sh`), `CAH_OCAML_TEST_FAULT_INJECT` arms `cah_ocaml_test_set_fail_after(k)` for `k = 1, 2, 3, ...` until an operation succeeds, exercising every intermediate OOM rollback branch and verifying `cah_ocaml_test_live_allocs() == 0` (zero memory leaks on partial construction failure).
3. `cah_ocaml_test_set_thread_reg_fail(1)` deterministically exercises the `caml_c_thread_register() == 0` failure branch inside `cah_cb_enter_ocaml`.
4. `tests/c/mock_loopback_server.c` (also bound into OCaml tests via `test/loopback_server.ml`) binds ephemeral `127.0.0.1:0` sockets speaking HTTP/1.1, chunked transfer encoding, OAuth 2.0 redirects, RFC 6455 WebSocket upgrades/frames, and `text/event-stream` SSE streams completely offline with zero external network flakiness.
