(** Strongly-typed HTTP client & TLS configuration covering all 30 fields of
    C [struct HttpConfig]. *)

(** Immutable pure OCaml specification of all 30 [HttpConfig] settings. *)
type spec = {
  timeout : Types.Timeout_ms.t;  (** Overall request timeout (`0ms` = transport default). *)
  connect_timeout : Types.Timeout_ms.t;  (** TCP/QUIC connection timeout. *)
  read_timeout : Types.Timeout_ms.t;  (** Socket/stream read timeout. *)
  write_timeout : Types.Timeout_ms.t;  (** Socket/stream write timeout. *)
  verify_peer : bool;  (** Verify server X.509 certificate chain (`true` by default). *)
  verify_host : bool;  (** Verify server SAN / CN hostname (`true` by default). *)
  follow_redirects : bool;  (** Automatically follow `3xx` HTTP redirects. *)
  user_agent : string option;  (** Optional custom [User-Agent] header string. *)
  proxy_url : string option;  (** Optional HTTP/SOCKS proxy URL. *)
  proxy_username : string option;  (** Optional proxy Basic auth username. *)
  proxy_password : string option;  (** Optional proxy Basic auth password. *)
  retry_count : int;  (** Maximum automatic retries on transient failures (`>= 0`). *)
  retry_policy : Types.Retry_policy.t;  (** Retry backoff schedule. *)
  cookie_jar : Cookie_jar.t option;  (** Optional shared persistent cookie jar. *)
  modality : Types.Modality.t;  (** Execution concurrency modality. *)
  min_threads : int;  (** Minimum worker threads for [Thread_pool] (`>= 0`). *)
  max_threads : int;  (** Maximum worker threads for [Thread_pool] (`>= 0`). *)
  versions : Types.Http_version.Set.t;  (** Allowed HTTP wire versions (`HTTP/1.0`..`HTTP/3`). *)
  tls_versions : Types.Tls_version.Set.t;  (** Allowed TLS protocol versions (`TLS 1.0`..`TLS 1.3`). *)
  http3_fallback : bool;  (** Permit fallback to HTTP/1.1 or HTTP/2 if HTTP/3 fails. *)
  ca_path : string option;  (** Optional PEM/DER CA bundle file path. *)
  ca_buffer : Payload.t;  (** Optional in-memory PEM/DER CA bundle bytes. *)
  client_cert_path : string option;  (** Optional mTLS client certificate file path. *)
  client_key_path : string option;  (** Optional mTLS client private key file path. *)
  cert_pin_sha256 : string option;  (** Optional SPKI SHA-256 public-key pin. *)
  keep_alive_enabled : bool;  (** Enable HTTP keep-alive connection pooling. *)
  keep_alive_idle : Types.Timeout_ms.t;  (** Maximum pooled connection idle lifetime. *)
  max_idle_conns : int;  (** Maximum pooled idle connections (`>= 0`). *)
}

(** Canonical secure default configuration matching [http_config_init]. *)
val default : spec

(** Functional builder setting [timeout] and optional stage timeouts on [spec].
    @param connect Optional connect timeout override.
    @param read Optional read timeout override.
    @param write Optional write timeout override.
    @param timeout Overall request timeout.
    @param s Existing configuration spec.
    @return Updated [spec] value. *)
val with_timeouts :
  ?connect:Types.Timeout_ms.t ->
  ?read:Types.Timeout_ms.t ->
  ?write:Types.Timeout_ms.t ->
  Types.Timeout_ms.t ->
  spec ->
  spec

(** Functional builder configuring TLS verification, pinning, and mTLS on [spec].
    @param verify_peer Optional peer verification toggle.
    @param verify_host Optional hostname verification toggle.
    @param ca_path Optional CA file path.
    @param ca_buffer Optional in-memory CA bundle.
    @param client_cert_path Optional mTLS client certificate path.
    @param client_key_path Optional mTLS client private key path.
    @param cert_pin_sha256 Optional SPKI SHA-256 pin string.
    @param tls_versions Optional allowed TLS version set.
    @param s Existing configuration spec.
    @return Updated [spec] value. *)
val with_tls :
  ?verify_peer:bool ->
  ?verify_host:bool ->
  ?ca_path:string ->
  ?ca_buffer:Payload.t ->
  ?client_cert_path:string ->
  ?client_key_path:string ->
  ?cert_pin_sha256:string ->
  ?tls_versions:Types.Tls_version.Set.t ->
  spec ->
  spec

(** Functional builder configuring retry count and backoff policy on [spec].
    @param count Retry count (`>= 0`).
    @param policy Retry backoff policy.
    @param s Existing configuration spec.
    @return Updated [spec] value. *)
val with_retries : count:int -> policy:Types.Retry_policy.t -> spec -> spec

(** Functional builder configuring execution modality and worker limits on [spec].
    @param min_threads Optional minimum threads (`>= 0`).
    @param max_threads Optional maximum threads (`>= 0`).
    @param modality Desired [Types.Modality.t].
    @param s Existing configuration spec.
    @return Updated [spec] value. *)
val with_modality :
  ?min_threads:int -> ?max_threads:int -> Types.Modality.t -> spec -> spec

(** Abstract handle to a C [HttpConfig] structure. *)
type t

(** Validates [spec] and materializes a boxed C [Config.t] handle.
    @param s Configuration specification to validate and apply.
    @return [Ok config] or [Error err]. *)
val of_spec : spec -> (t, Error.t) result

(** Reads all fields from an open [Config.t] back into an immutable [spec].
    @param cfg Open [Config.t] handle.
    @return [Ok spec] or [Error err]. *)
val to_spec : t -> (spec, Error.t) result

(** Idempotently closes and frees [cfg].
    @param cfg Configuration handle to close.
    @return [Ok ()] or [Error err]. *)
val close : t -> (unit, Error.t) result

(** Checks whether [cfg] has been closed.
    @param cfg Configuration handle to inspect.
    @return [true] when closed. *)
val is_closed : t -> bool

(** Bracketed helper building a [Config.t] from [spec], running [f], and closing
    unconditionally.
    @param s Configuration specification.
    @param f Computation receiving the open [Config.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
val with_config : spec -> (t -> ('a, Error.t) result) -> ('a, Error.t) result

(** Internal accessor returning the underlying [Ffi_bridge.config_box] when open.
    @param cfg Configuration handle.
    @return [Ok config_box] or [Error Closed_handle]. *)
val to_raw_box : t -> (Ffi_bridge.config_box, Error.t) result
