(** Implementation of [Config.spec] builders and C [struct HttpConfig]
    serialization. *)

open Result_syntax

(** Immutable pure OCaml specification of all 30 [HttpConfig] settings. *)
type spec = {
  timeout : Types.Timeout_ms.t;  (** Overall request timeout. *)
  connect_timeout : Types.Timeout_ms.t;  (** TCP/QUIC connection timeout. *)
  read_timeout : Types.Timeout_ms.t;  (** Socket/stream read timeout. *)
  write_timeout : Types.Timeout_ms.t;  (** Socket/stream write timeout. *)
  verify_peer : bool;  (** Verify server X.509 certificate chain. *)
  verify_host : bool;  (** Verify server SAN / CN hostname. *)
  follow_redirects : bool;  (** Automatically follow `3xx` HTTP redirects. *)
  user_agent : string option;  (** Optional custom [User-Agent] header string. *)
  proxy_url : string option;  (** Optional HTTP/SOCKS proxy URL. *)
  proxy_username : string option;  (** Optional proxy Basic auth username. *)
  proxy_password : string option;  (** Optional proxy Basic auth password. *)
  retry_count : int;  (** Maximum automatic retries (`>= 0`). *)
  retry_policy : Types.Retry_policy.t;  (** Retry backoff schedule. *)
  cookie_jar : Cookie_jar.t option;  (** Optional shared persistent cookie jar. *)
  modality : Types.Modality.t;  (** Execution concurrency modality. *)
  min_threads : int;  (** Minimum worker threads (`>= 0`). *)
  max_threads : int;  (** Maximum worker threads (`>= 0`). *)
  versions : Types.Http_version.Set.t;  (** Allowed HTTP wire versions. *)
  tls_versions : Types.Tls_version.Set.t;  (** Allowed TLS protocol versions. *)
  http3_fallback : bool;  (** Permit fallback if HTTP/3 fails. *)
  ca_path : string option;  (** Optional PEM/DER CA bundle file path. *)
  ca_buffer : Payload.t;  (** Optional in-memory PEM/DER CA bundle bytes. *)
  client_cert_path : string option;  (** Optional mTLS client certificate path. *)
  client_key_path : string option;  (** Optional mTLS client private key path. *)
  cert_pin_sha256 : string option;  (** Optional SPKI SHA-256 public-key pin. *)
  keep_alive_enabled : bool;  (** Enable HTTP keep-alive connection pooling. *)
  keep_alive_idle : Types.Timeout_ms.t;  (** Max pooled connection idle lifetime. *)
  max_idle_conns : int;  (** Max pooled idle connections (`>= 0`). *)
}

(** Default 30,000ms timeout matching [http_config_init]. *)
let default_30s =
  match Types.Timeout_ms.of_int 30_000 with
  | Ok t -> t
  | Error _ -> Types.Timeout_ms.default

(** Canonical secure default configuration matching [http_config_init]. *)
let default =
  {
    timeout = default_30s;
    connect_timeout = Types.Timeout_ms.default;
    read_timeout = Types.Timeout_ms.default;
    write_timeout = Types.Timeout_ms.default;
    verify_peer = true;
    verify_host = true;
    follow_redirects = true;
    user_agent = Some "c-abstract-http/1.0";
    proxy_url = None;
    proxy_username = None;
    proxy_password = None;
    retry_count = 0;
    retry_policy = Types.Retry_policy.No_retry;
    cookie_jar = None;
    modality = Types.Modality.Sync;
    min_threads = 1;
    max_threads = 4;
    versions = Types.Http_version.Set.default;
    tls_versions = Types.Tls_version.Set.default;
    http3_fallback = true;
    ca_path = None;
    ca_buffer = Payload.empty;
    client_cert_path = None;
    client_key_path = None;
    cert_pin_sha256 = None;
    keep_alive_enabled = true;
    keep_alive_idle = Types.Timeout_ms.default;
    max_idle_conns = 0;
  }

(** Functional builder setting [timeout] and optional stage timeouts on [spec].
    @param connect Optional connect timeout override.
    @param read Optional read timeout override.
    @param write Optional write timeout override.
    @param timeout Overall request timeout.
    @param s Existing configuration spec.
    @return Updated [spec] value. *)
let with_timeouts ?connect ?read ?write timeout s =
  {
    s with
    timeout;
    connect_timeout = Option.value connect ~default:s.connect_timeout;
    read_timeout = Option.value read ~default:s.read_timeout;
    write_timeout = Option.value write ~default:s.write_timeout;
  }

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
let with_tls ?verify_peer ?verify_host ?ca_path ?ca_buffer ?client_cert_path
    ?client_key_path ?cert_pin_sha256 ?tls_versions s =
  {
    s with
    verify_peer = Option.value verify_peer ~default:s.verify_peer;
    verify_host = Option.value verify_host ~default:s.verify_host;
    ca_path = (match ca_path with Some p -> Some p | None -> s.ca_path);
    ca_buffer = Option.value ca_buffer ~default:s.ca_buffer;
    client_cert_path =
      (match client_cert_path with
      | Some p -> Some p
      | None -> s.client_cert_path);
    client_key_path =
      (match client_key_path with
      | Some p -> Some p
      | None -> s.client_key_path);
    cert_pin_sha256 =
      (match cert_pin_sha256 with
      | Some p -> Some p
      | None -> s.cert_pin_sha256);
    tls_versions = Option.value tls_versions ~default:s.tls_versions;
  }

(** Functional builder configuring retry count and backoff policy on [spec].
    @param count Retry count (`>= 0`).
    @param policy Retry backoff policy.
    @param s Existing configuration spec.
    @return Updated [spec] value. *)
let with_retries ~count ~policy s =
  { s with retry_count = count; retry_policy = policy }

(** Functional builder configuring execution modality and worker limits on [spec].
    @param min_threads Optional minimum threads (`>= 0`).
    @param max_threads Optional maximum threads (`>= 0`).
    @param modality Desired [Types.Modality.t].
    @param s Existing configuration spec.
    @return Updated [spec] value. *)
let with_modality ?min_threads ?max_threads modality s =
  {
    s with
    modality;
    min_threads = Option.value min_threads ~default:s.min_threads;
    max_threads = Option.value max_threads ~default:s.max_threads;
  }

(** Boxed C [HttpConfig] handle paired with optional OCaml [Cookie_jar.t] root. *)
type t = {
  box : Ffi_bridge.config_box;  (** Underlying custom-block handle. *)
  jar_ref : Cookie_jar.t option;  (** Retained reference preventing GC of attached jar. *)
}

(** Validates non-negative integer fields and NUL-free optional strings on [s].
    @param s Candidate [spec] to validate.
    @return [Ok jar_box_opt] or [Error err]. *)
let validate_spec s =
  let check_nonneg field n =
    Result_syntax.guard (n >= 0) (fun () ->
        Error.make ~operation:"Config.of_spec"
          (Error.Invalid_value { field; reason = "must be >= 0" }))
  in
  let check_opt field opt =
    match opt with
    | None -> Ok ()
    | Some v -> Ffi_bridge.ensure_no_nul ~field ~operation:"Config.of_spec" v
  in
  let* () = check_nonneg "retry_count" s.retry_count in
  let* () = check_nonneg "min_threads" s.min_threads in
  let* () = check_nonneg "max_threads" s.max_threads in
  let* () = check_nonneg "max_idle_conns" s.max_idle_conns in
  let* () =
    Result_syntax.guard
      (s.max_threads = 0 || s.min_threads <= s.max_threads)
      (fun () ->
        Error.make ~operation:"Config.of_spec"
          (Error.Invalid_value
             { field = "max_threads"; reason = "must be >= min_threads" }))
  in
  let* () = check_opt "user_agent" s.user_agent in
  let* () = check_opt "proxy_url" s.proxy_url in
  let* () = check_opt "proxy_username" s.proxy_username in
  let* () = check_opt "proxy_password" s.proxy_password in
  let* () = check_opt "ca_path" s.ca_path in
  let* () = check_opt "client_cert_path" s.client_cert_path in
  let* () = check_opt "client_key_path" s.client_key_path in
  let* () = check_opt "cert_pin_sha256" s.cert_pin_sha256 in
  match s.cookie_jar with
  | None -> Ok None
  | Some jar ->
      let+ jb = Cookie_jar.to_raw_box jar in
      Some jb

(** Validates [spec] and materializes a boxed C [Config.t] handle.
    @param s Configuration specification.
    @return [Ok config] or [Error err]. *)
let of_spec s =
  let* jar_box_opt = validate_spec s in
  let* box =
    Ffi_bridge.unwrap_created ~operation:"Config.of_spec"
      (Ffi_bridge.config_create (Ffi_bridge.current_domain_id ()))
  in
  let raw : Ffi_bridge.raw_config_write =
    {
      rc_timeout_ms = Types.Timeout_ms.to_int64 s.timeout;
      rc_connect_timeout_ms = Types.Timeout_ms.to_int64 s.connect_timeout;
      rc_read_timeout_ms = Types.Timeout_ms.to_int64 s.read_timeout;
      rc_write_timeout_ms = Types.Timeout_ms.to_int64 s.write_timeout;
      rc_verify_peer = s.verify_peer;
      rc_verify_host = s.verify_host;
      rc_follow_redirects = s.follow_redirects;
      rc_user_agent = s.user_agent;
      rc_proxy_url = s.proxy_url;
      rc_proxy_username = s.proxy_username;
      rc_proxy_password = s.proxy_password;
      rc_retry_count = s.retry_count;
      rc_retry_policy = Types.Retry_policy.to_c_int s.retry_policy;
      rc_cookie_jar = jar_box_opt;
      rc_modality = Types.Modality.to_c_int s.modality;
      rc_min_threads = s.min_threads;
      rc_max_threads = s.max_threads;
      rc_version_mask = Types.Http_version.Set.to_c_mask s.versions;
      rc_tls_version_mask = Types.Tls_version.Set.to_c_mask s.tls_versions;
      rc_http3_fallback = s.http3_fallback;
      rc_ca_path = s.ca_path;
      rc_ca_buffer = Payload.to_string s.ca_buffer;
      rc_client_cert_path = s.client_cert_path;
      rc_client_key_path = s.client_key_path;
      rc_cert_pin_sha256 = s.cert_pin_sha256;
      rc_keep_alive_enabled = s.keep_alive_enabled;
      rc_keep_alive_idle_ms = Types.Timeout_ms.to_int64 s.keep_alive_idle;
      rc_max_idle_conns = s.max_idle_conns;
    }
  in
  let rc = Ffi_bridge.config_apply_raw box raw in
  match Error.check_c_rc ~operation:"Config.of_spec" rc with
  | Ok () -> Ok { box; jar_ref = s.cookie_jar }
  | Error e ->
      let _ = Ffi_bridge.box_close box in
      Error e

(** Reads all fields from an open [Config.t] back into an immutable [spec].
    @param cfg Open [Config.t] handle.
    @return [Ok spec] or [Error err]. *)
let to_spec cfg =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Config" ~operation:"Config.to_spec"
      cfg.box
  in
  let* raw =
    Ffi_bridge.unwrap_created ~operation:"Config.to_spec"
      (Ffi_bridge.config_read_raw cfg.box)
  in
  let* timeout = Types.Timeout_ms.of_int64 raw.rr_timeout_ms in
  let* connect_timeout = Types.Timeout_ms.of_int64 raw.rr_connect_timeout_ms in
  let* read_timeout = Types.Timeout_ms.of_int64 raw.rr_read_timeout_ms in
  let* write_timeout = Types.Timeout_ms.of_int64 raw.rr_write_timeout_ms in
  let* keep_alive_idle = Types.Timeout_ms.of_int64 raw.rr_keep_alive_idle_ms in
  let* retry_policy = Types.Retry_policy.of_c_int raw.rr_retry_policy in
  let* modality = Types.Modality.of_c_int raw.rr_modality in
  let* versions = Types.Http_version.Set.of_c_mask raw.rr_version_mask in
  let+ tls_versions =
    Types.Tls_version.Set.of_c_mask raw.rr_tls_version_mask
  in
  {
    timeout;
    connect_timeout;
    read_timeout;
    write_timeout;
    verify_peer = raw.rr_verify_peer;
    verify_host = raw.rr_verify_host;
    follow_redirects = raw.rr_follow_redirects;
    user_agent = raw.rr_user_agent;
    proxy_url = raw.rr_proxy_url;
    proxy_username = raw.rr_proxy_username;
    proxy_password = raw.rr_proxy_password;
    retry_count = raw.rr_retry_count;
    retry_policy;
    cookie_jar = cfg.jar_ref;
    modality;
    min_threads = raw.rr_min_threads;
    max_threads = raw.rr_max_threads;
    versions;
    tls_versions;
    http3_fallback = raw.rr_http3_fallback;
    ca_path = raw.rr_ca_path;
    ca_buffer = Payload.of_string raw.rr_ca_buffer;
    client_cert_path = raw.rr_client_cert_path;
    client_key_path = raw.rr_client_key_path;
    cert_pin_sha256 = raw.rr_cert_pin_sha256;
    keep_alive_enabled = raw.rr_keep_alive_enabled;
    keep_alive_idle;
    max_idle_conns = raw.rr_max_idle_conns;
  }

(** Idempotently closes and frees [cfg].
    @param cfg Configuration handle to close.
    @return [Ok ()] or [Error err]. *)
let close cfg = Ffi_bridge.close_box ~operation:"Config.close" cfg.box

(** Checks whether [cfg] has been closed.
    @param cfg Configuration handle to inspect.
    @return [true] when closed. *)
let is_closed cfg = Ffi_bridge.box_is_closed cfg.box

(** Bracketed helper building a [Config.t] from [spec], running [f], and closing
    unconditionally.
    @param s Configuration specification.
    @param f Computation receiving the open [Config.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
let with_config s f =
  Result_syntax.protect ~acquire:(fun () -> of_spec s) ~release:close f

(** Internal accessor returning the underlying [Ffi_bridge.config_box].
    @param cfg Configuration handle.
    @return [Ok config_box] or [Error Closed_handle]. *)
let to_raw_box cfg =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Config" ~operation:"Config.to_raw_box"
      cfg.box
  in
  Ok cfg.box
