(** Implementation of internal C89 FFI bindings, lifecycle guards, and the
    [Stdlib.Type.Id] heterogeneous slot registry. *)

(** Abstract boxed custom-block handle tag for [struct HttpConfig]. *)
type config_box

(** Abstract boxed custom-block handle tag for [struct HttpClient]. *)
type client_box

(** Abstract boxed custom-block handle tag for [struct HttpHeaders]. *)
type headers_box

(** Abstract boxed custom-block handle tag for [struct HttpCookieJar]. *)
type cookie_jar_box

(** Abstract boxed custom-block handle tag for [struct HttpParts]. *)
type parts_box

(** Abstract boxed custom-block handle tag for [struct HttpRequest]. *)
type request_box

(** Abstract boxed custom-block handle tag for [struct HttpResponse]. *)
type response_box

(** Abstract boxed custom-block handle tag for [struct HttpTransportContext]. *)
type raw_transport_box

(** Abstract boxed custom-block handle tag for [struct HttpMultiRequest]. *)
type multi_box

(** Abstract boxed custom-block handle tag for [struct HttpFuture]. *)
type future_box

(** Abstract boxed custom-block handle tag for [volatile int *] cancel flags. *)
type cancel_flag_box

(** Abstract boxed custom-block handle tag for [struct ModalityEventLoop]. *)
type event_loop_box

(** Abstract boxed custom-block handle tag for [struct AbstractHttpMutex]. *)
type mutex_box

(** Abstract boxed custom-block handle tag for [struct AbstractHttpCond]. *)
type cond_box

(** Abstract boxed custom-block handle tag for [struct AbstractHttpThreadPool]. *)
type thread_pool_box

(** Abstract boxed custom-block handle tag for [struct AbstractHttpTlsKey]. *)
type tls_key_box

(** Abstract boxed custom-block handle tag for [struct AbstractHttpCoroutine]. *)
type coroutine_box

(** Abstract boxed custom-block handle tag for [struct AbstractHttpMessageBus]. *)
type message_bus_box

(** Abstract boxed custom-block handle tag for [struct AbstractHttpActor]. *)
type actor_box

(** Abstract boxed custom-block handle tag for [struct AbstractHttpProcess]. *)
type process_box

(** Abstract boxed custom-block handle tag for [struct AbstractHttpIpcPipe]. *)
type ipc_pipe_box

(** Abstract boxed custom-block handle tag for [struct CmpProgressBinding]. *)
type cmp_binding_box

(** Raw 28-field wire tuple written into [struct HttpConfig]. *)
type raw_config_write = {
  rc_timeout_ms : int64;  (** General timeout in milliseconds. *)
  rc_connect_timeout_ms : int64;  (** Connect timeout in milliseconds. *)
  rc_read_timeout_ms : int64;  (** Read timeout in milliseconds. *)
  rc_write_timeout_ms : int64;  (** Write timeout in milliseconds. *)
  rc_verify_peer : bool;  (** Peer certificate verification flag. *)
  rc_verify_host : bool;  (** Hostname verification flag. *)
  rc_follow_redirects : bool;  (** Automatic 3xx redirect flag. *)
  rc_user_agent : string option;  (** Optional User-Agent header. *)
  rc_proxy_url : string option;  (** Optional proxy URL. *)
  rc_proxy_username : string option;  (** Optional proxy username. *)
  rc_proxy_password : string option;  (** Optional proxy password. *)
  rc_retry_count : int;  (** Maximum automatic retries. *)
  rc_retry_policy : int;  (** C [enum HttpRetryPolicy] integer. *)
  rc_cookie_jar : cookie_jar_box option;  (** Optional shared cookie jar. *)
  rc_modality : int;  (** C [enum ExecutionModality] integer. *)
  rc_min_threads : int;  (** Minimum worker threads. *)
  rc_max_threads : int;  (** Maximum worker threads. *)
  rc_version_mask : int;  (** Bitmask of [enum HttpVersion]. *)
  rc_tls_version_mask : int;  (** Bitmask of [enum HttpTlsVersion]. *)
  rc_http3_fallback : bool;  (** Fallback to HTTP/1.1 or HTTP/2 if HTTP/3 fails. *)
  rc_ca_path : string option;  (** Optional CA bundle path. *)
  rc_ca_buffer : string;  (** Binary in-memory CA bundle bytes. *)
  rc_client_cert_path : string option;  (** Optional mTLS client cert path. *)
  rc_client_key_path : string option;  (** Optional mTLS client key path. *)
  rc_cert_pin_sha256 : string option;  (** Optional SPKI SHA-256 pin. *)
  rc_keep_alive_enabled : bool;  (** HTTP keep-alive connection pooling flag. *)
  rc_keep_alive_idle_ms : int64;  (** Max idle pooled lifetime in ms. *)
  rc_max_idle_conns : int;  (** Max idle pooled connections. *)
}

(** Raw 27-field wire record read back from [struct HttpConfig]. *)
type raw_config_read = {
  rr_timeout_ms : int64;  (** General timeout in milliseconds. *)
  rr_connect_timeout_ms : int64;  (** Connect timeout in milliseconds. *)
  rr_read_timeout_ms : int64;  (** Read timeout in milliseconds. *)
  rr_write_timeout_ms : int64;  (** Write timeout in milliseconds. *)
  rr_verify_peer : bool;  (** Peer certificate verification flag. *)
  rr_verify_host : bool;  (** Hostname verification flag. *)
  rr_follow_redirects : bool;  (** Automatic 3xx redirect flag. *)
  rr_user_agent : string option;  (** Optional User-Agent header. *)
  rr_proxy_url : string option;  (** Optional proxy URL. *)
  rr_proxy_username : string option;  (** Optional proxy username. *)
  rr_proxy_password : string option;  (** Optional proxy password. *)
  rr_retry_count : int;  (** Maximum automatic retries. *)
  rr_retry_policy : int;  (** C [enum HttpRetryPolicy] integer. *)
  rr_modality : int;  (** C [enum ExecutionModality] integer. *)
  rr_min_threads : int;  (** Minimum worker threads. *)
  rr_max_threads : int;  (** Maximum worker threads. *)
  rr_version_mask : int;  (** Bitmask of [enum HttpVersion]. *)
  rr_tls_version_mask : int;  (** Bitmask of [enum HttpTlsVersion]. *)
  rr_http3_fallback : bool;  (** HTTP/3 fallback flag. *)
  rr_ca_path : string option;  (** Optional CA bundle path. *)
  rr_ca_buffer : string;  (** Binary in-memory CA bundle bytes. *)
  rr_client_cert_path : string option;  (** Optional mTLS client cert path. *)
  rr_client_key_path : string option;  (** Optional mTLS client key path. *)
  rr_cert_pin_sha256 : string option;  (** Optional SPKI SHA-256 pin. *)
  rr_keep_alive_enabled : bool;  (** HTTP keep-alive connection pooling flag. *)
  rr_keep_alive_idle_ms : int64;  (** Max idle pooled lifetime in ms. *)
  rr_max_idle_conns : int;  (** Max idle pooled connections. *)
}

(** Idempotently closes any custom-block handle.
    @param box Handle block.
    @return Raw C status code. *)
external box_close : 'a -> int = "cah_ocaml_box_close"

(** Checks whether [box] is closed.
    @param box Handle block.
    @return [true] when closed. *)
external box_is_closed : 'a -> bool = "cah_ocaml_box_is_closed"

(** Queries owning OCaml 5.5 domain ID of [box].
    @param box Handle block.
    @return Integer domain ID. *)
external box_owner_domain : 'a -> int = "cah_ocaml_box_owner_domain"

(** Queries raw C pointer address of [box] (`0n` if closed).
    @param box Handle block.
    @return Native pointer address. *)
external box_ptr : 'a -> nativeint = "cah_ocaml_box_ptr"

(** Creates a boxed [HttpConfig].
    @param dom Owning domain ID.
    @return [(rc, config_box option)]. *)
external config_create : int -> int * config_box option
  = "cah_ocaml_config_create"

(** Creates a boxed [HttpHeaders].
    @param dom Owning domain ID.
    @return [(rc, headers_box option)]. *)
external headers_create : int -> int * headers_box option
  = "cah_ocaml_headers_create"

(** Creates a boxed [HttpCookieJar].
    @param dom Owning domain ID.
    @return [(rc, cookie_jar_box option)]. *)
external cookie_jar_create : int -> int * cookie_jar_box option
  = "cah_ocaml_cookie_jar_create"

(** Creates a boxed [HttpParts].
    @param dom Owning domain ID.
    @return [(rc, parts_box option)]. *)
external parts_create : int -> int * parts_box option = "cah_ocaml_parts_create"

(** Creates a boxed [HttpRequest].
    @param dom Owning domain ID.
    @return [(rc, request_box option)]. *)
external request_create : int -> int * request_box option
  = "cah_ocaml_request_create"

(** Creates a boxed [HttpResponse].
    @param dom Owning domain ID.
    @return [(rc, response_box option)]. *)
external response_create : int -> int * response_box option
  = "cah_ocaml_response_create"

(** Creates a boxed [HttpMultiRequest].
    @param dom Owning domain ID.
    @return [(rc, multi_box option)]. *)
external multi_create : int -> int * multi_box option = "cah_ocaml_multi_create"

(** Creates a boxed [HttpFuture].
    @param dom Owning domain ID.
    @return [(rc, future_box option)]. *)
external future_create : int -> int * future_box option
  = "cah_ocaml_future_create"

(** Creates a boxed cancellation flag slot.
    @param dom Owning domain ID.
    @return [(rc, cancel_flag_box option)]. *)
external cancel_flag_create : int -> int * cancel_flag_box option
  = "cah_ocaml_cancel_flag_create"

(** Updates a boxed cancellation flag slot.
    @param flag Cancel flag handle.
    @param state Desired integer state (`0` or `1`).
    @return Raw C status code. *)
external cancel_flag_set : cancel_flag_box -> int -> int
  = "cah_ocaml_cancel_flag_set"

(** Reads a boxed cancellation flag slot.
    @param flag Cancel flag handle.
    @return [(rc, state)]. *)
external cancel_flag_get : cancel_flag_box -> int * int
  = "cah_ocaml_cancel_flag_get"

(** Creates a boxed raw socket transport context.
    @param dom Owning domain ID.
    @return [(rc, raw_transport_box option)]. *)
external raw_transport_create : int -> int * raw_transport_box option
  = "cah_ocaml_raw_transport_create"

(** Creates a boxed [HttpClient].
    @param dom Owning domain ID.
    @param base_url Optional base URL.
    @param cfg Optional [config_box].
    @return [(rc, client_box option)]. *)
external client_create :
  int -> string option -> config_box option -> int * client_box option
  = "cah_ocaml_client_create"

(** Creates a boxed [ModalityEventLoop].
    @param dom Owning domain ID.
    @param backend Backend integer (`-1` for auto).
    @return [(rc, event_loop_box option)]. *)
external event_loop_create : int -> int -> int * event_loop_box option
  = "cah_ocaml_event_loop_create"

(** Creates a boxed [AbstractHttpMutex].
    @param dom Owning domain ID.
    @return [(rc, mutex_box option)]. *)
external mutex_create : int -> int * mutex_box option = "cah_ocaml_mutex_create"

(** Creates a boxed [AbstractHttpCond].
    @param dom Owning domain ID.
    @return [(rc, cond_box option)]. *)
external cond_create : int -> int * cond_box option = "cah_ocaml_cond_create"

(** Creates a boxed [AbstractHttpThreadPool].
    @param dom Owning domain ID.
    @param num_threads Worker thread count.
    @return [(rc, thread_pool_box option)]. *)
external thread_pool_create : int -> int -> int * thread_pool_box option
  = "cah_ocaml_thread_pool_create"

(** Creates a boxed [AbstractHttpMessageBus].
    @param dom Owning domain ID.
    @return [(rc, message_bus_box option)]. *)
external message_bus_create : int -> int * message_bus_box option
  = "cah_ocaml_message_bus_create"

(** Creates a boxed [AbstractHttpIpcPipe].
    @param dom Owning domain ID.
    @return [(rc, ipc_pipe_box option)]. *)
external ipc_pipe_create : int -> int * ipc_pipe_box option
  = "cah_ocaml_ipc_pipe_create"

(** Adds a header to [headers_box].
    @param hdrs Headers handle.
    @param key Header key.
    @param value Header value.
    @return Raw C status code. *)
external headers_add : headers_box -> string -> string -> int
  = "cah_ocaml_headers_add"

(** Gets a header from [headers_box].
    @param hdrs Headers handle.
    @param key Header key.
    @return [(rc, string option)]. *)
external headers_get : headers_box -> string -> int * string option
  = "cah_ocaml_headers_get"

(** Removes a header from [headers_box].
    @param hdrs Headers handle.
    @param key Header key.
    @return Raw C status code. *)
external headers_remove : headers_box -> string -> int
  = "cah_ocaml_headers_remove"

(** Queries header count in [headers_box].
    @param hdrs Headers handle.
    @return [(rc, count)]. *)
external headers_count : headers_box -> int * int = "cah_ocaml_headers_count"

(** Queries header at index [idx] in [headers_box].
    @param hdrs Headers handle.
    @param idx Zero-based index.
    @return [(rc, (string * string) option)]. *)
external headers_nth : headers_box -> int -> int * (string * string) option
  = "cah_ocaml_headers_nth"

(** Sets a cookie in [cookie_jar_box].
    @param jar Cookie jar handle.
    @param name Cookie name.
    @param value Cookie value.
    @return Raw C status code. *)
external cookie_jar_set : cookie_jar_box -> string -> string -> int
  = "cah_ocaml_cookie_jar_set"

(** Gets a cookie value from [cookie_jar_box].
    @param jar Cookie jar handle.
    @param name Cookie name.
    @return [(rc, string option)]. *)
external cookie_jar_get : cookie_jar_box -> string -> int * string option
  = "cah_ocaml_cookie_jar_get"

(** Parses a [Set-Cookie] header into [cookie_jar_box].
    @param jar Cookie jar handle.
    @param raw Raw [Set-Cookie] header string.
    @return Raw C status code. *)
external cookie_jar_parse_set_cookie : cookie_jar_box -> string -> int
  = "cah_ocaml_cookie_jar_parse_set_cookie"

(** Builds an outgoing [Cookie] header string.
    @param jar Cookie jar handle.
    @param url_opt Optional target URL.
    @return [(rc, string option)]. *)
external cookie_jar_build_header :
  cookie_jar_box -> string option -> int * string option
  = "cah_ocaml_cookie_jar_build_header"

(** Queries cookie count in [cookie_jar_box].
    @param jar Cookie jar handle.
    @return [(rc, count)]. *)
external cookie_jar_count : cookie_jar_box -> int * int
  = "cah_ocaml_cookie_jar_count"

(** Queries cookie at [idx] in [cookie_jar_box].
    @param jar Cookie jar handle.
    @param idx Zero-based index.
    @return [(rc, raw_cookie_tuple option)]. *)
external cookie_jar_nth :
  cookie_jar_box ->
  int ->
  int
  * (string
    * string
    * string option
    * string option
    * string option
    * int64
    * bool
    * bool)
    option = "cah_ocaml_cookie_jar_nth"

(** Queries part count in [parts_box].
    @param parts Parts handle.
    @return [(rc, count)]. *)
external parts_count : parts_box -> int * int = "cah_ocaml_parts_count"

(** Applies a [raw_config_write] record onto [config_box].
    @param cfg Config handle.
    @param raw Raw wire config record.
    @return Raw C status code. *)
external config_apply_raw : config_box -> raw_config_write -> int
  = "cah_ocaml_config_apply_raw"

(** Reads a [raw_config_read] record from [config_box].
    @param cfg Config handle.
    @return [(rc, raw_config_read option)]. *)
external config_read_raw : config_box -> int * raw_config_read option
  = "cah_ocaml_config_read_raw"

(** Sets URL on [request_box].
    @param req Request handle.
    @param url URL string.
    @return Raw C status code. *)
external request_set_url : request_box -> string -> int
  = "cah_ocaml_request_set_url"

(** Gets URL from [request_box].
    @param req Request handle.
    @return [(rc, string option)]. *)
external request_get_url : request_box -> int * string option
  = "cah_ocaml_request_get_url"

(** Sets HTTP method integer on [request_box].
    @param req Request handle.
    @param meth C [enum HttpMethod] integer.
    @return Raw C status code. *)
external request_set_method : request_box -> int -> int
  = "cah_ocaml_request_set_method"

(** Gets HTTP method integer from [request_box].
    @param req Request handle.
    @return [(rc, int)]. *)
external request_get_method : request_box -> int * int
  = "cah_ocaml_request_get_method"

(** Adds a header to [request_box].
    @param req Request handle.
    @param key Header key.
    @param value Header value.
    @return Raw C status code. *)
external request_add_header : request_box -> string -> string -> int
  = "cah_ocaml_request_add_header"

(** Gets a header from [request_box].
    @param req Request handle.
    @param key Header key.
    @return [(rc, string option)]. *)
external request_get_header : request_box -> string -> int * string option
  = "cah_ocaml_request_get_header"

(** Lists all headers on [request_box].
    @param req Request handle.
    @return [(rc, (string * string) list)]. *)
external request_headers_list : request_box -> int * (string * string) list
  = "cah_ocaml_request_headers_list"

(** Sets binary string body on [request_box].
    @param req Request handle.
    @param body Binary string.
    @return Raw C status code. *)
external request_set_body_string : request_box -> string -> int
  = "cah_ocaml_request_set_body_string"

(** Sets [bytes] slice body on [request_box].
    @param req Request handle.
    @param buf Backing [bytes].
    @param off Offset.
    @param len Length.
    @return Raw C status code. *)
external request_set_body_bytes : request_box -> bytes -> int -> int -> int
  = "cah_ocaml_request_set_body_bytes"

(** Sets [Bigstring] slice body on [request_box].
    @param req Request handle.
    @param buf Backing [Payload.Bigstring.t].
    @param off Offset.
    @param len Length.
    @return Raw C status code. *)
external request_set_body_bigstring :
  request_box -> Payload.Bigstring.t -> int -> int -> int
  = "cah_ocaml_request_set_body_bigstring"

(** Queries body byte length on [request_box].
    @param req Request handle.
    @return [(rc, length)]. *)
external request_body_length : request_box -> int * int
  = "cah_ocaml_request_body_length"

(** Attaches or clears a cancellation flag on [request_box].
    @param req Request handle.
    @param flag_opt Optional cancel flag handle.
    @return Raw C status code. *)
external request_set_cancel_flag :
  request_box -> cancel_flag_box option -> int
  = "cah_ocaml_request_set_cancel_flag"

(** Adds a multipart segment to [request_box].
    @param req Request handle.
    @param name Form field name.
    @param filename_opt Optional filename.
    @param content_type_opt Optional MIME content type.
    @param data Binary payload string.
    @return Raw C status code. *)
external request_add_part :
  request_box -> string -> string option -> string option -> string -> int
  = "cah_ocaml_request_add_part"

(** Adds a custom header to the last multipart part on [request_box].
    @param req Request handle.
    @param key Header key.
    @param value Header value.
    @return Raw C status code. *)
external request_add_part_header_last : request_box -> string -> string -> int
  = "cah_ocaml_request_add_part_header_last"

(** Flattens multipart parts on [request_box].
    @param req Request handle.
    @return Raw C status code. *)
external request_flatten_parts : request_box -> int
  = "cah_ocaml_request_flatten_parts"

(** Queries multipart part count on [request_box].
    @param req Request handle.
    @return [(rc, count)]. *)
external request_parts_count : request_box -> int * int
  = "cah_ocaml_request_parts_count"

(** Attaches or clears [on_chunk] callback on [request_box].
    @param req Request handle.
    @param cb_opt Optional wire callback.
    @return Raw C status code. *)
external request_set_on_chunk :
  request_box -> (bytes -> (int, int * string) result) option -> int
  = "cah_ocaml_request_set_on_chunk"

(** Attaches or clears [read_chunk] callback on [request_box].
    @param req Request handle.
    @param expected_len Expected body length (`0` if unknown).
    @param cb_opt Optional wire callback.
    @return Raw C status code. *)
external request_set_read_chunk :
  request_box ->
  int ->
  (bytes -> int -> (int, int * string) result) option ->
  int = "cah_ocaml_request_set_read_chunk"

(** Attaches or clears [on_progress] callback on [request_box].
    @param req Request handle.
    @param cb_opt Optional wire callback.
    @return Raw C status code. *)
external request_set_on_progress :
  request_box -> (int64 -> int64 -> (int, int * string) result) option -> int
  = "cah_ocaml_request_set_on_progress"

(** Consumes any recorded callback failure on [request_box].
    @param req Request handle.
    @return Optional [(callback_name, detail)]. *)
external request_take_cb_error : request_box -> (string * string) option
  = "cah_ocaml_request_take_cb_error"

(** Sets HTTP Bearer token on [request_box].
    @param req Request handle.
    @param token Bearer token.
    @return Raw C status code. *)
external auth_bearer : request_box -> string -> int = "cah_ocaml_auth_bearer"

(** Sets pre-encoded HTTP Basic token on [request_box].
    @param req Request handle.
    @param token Base64 Basic token.
    @return Raw C status code. *)
external auth_basic : request_box -> string -> int = "cah_ocaml_auth_basic"

(** Encodes [username] and [password] as HTTP Basic auth on [request_box].
    @param req Request handle.
    @param username Username.
    @param password Password.
    @return Raw C status code. *)
external auth_basic_userpwd : request_box -> string -> string -> int
  = "cah_ocaml_auth_basic_userpwd"

(** Initializes OAuth 2.0 Password Grant on [request_box].
    @param req Request handle.
    @param url Token endpoint URL.
    @param username Resource owner username.
    @param password Resource owner password.
    @param client_id Optional client ID.
    @param client_secret Optional client secret.
    @param scope Optional scope.
    @return Raw C status code. *)
external oauth2_password :
  request_box ->
  string ->
  string ->
  string ->
  string option ->
  string option ->
  string option ->
  int = "cah_ocaml_oauth2_password_bc" "cah_ocaml_oauth2_password"

(** Initializes OAuth 2.0 Refresh Token Grant on [request_box].
    @param req Request handle.
    @param url Token endpoint URL.
    @param refresh_token Refresh token.
    @param client_id Optional client ID.
    @param client_secret Optional client secret.
    @param scope Optional scope.
    @return Raw C status code. *)
external oauth2_refresh :
  request_box ->
  string ->
  string ->
  string option ->
  string option ->
  string option ->
  int = "cah_ocaml_oauth2_refresh_bc" "cah_ocaml_oauth2_refresh"

(** Initializes OAuth 2.0 Authorization Code Grant on [request_box].
    @param req Request handle.
    @param url Token endpoint URL.
    @param code Authorization code.
    @param redirect_uri Optional redirect URI.
    @param client_id Optional client ID.
    @param client_secret Optional client secret.
    @param code_verifier Optional PKCE verifier.
    @return Raw C status code. *)
external oauth2_auth_code :
  request_box ->
  string ->
  string ->
  string option ->
  string option ->
  string option ->
  string option ->
  int = "cah_ocaml_oauth2_auth_code_bc" "cah_ocaml_oauth2_auth_code"

(** Initializes OAuth 2.0 Client Credentials Grant on [request_box].
    @param req Request handle.
    @param url Token endpoint URL.
    @param client_id Optional client ID.
    @param client_secret Optional client secret.
    @param scope Optional scope.
    @return Raw C status code. *)
external oauth2_client_creds :
  request_box -> string -> string option -> string option -> string option -> int
  = "cah_ocaml_oauth2_client_creds"

(** Initializes RFC 7523 JWT Bearer Grant on [request_box].
    @param req Request handle.
    @param url Token endpoint URL.
    @param assertion Signed JWT assertion.
    @param scope Optional scope.
    @return Raw C status code. *)
external oauth2_jwt_bearer :
  request_box -> string -> string -> string option -> int
  = "cah_ocaml_oauth2_jwt_bearer"

(** Initializes RFC 8628 Device Authorization Request on [request_box].
    @param req Request handle.
    @param url Device authorization endpoint URL.
    @param client_id Client ID.
    @param scope Optional scope.
    @return Raw C status code. *)
external oauth2_device_auth :
  request_box -> string -> string -> string option -> int
  = "cah_ocaml_oauth2_device_auth"

(** Initializes RFC 8628 Device Access Token Request on [request_box].
    @param req Request handle.
    @param url Token endpoint URL.
    @param client_id Client ID.
    @param device_code Device code.
    @return Raw C status code. *)
external oauth2_device_token : request_box -> string -> string -> string -> int
  = "cah_ocaml_oauth2_device_token"

(** Initializes RFC 7009 Token Revocation Request on [request_box].
    @param req Request handle.
    @param url Revocation endpoint URL.
    @param token Token to revoke.
    @param token_type_hint Optional hint.
    @param client_id Optional client ID.
    @param client_secret Optional client secret.
    @return Raw C status code. *)
external oauth2_revoke :
  request_box ->
  string ->
  string ->
  string option ->
  string option ->
  string option ->
  int = "cah_ocaml_oauth2_revoke_bc" "cah_ocaml_oauth2_revoke"

(** Initializes RFC 7662 Token Introspection Request on [request_box].
    @param req Request handle.
    @param url Introspection endpoint URL.
    @param token Token to introspect.
    @param token_type_hint Optional hint.
    @param client_id Optional client ID.
    @param client_secret Optional client secret.
    @return Raw C status code. *)
external oauth2_introspect :
  request_box ->
  string ->
  string ->
  string option ->
  string option ->
  string option ->
  int = "cah_ocaml_oauth2_introspect_bc" "cah_ocaml_oauth2_introspect"

(** Builds an OAuth 2.0 Authorization URL.
    @param auth_url Authorization endpoint URL.
    @param client_id Client ID.
    @param response_type Response type.
    @param redirect_uri Optional redirect URI.
    @param scope Optional scope.
    @param state Optional state.
    @param code_challenge Optional PKCE challenge.
    @param code_challenge_method Optional PKCE method.
    @return [(rc, string option)]. *)
external oauth2_build_url :
  string ->
  string ->
  string ->
  string option ->
  string option ->
  string option ->
  string option ->
  string option ->
  int * string option
  = "cah_ocaml_oauth2_build_url_bc" "cah_ocaml_oauth2_build_url"

(** Runs synchronous OAuth 2.0 localhost redirect intercept.
    @param port TCP port.
    @param html_response Raw HTTP response sent to browser.
    @return [(rc, (code * state * err * desc) option)]. *)
external oauth2_intercept :
  int ->
  string ->
  int * (string option * string option * string option * string option) option
  = "cah_ocaml_oauth2_intercept"

(** Queries HTTP status code on [response_box].
    @param res Response handle.
    @return [(rc, status_code)]. *)
external response_status : response_box -> int * int
  = "cah_ocaml_response_status"

(** Looks up a header on [response_box].
    @param res Response handle.
    @param key Header key.
    @return [(rc, string option)]. *)
external response_header : response_box -> string -> int * string option
  = "cah_ocaml_response_header"

(** Lists all headers on [response_box].
    @param res Response handle.
    @return [(rc, (string * string) list)]. *)
external response_headers_list : response_box -> int * (string * string) list
  = "cah_ocaml_response_headers_list"

(** Queries body byte length on [response_box].
    @param res Response handle.
    @return [(rc, length)]. *)
external response_body_length : response_box -> int * int
  = "cah_ocaml_response_body_length"

(** Copies binary response body as [string].
    @param res Response handle.
    @return [(rc, string)]. *)
external response_body_string : response_box -> int * string
  = "cah_ocaml_response_body_string"

(** Copies binary response body into a [Payload.Bigstring.t].
    @param res Response handle.
    @return [(rc, Payload.Bigstring.t option)]. *)
external response_body_bigstring :
  response_box -> int * Payload.Bigstring.t option
  = "cah_ocaml_response_body_bigstring"

(** Saves response body to [path].
    @param res Response handle.
    @param path Filesystem destination path.
    @return Raw C status code. *)
external response_save_to_file : response_box -> string -> int
  = "cah_ocaml_response_save_to_file"

(** Initializes global transport layer.
    @param () Unit argument.
    @return Raw C status code. *)
external global_init : unit -> int = "cah_ocaml_global_init"

(** Cleans up global transport layer.
    @param () Unit argument.
    @return Raw C status code. *)
external global_cleanup : unit -> int = "cah_ocaml_global_cleanup"

(** Initializes global raw socket layer.
    @param () Unit argument.
    @return Raw C status code. *)
external raw_global_init : unit -> int = "cah_ocaml_raw_global_init"

(** Cleans up global raw socket layer.
    @param () Unit argument.
    @return Raw C status code. *)
external raw_global_cleanup : unit -> int = "cah_ocaml_raw_global_cleanup"

(** Reads [base_url] from [client_box].
    @param cli Client handle.
    @return [(rc, string option)]. *)
external client_base_url : client_box -> int * string option
  = "cah_ocaml_client_base_url"

(** Updates [base_url] on [client_box].
    @param cli Client handle.
    @param url_opt Optional base URL.
    @return Raw C status code. *)
external client_set_base_url : client_box -> string option -> int
  = "cah_ocaml_client_set_base_url"

(** Attaches or clears an event loop on [client_box].
    @param cli Client handle.
    @param loop_opt Optional loop handle.
    @return Raw C status code. *)
external client_set_loop : client_box -> event_loop_box option -> int
  = "cah_ocaml_client_set_loop"

(** Attaches or clears a thread pool on [client_box].
    @param cli Client handle.
    @param pool_opt Optional pool handle.
    @return Raw C status code. *)
external client_set_thread_pool : client_box -> thread_pool_box option -> int
  = "cah_ocaml_client_set_thread_pool"

(** Attaches or clears a message bus on [client_box].
    @param cli Client handle.
    @param bus_opt Optional bus handle.
    @return Raw C status code. *)
external client_set_message_bus : client_box -> message_bus_box option -> int
  = "cah_ocaml_client_set_message_bus"

(** Toggles Apple NSURLSession mode on [client_box].
    @param cli Client handle.
    @param enabled Boolean toggle.
    @return Raw C status code. *)
external client_set_apple_nsurlsession : client_box -> bool -> int
  = "cah_ocaml_client_set_apple_nsurlsession"

(** Executes [http_client_send] with runtime lock released.
    @param dom Owning domain ID.
    @param cli Client handle.
    @param req Request handle.
    @return [(rc, response_box option)]. *)
external client_send :
  int -> client_box -> request_box -> int * response_box option
  = "cah_ocaml_client_send"

(** Executes [http_client_send_multi] with runtime lock released.
    @param dom Owning domain ID.
    @param cli Client handle.
    @param reqs Array of request handles.
    @param prog_opt Optional progress callback.
    @param fail_fast Fail-fast flag.
    @return [(rc, (future_box array * (string * string) option) option)]. *)
external client_send_multi :
  int ->
  client_box ->
  request_box array ->
  (int64 -> int64 -> (int, int * string) result) option ->
  bool ->
  int * (future_box array * (string * string) option) option
  = "cah_ocaml_client_send_multi"

(** Applies [config_box] to [raw_transport_box].
    @param raw Raw transport handle.
    @param cfg Config handle.
    @return Raw C status code. *)
external raw_apply_config : raw_transport_box -> config_box -> int
  = "cah_ocaml_raw_apply_config"

(** Installs or clears custom TLS hooks on [raw_transport_box].
    @param raw Raw transport handle.
    @param hooks_opt Optional 5-tuple of TLS session closures.
    @return Raw C status code. *)
external raw_set_tls_hooks :
  raw_transport_box ->
  ((int -> string -> (int, int * string) result)
  * (int -> (int, int * string) result)
  * (int -> int -> (string * int, int * string) result)
  * (int -> string -> (int * int, int * string) result)
  * (int -> (int, int * string) result))
  option ->
  int = "cah_ocaml_raw_set_tls_hooks"

(** Executes [http_raw_send] with runtime lock released.
    @param dom Owning domain ID.
    @param raw Raw transport handle.
    @param req Request handle.
    @return [(rc, response_box option)]. *)
external raw_send :
  int -> raw_transport_box -> request_box -> int * response_box option
  = "cah_ocaml_raw_send"

(** Executes [http_raw_send_multi] with runtime lock released.
    @param dom Owning domain ID.
    @param raw Raw transport handle.
    @param loop Event loop handle.
    @param reqs Array of request handles.
    @return [(rc, future_box array option)]. *)
external raw_send_multi :
  int ->
  raw_transport_box ->
  event_loop_box ->
  request_box array ->
  int * future_box array option = "cah_ocaml_raw_send_multi"

(** Appends [request_box] to [multi_box].
    @param multi Multi-request handle.
    @param req Request handle.
    @return Raw C status code. *)
external multi_add : multi_box -> request_box -> int = "cah_ocaml_multi_add"

(** Queries request count in [multi_box].
    @param multi Multi-request handle.
    @return [(rc, count)]. *)
external multi_count : multi_box -> int * int = "cah_ocaml_multi_count"

(** Queries [is_ready] on [future_box].
    @param fut Future handle.
    @return [(rc, is_ready)]. *)
external future_is_ready : future_box -> int * bool
  = "cah_ocaml_future_is_ready"

(** Queries [error_code] on [future_box].
    @param fut Future handle.
    @return [(rc, error_code)]. *)
external future_error_code : future_box -> int * int
  = "cah_ocaml_future_error_code"

(** Takes ownership of [future->response] if present.
    @param dom Owning domain ID.
    @param fut Future handle.
    @return [(rc, response_box option)]. *)
external future_take_response :
  int -> future_box -> int * response_box option
  = "cah_ocaml_future_take_response"

(** Blocks on [future_box] with runtime lock released.
    @param fut Future handle.
    @return Raw C status code. *)
external future_await : future_box -> int = "cah_ocaml_future_await"

(** Cancels [future_box].
    @param fut Future handle.
    @return Raw C status code. *)
external future_cancel : future_box -> int = "cah_ocaml_future_cancel"

(** Initializes WebSocket state on [request_box].
    @param req Request handle.
    @param hdrs Array of ["Key: Value"] header strings.
    @param subproto Optional subprotocols string.
    @param mask Masking preference.
    @return Raw C status code. *)
external ws_init : request_box -> string array -> string option -> bool -> int
  = "cah_ocaml_ws_init"

(** Installs or clears custom TLS hooks on a WebSocket [request_box].
    @param req Request handle.
    @param hooks_opt Optional 5-tuple of TLS session closures.
    @return Raw C status code. *)
external ws_set_tls_hooks :
  request_box ->
  ((int -> string -> (int, int * string) result)
  * (int -> (int, int * string) result)
  * (int -> int -> (string * int, int * string) result)
  * (int -> string -> (int * int, int * string) result)
  * (int -> (int, int * string) result))
  option ->
  int = "cah_ocaml_ws_set_tls_hooks"

(** Runs synchronous WebSocket read loop.
    @param cli Client handle.
    @param req Request handle.
    @param on_msg Message callback.
    @param on_err Error callback.
    @param on_close Close callback.
    @param flag_opt Optional cancel flag handle.
    @return [(rc, (string * string) option)]. *)
external ws_sync_read_loop :
  client_box ->
  request_box ->
  (int -> bytes -> bool -> (int, int * string) result) ->
  (int -> (int, int * string) result) ->
  (int -> (int, int * string) result) ->
  cancel_flag_box option ->
  int * (string * string) option
  = "cah_ocaml_ws_sync_read_loop_bc" "cah_ocaml_ws_sync_read_loop"

(** Runs asynchronous WebSocket connect or register.
    @param cli Client handle.
    @param req Request handle.
    @param on_msg Message callback.
    @param on_err Error callback.
    @param on_close Close callback.
    @param is_connect [true] for [async_connect], [false] for [async_register].
    @return Raw C status code. *)
external ws_async_setup :
  client_box ->
  request_box ->
  (int -> bytes -> bool -> (int, int * string) result) ->
  (int -> (int, int * string) result) ->
  (int -> (int, int * string) result) ->
  bool ->
  int = "cah_ocaml_ws_async_setup_bc" "cah_ocaml_ws_async_setup"

(** Sends a WebSocket frame synchronously or asynchronously.
    @param req Request handle.
    @param opcode Opcode integer.
    @param payload Binary payload string.
    @param is_async [true] for queued async send, [false] for sync send.
    @return Raw C status code. *)
external ws_send : request_box -> int -> string -> bool -> int
  = "cah_ocaml_ws_send"

(** Sends a WebSocket Close frame.
    @param req Request handle.
    @param status_code RFC 6455 close code.
    @return Raw C status code. *)
external ws_close : request_box -> int -> int = "cah_ocaml_ws_close"

(** Frees WebSocket resources attached to [request_box].
    @param req Request handle.
    @return Raw C status code. *)
external ws_free : request_box -> int = "cah_ocaml_ws_free"

(** Initializes SSE state on [request_box].
    @param req Request handle.
    @param last_id_opt Optional [Last-Event-ID].
    @param retry_ms Reconnect timeout in milliseconds.
    @return Raw C status code. *)
external sse_init : request_box -> string option -> int -> int
  = "cah_ocaml_sse_init"

(** Runs synchronous SSE read loop.
    @param cli Client handle.
    @param req Request handle.
    @param on_evt Event callback.
    @param on_err Error callback.
    @param on_close Close callback.
    @param flag_opt Optional cancel flag handle.
    @return [(rc, (string * string) option)]. *)
external sse_sync_read_loop :
  client_box ->
  request_box ->
  (string option -> string -> string -> (int, int * string) result) ->
  (int -> (int, int * string) result) ->
  (unit -> (int, int * string) result) ->
  cancel_flag_box option ->
  int * (string * string) option
  = "cah_ocaml_sse_sync_read_loop_bc" "cah_ocaml_sse_sync_read_loop"

(** Registers asynchronous SSE handlers on [client->loop].
    @param cli Client handle.
    @param req Request handle.
    @param on_evt Event callback.
    @param on_err Error callback.
    @param on_close Close callback.
    @return Raw C status code. *)
external sse_async_register :
  client_box ->
  request_box ->
  (string option -> string -> string -> (int, int * string) result) ->
  (int -> (int, int * string) result) ->
  (unit -> (int, int * string) result) ->
  int = "cah_ocaml_sse_async_register"

(** Frees SSE resources attached to [request_box].
    @param req Request handle.
    @return Raw C status code. *)
external sse_free : request_box -> int = "cah_ocaml_sse_free"

(** Emits a format-string-safe debug message via [c_abstract_http_log_debug].
    @param msg Message text.
    @return [()]. *)
external log_debug_safe : string -> unit = "cah_ocaml_log_debug_safe"

(** Creates an external-reactor [ModalityEventLoop].
    @param dom Owning domain ID.
    @param hooks 6-tuple of external reactor closures.
    @return [(rc, event_loop_box option)]. *)
external loop_create_external :
  int ->
  ((int -> int -> (int, int * string) result)
  * (int -> int -> (int, int * string) result)
  * (int -> (int, int * string) result)
  * (int64 -> (int, int * string) result)
  * (int -> (int, int * string) result)
  * (unit -> (int, int * string) result)) ->
  int * event_loop_box option = "cah_ocaml_loop_create_external"

(** Queries active backend of [event_loop_box].
    @param loop Loop handle.
    @return [(rc, backend_int)]. *)
external loop_get_backend : event_loop_box -> int * int
  = "cah_ocaml_loop_get_backend"

(** Runs [event_loop_box] until stopped or idle.
    @param loop Loop handle.
    @return Raw C status code. *)
external loop_run : event_loop_box -> int = "cah_ocaml_loop_run"

(** Runs one non-blocking tick of [event_loop_box].
    @param loop Loop handle.
    @return Raw C status code. *)
external loop_tick : event_loop_box -> int = "cah_ocaml_loop_tick"

(** Requests [event_loop_box] to stop.
    @param loop Loop handle.
    @return Raw C status code. *)
external loop_stop : event_loop_box -> int = "cah_ocaml_loop_stop"

(** Clears [stop_requested] on [event_loop_box].
    @param loop Loop handle.
    @return Raw C status code. *)
external loop_test_unstop : event_loop_box -> int = "cah_ocaml_loop_test_unstop"

(** Registers an FD watcher on [event_loop_box].
    @param loop Loop handle.
    @param fd File descriptor integer.
    @param events Event bitmask.
    @param cb Readiness callback.
    @return Raw C status code. *)
external loop_add_fd :
  event_loop_box ->
  int ->
  int ->
  (int -> int -> (int, int * string) result) ->
  int = "cah_ocaml_loop_add_fd"

(** Modifies watched FD events on [event_loop_box].
    @param loop Loop handle.
    @param fd File descriptor integer.
    @param events Event bitmask.
    @return Raw C status code. *)
external loop_mod_fd : event_loop_box -> int -> int -> int
  = "cah_ocaml_loop_mod_fd"

(** Removes watched FD from [event_loop_box].
    @param loop Loop handle.
    @param fd File descriptor integer.
    @return Raw C status code. *)
external loop_remove_fd : event_loop_box -> int -> int
  = "cah_ocaml_loop_remove_fd"

(** Registers a timer on [event_loop_box].
    @param loop Loop handle.
    @param timeout_ms Timeout in milliseconds.
    @param cb Timer callback.
    @return [(rc, timer_id)]. *)
external loop_add_timer :
  event_loop_box ->
  int64 ->
  (int -> (int, int * string) result) ->
  int * int = "cah_ocaml_loop_add_timer"

(** Cancels a timer on [event_loop_box].
    @param loop Loop handle.
    @param timer_id Timer identifier.
    @return Raw C status code. *)
external loop_cancel_timer : event_loop_box -> int -> int
  = "cah_ocaml_loop_cancel_timer"

(** Wakes up [event_loop_box] from another thread.
    @param loop Loop handle.
    @return Raw C status code. *)
external loop_wakeup : event_loop_box -> int = "cah_ocaml_loop_wakeup"

(** Queries current monotonic/wall timestamp in milliseconds.
    @param () Unit argument.
    @return [(rc, timestamp_ms)]. *)
external loop_current_time_ms : unit -> int * int64
  = "cah_ocaml_loop_current_time_ms"

(** Locks [mutex_box] with runtime lock released.
    @param mtx Mutex handle.
    @return Raw C status code. *)
external mutex_lock : mutex_box -> int = "cah_ocaml_mutex_lock"

(** Unlocks [mutex_box].
    @param mtx Mutex handle.
    @return Raw C status code. *)
external mutex_unlock : mutex_box -> int = "cah_ocaml_mutex_unlock"

(** Waits on [cond_box] with [mutex_box].
    @param cond Condition variable handle.
    @param mtx Associated mutex handle.
    @return Raw C status code. *)
external cond_wait : cond_box -> mutex_box -> int = "cah_ocaml_cond_wait"

(** Signals one waiter on [cond_box].
    @param cond Condition variable handle.
    @return Raw C status code. *)
external cond_signal : cond_box -> int = "cah_ocaml_cond_signal"

(** Broadcasts to all waiters on [cond_box].
    @param cond Condition variable handle.
    @return Raw C status code. *)
external cond_broadcast : cond_box -> int = "cah_ocaml_cond_broadcast"

(** Pushes a task onto [thread_pool_box].
    @param pool Thread pool handle.
    @param cb Task closure.
    @return Raw C status code. *)
external thread_pool_push :
  thread_pool_box -> (unit -> (int, int * string) result) -> int
  = "cah_ocaml_thread_pool_push"

(** Creates an external [AbstractHttpThreadPool] delegating [push].
    @param dom Owning domain ID.
    @param push_cb External push gate closure.
    @return [(rc, thread_pool_box option)]. *)
external thread_pool_create_external :
  int ->
  (unit -> (int, int * string) result) ->
  int * thread_pool_box option = "cah_ocaml_thread_pool_create_external"

(** Creates a C thread-local storage key.
    @param dom Owning domain ID.
    @param dtor_opt Optional slot destructor.
    @return [(rc, tls_key_box option)]. *)
external tls_key_create :
  int -> (int -> unit) option -> int * tls_key_box option
  = "cah_ocaml_tls_key_create"

(** Stores integer [slot_id] in thread-local storage.
    @param key TLS key handle.
    @param slot_id Registry slot ID (`0` clears).
    @return Raw C status code. *)
external tls_set : tls_key_box -> int -> int = "cah_ocaml_tls_set"

(** Reads integer [slot_id] (`0` when unset) from thread-local storage.
    @param key TLS key handle.
    @return [(rc, slot_id)]. *)
external tls_get : tls_key_box -> int * int = "cah_ocaml_tls_get"

(** Creates a stackful/pthread C coroutine.
    @param dom Owning domain ID.
    @param stack_size Stack size in bytes (`0` for default).
    @param cb Coroutine entry closure.
    @return [(rc, coroutine_box option)]. *)
external coroutine_create :
  int ->
  int ->
  (unit -> (int, int * string) result) ->
  int * coroutine_box option = "cah_ocaml_coroutine_create"

(** Installs or clears global coroutine hooks.
    @param hooks_opt Optional 5-tuple of coroutine hook closures.
    @return Raw C status code. *)
external coroutine_set_hooks :
  ((int -> (int, int * string) result)
  * (int -> (int, int * string) result)
  * (int -> (int, int * string) result)
  * (unit -> (int, int * string) result)
  * (int -> (int, int * string) result))
  option ->
  int = "cah_ocaml_coroutine_set_hooks"

(** Resumes [coroutine_box] with runtime lock released.
    @param co Coroutine handle.
    @return Raw C status code. *)
external coroutine_resume : coroutine_box -> int = "cah_ocaml_coroutine_resume"

(** Yields from the currently active coroutine.
    @param () Unit argument.
    @return Raw C status code. *)
external coroutine_yield : unit -> int = "cah_ocaml_coroutine_yield"

(** Queries whether [coroutine_box] has finished.
    @param co Coroutine handle.
    @return [(rc, is_done)]. *)
external coroutine_is_done : coroutine_box -> int * bool
  = "cah_ocaml_coroutine_is_done"

(** Processes pending messages on [message_bus_box].
    @param bus Message bus handle.
    @return [(rc, processed_count)]. *)
external message_bus_process : message_bus_box -> int * int
  = "cah_ocaml_message_bus_process"

(** Spawns an actor on [message_bus_box].
    @param dom Owning domain ID.
    @param bus Message bus handle.
    @param name Actor name.
    @param state_slot Integer state slot ID.
    @param handler Actor message handler.
    @return [(rc, actor_box option)]. *)
external actor_spawn :
  int ->
  message_bus_box ->
  string ->
  int ->
  (int -> int -> (int, int * string) result) ->
  int * actor_box option = "cah_ocaml_actor_spawn"

(** Sends a message carrying [payload_slot] on [message_bus_box].
    @param bus Message bus handle.
    @param sender_opt Optional sender actor.
    @param receiver Target receiver actor.
    @param msg_type Message type integer.
    @param payload_slot Integer payload slot ID.
    @return Raw C status code. *)
external actor_send :
  message_bus_box -> actor_box option -> actor_box -> int -> int -> int
  = "cah_ocaml_actor_send"

(** Queries integer state slot ID on [actor_box].
    @param actor Actor handle.
    @return [(rc, state_slot)]. *)
external actor_get_state_slot : actor_box -> int * int
  = "cah_ocaml_actor_get_state_slot"

(** Queries actor name on [actor_box].
    @param actor Actor handle.
    @return [(rc, name)]. *)
external actor_get_name : actor_box -> int * string = "cah_ocaml_actor_get_name"

(** Installs or clears global actor hooks.
    @param hooks_opt Optional 7-tuple of actor hook closures.
    @return Raw C status code. *)
external actor_set_hooks :
  ((unit -> (int, int * string) result)
  * (int -> (int, int * string) result)
  * (int -> (int, int * string) result)
  * (int -> string -> int -> (int, int * string) result)
  * (int -> int -> int -> (int, int * string) result)
  * (int -> (int, int * string) result)
  * (int -> (string, int * string) result))
  option ->
  int = "cah_ocaml_actor_set_hooks"

(** Writes binary string [data] to [ipc_pipe_box].
    @param pipe IPC pipe handle.
    @param data Binary string to write.
    @return Raw C status code. *)
external ipc_pipe_write : ipc_pipe_box -> string -> int
  = "cah_ocaml_ipc_pipe_write"

(** Reads [len] bytes from [ipc_pipe_box].
    @param pipe IPC pipe handle.
    @param len Byte count to read.
    @return [(rc, binary_string)]. *)
external ipc_pipe_read : ipc_pipe_box -> int -> int * string
  = "cah_ocaml_ipc_pipe_read"

(** Spawns a child worker process and bidirectional IPC pipes.
    @param dom Owning domain ID.
    @return [(rc, (process_box * ipc_pipe_box * ipc_pipe_box) option)]. *)
external process_spawn :
  int -> int * (process_box * ipc_pipe_box * ipc_pipe_box) option
  = "cah_ocaml_process_spawn"

(** Waits for [process_box] to terminate and releases it.
    @param proc Process handle.
    @return [(rc, exit_code)]. *)
external process_wait_and_free : process_box -> int * int
  = "cah_ocaml_process_wait_and_free"

(** Installs or clears global process/IPC hooks.
    @param hooks_opt Optional 4-tuple of process hook closures.
    @return Raw C status code. *)
external process_set_hooks :
  ((unit -> (int * int * int, int * string) result)
  * (int -> (int, int * string) result)
  * (int -> string -> (int, int * string) result)
  * (int -> int -> (string, int * string) result))
  option ->
  int = "cah_ocaml_process_set_hooks"

(** Serializes [request_box] into an IPC byte buffer.
    @param req Request handle.
    @return [(rc, binary_string)]. *)
external ipc_serialize_request : request_box -> int * string
  = "cah_ocaml_ipc_serialize_request"

(** Deserializes an IPC byte buffer into [request_box].
    @param buf Serialized binary string.
    @param req Target request handle.
    @return Raw C status code. *)
external ipc_deserialize_request : string -> request_box -> int
  = "cah_ocaml_ipc_deserialize_request"

(** Serializes [response_box] into an IPC byte buffer.
    @param res Response handle.
    @return [(rc, binary_string)]. *)
external ipc_serialize_response : response_box -> int * string
  = "cah_ocaml_ipc_serialize_response"

(** Deserializes an IPC byte buffer into [response_box].
    @param buf Serialized binary string.
    @param res Target response handle.
    @return Raw C status code. *)
external ipc_deserialize_response : string -> response_box -> int
  = "cah_ocaml_ipc_deserialize_response"

(** Maps a CMP modality enum integer to an execution modality integer.
    @param cmp_mod C [enum CmpModality] integer.
    @return [(rc, exec_modality_int)]. *)
external cmp_modality_adapter : int -> int * int
  = "cah_ocaml_cmp_modality_adapter"

(** Injects CMP modality and thread limits into [config_box].
    @param cmp_mod C [enum CmpModality] integer.
    @param min_threads Minimum threads.
    @param max_threads Maximum threads.
    @param cfg Target config handle.
    @return Raw C status code. *)
external cmp_inject_config : int -> int -> int -> config_box -> int
  = "cah_ocaml_cmp_inject_config"

(** Creates a boxed [CmpProgressBinding].
    @param dom Owning domain ID.
    @param ui_slot UI component slot ID.
    @param ctx_slot Framework context slot ID.
    @param update_opt Optional progress callback.
    @param fw_opt Optional framework UI dispatch callback.
    @return [(rc, cmp_binding_box option)]. *)
external cmp_binding_create :
  int ->
  int ->
  int ->
  (int -> float -> (int, int * string) result) option ->
  (int -> int -> float -> (int, int * string) result) option ->
  int * cmp_binding_box option = "cah_ocaml_cmp_binding_create"

(** Sets [cancel_requested] on [cmp_binding_box].
    @param binding CMP binding handle.
    @param cancel Cancel flag boolean.
    @return Raw C status code. *)
external cmp_binding_set_cancel : cmp_binding_box -> bool -> int
  = "cah_ocaml_cmp_binding_set_cancel"

(** Invokes [cmp_http_progress_adapter].
    @param binding_opt Optional CMP binding handle.
    @param current_bytes Current bytes transferred.
    @param total_bytes Expected total bytes.
    @return Raw C status code. *)
external cmp_progress_adapter :
  cmp_binding_box option -> int64 -> int64 -> int
  = "cah_ocaml_cmp_progress_adapter"

(** Binds or detaches [cmp_binding_box] on [request_box].
    @param req Request handle.
    @param binding_opt Optional CMP binding handle.
    @return Raw C status code. *)
external cmp_bind_request : request_box -> cmp_binding_box option -> int
  = "cah_ocaml_cmp_bind_request"

(** Converts an OCaml [Unix.file_descr] into its underlying POSIX integer FD.
    @param fd OCaml [Unix.file_descr].
    @return Underlying integer file descriptor. *)
external unix_fd_to_int : Unix.file_descr -> int = "cah_ocaml_unix_fd_to_int"

(** Returns the integer identifier of the calling OCaml 5.5 domain.
    @param () Unit argument.
    @return Current [Domain.id] coerced to [int]. *)
let current_domain_id () = (Domain.self () :> int)

(** Validates that [box] has not been closed.
    @param resource Human-readable handle type name.
    @param operation Calling function name.
    @param box Custom-block handle to inspect.
    @return [Ok ()] when open, else [Error (Closed_handle { resource })]. *)
let ensure_open ~resource ~operation box =
  if box_is_closed box then
    Error (Error.make ~operation (Error.Closed_handle { resource }))
  else Ok ()

(** Validates that [box] is open and owned by the calling OCaml 5.5 domain.
    @param resource Human-readable handle type name.
    @param operation Calling function name.
    @param box Custom-block handle to inspect.
    @return [Ok ()] when open on its owner domain, else [Error]. *)
let ensure_domain_open ~resource ~operation box =
  if box_is_closed box then
    Error (Error.make ~operation (Error.Closed_handle { resource }))
  else
    let expected_domain = box_owner_domain box in
    let actual_domain = current_domain_id () in
    if Int.equal expected_domain actual_domain then Ok ()
    else
      Error
        (Error.make ~operation
           (Error.Domain_violation { expected_domain; actual_domain }))

(** Closes [box] idempotently and converts the C return code to [Error.t].
    @param operation Calling function name.
    @param box Custom-block handle to close.
    @return [Ok ()] or [Error err]. *)
let close_box ~operation box = Error.check_c_rc ~operation (box_close box)

(** Unpacks a C [(rc, opt)] constructor pair into [('a, Error.t) result].
    @param operation Calling constructor name.
    @param pair Tuple [(rc, value_opt)] returned by a C constructor stub.
    @return [Ok v] on success, else [Error err]. *)
let unwrap_created ~operation pair =
  match pair with
  | 0, Some v -> Ok v
  | 0, None ->
      Error (Error.make ~operation (Error.Null_pointer { parameter = operation }))
  | rc, _ -> Error (Error.of_c_rc ~operation rc)

(** Rejects strings containing NUL, CR, or LF control characters.
    @param field Logical parameter name.
    @param operation Calling function name.
    @param s String value to validate.
    @return [Ok ()] when free of [\x00], [\r], and [\n], else [Error Invalid_value]. *)
let ensure_no_crlf_nul ~field ~operation s =
  let len = String.length s in
  let rec loop i =
    if i >= len then Ok ()
    else
      let c = s.[i] in
      if Char.equal c '\x00' || Char.equal c '\r' || Char.equal c '\n' then
        Error
          (Error.make ~operation
             (Error.Invalid_value
                { field; reason = "contains forbidden CR, LF, or NUL byte" }))
      else loop (i + 1)
  in
  loop 0

(** Rejects strings containing embedded NUL bytes.
    @param field Logical parameter name.
    @param operation Calling function name.
    @param s String value to validate.
    @return [Ok ()] when free of [\x00], else [Error Invalid_value]. *)
let ensure_no_nul ~field ~operation s =
  if String.contains s '\x00' then
    Error
      (Error.make ~operation
         (Error.Invalid_value { field; reason = "contains embedded NUL byte" }))
  else Ok ()

(** Adapts an OCaml [('a, Error.t) result] into [('b, int * string) result].
    @param map_ok Pure encoder for the [Ok] payload.
    @param r SDK callback result.
    @return Wire result for C callback evaluation. *)
let encode_cb_result map_ok r =
  match r with
  | Ok v -> Ok (map_ok v)
  | Error err -> Error (Error.to_c_rc err, Error.to_string err)

(** Converts a C return code plus optional captured callback failure into
    [(unit, Error.t) result].
    @param operation Calling function name.
    @param rc C integer return code.
    @param cb_err Optional [(callback_name, detail)] pair from C slot.
    @return [Ok ()] or [Error err] preferring [Callback_failed] when present. *)
let check_rc_with_cb_error ~operation rc cb_err =
  match cb_err with
  | Some (callback, detail) ->
      Error (Error.make ~operation (Error.Callback_failed { callback; detail }))
  | None -> Error.check_c_rc ~operation rc

(** Thread-safe heterogeneous value slot table backed by [Stdlib.Type.Id]. *)
module Registry = struct
  (** Existential GADT pairing a [Type.Id.t] witness with its typed value. *)
  type packed =
    | Pack : 'a Type.Id.t * 'a -> packed  (** Existentially packed value. *)

  (** Mutex guarding concurrent cross-domain / worker-thread registry access. *)
  let mtx = Mutex.create ()

  (** Monotonic integer slot allocator (`>= 1`). *)
  let next_id = ref 0

  (** Hash table mapping positive integer slot IDs to [packed] entries. *)
  let table : (int, packed) Hashtbl.t = Hashtbl.create 64

  (** Allocates a fresh positive integer slot storing [value] tagged with [id].
      @param id Runtime type witness for ['a].
      @param value OCaml value to store.
      @return Positive integer slot identifier (`>= 1`). *)
  let alloc id value =
    Mutex.protect mtx (fun () ->
        incr next_id;
        let slot_id = !next_id in
        Hashtbl.replace table slot_id (Pack (id, value));
        slot_id)

  (** Looks up [slot_id] and proves equality with [id] via
      [Type.Id.provably_equal].
      @param resource Registry consumer name for diagnostics.
      @param operation Calling function name.
      @param id Expected runtime type witness.
      @param slot_id Integer slot identifier.
      @return [Ok (Some v)] when present and matching, [Ok None] when absent,
      or [Error Type_witness_mismatch] if witnesses differ. *)
  let find (type a) ~resource ~operation (id : a Type.Id.t) slot_id :
      (a option, Error.t) result =
    let entry_opt =
      Mutex.protect mtx (fun () -> Hashtbl.find_opt table slot_id)
    in
    match entry_opt with
    | None -> Ok None
    | Some (Pack (stored_id, v)) -> (
        match Type.Id.provably_equal id stored_id with
        | Some Type.Equal -> Ok (Some v)
        | None ->
            Error
              (Error.make ~operation
                 (Error.Type_witness_mismatch { resource; slot_id })))

  (** Replaces the value at an existing [slot_id] after checking [id].
      @param resource Registry consumer name.
      @param operation Calling function name.
      @param id Runtime type witness.
      @param slot_id Integer slot identifier.
      @param value Replacement value.
      @return [Ok ()] when updated, or [Error] if missing or mismatched. *)
  let replace (type a) ~resource ~operation (id : a Type.Id.t) slot_id
      (value : a) : (unit, Error.t) result =
    Mutex.protect mtx (fun () ->
        match Hashtbl.find_opt table slot_id with
        | None ->
            Error
              (Error.make ~operation (Error.Closed_handle { resource }))
        | Some (Pack (stored_id, _)) -> (
            match Type.Id.provably_equal id stored_id with
            | Some Type.Equal ->
                Hashtbl.replace table slot_id (Pack (id, value));
                Ok ()
            | None ->
                Error
                  (Error.make ~operation
                     (Error.Type_witness_mismatch { resource; slot_id }))))

  (** Removes [slot_id] from the registry.
      @param slot_id Integer slot identifier to release.
      @return [()]. *)
  let remove slot_id =
    Mutex.protect mtx (fun () -> Hashtbl.remove table slot_id)
end
