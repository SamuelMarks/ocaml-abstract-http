(** Strongly-typed RFC 6749 / 7009 / 7523 / 7636 / 7662 / 8628 OAuth 2.0 request
    builders, PKCE authorization URL builder, and loopback redirect interceptor. *)

(** Parameters for an RFC 6749 Resource Owner Password Credentials Grant. *)
type password_grant = {
  token_endpoint : string;  (** Token endpoint URL. *)
  username : string;  (** Resource owner username. *)
  password : string;  (** Resource owner password. *)
  client_id : string option;  (** Optional OAuth 2.0 client identifier. *)
  client_secret : string option;  (** Optional OAuth 2.0 client secret. *)
  scope : string option;  (** Optional space-delimited scope string. *)
}

(** Parameters for an RFC 6749 Refresh Token Grant. *)
type refresh_grant = {
  token_endpoint : string;  (** Token endpoint URL. *)
  refresh_token : string;  (** Issued refresh token string. *)
  client_id : string option;  (** Optional client identifier. *)
  client_secret : string option;  (** Optional client secret. *)
  scope : string option;  (** Optional scope string. *)
}

(** Parameters for an RFC 6749 / RFC 7636 Authorization Code + PKCE Grant. *)
type authorization_code_grant = {
  token_endpoint : string;  (** Token endpoint URL. *)
  code : string;  (** Authorization code returned by authorization server. *)
  redirect_uri : string option;  (** Optional redirect URI matching initial request. *)
  client_id : string option;  (** Optional client identifier. *)
  client_secret : string option;  (** Optional client secret. *)
  code_verifier : string option;  (** Optional RFC 7636 PKCE [code_verifier]. *)
}

(** Parameters for an RFC 6749 Client Credentials Grant. *)
type client_credentials_grant = {
  token_endpoint : string;  (** Token endpoint URL. *)
  client_id : string option;  (** Optional client identifier. *)
  client_secret : string option;  (** Optional client secret. *)
  scope : string option;  (** Optional scope string. *)
}

(** Parameters for an RFC 7523 JWT Bearer Assertion Grant. *)
type jwt_bearer_grant = {
  token_endpoint : string;  (** Token endpoint URL. *)
  assertion : string;  (** Compact-serialized signed JWT assertion. *)
  scope : string option;  (** Optional scope string. *)
}

(** Parameters for an RFC 8628 Device Authorization Request. *)
type device_authorization_params = {
  device_endpoint : string;  (** Device authorization endpoint URL. *)
  client_id : string;  (** Client identifier. *)
  scope : string option;  (** Optional scope string. *)
}

(** Parameters for an RFC 8628 Device Access Token Poll Request. *)
type device_token_params = {
  token_endpoint : string;  (** Token endpoint URL. *)
  client_id : string;  (** Client identifier. *)
  device_code : string;  (** Device verification code from authorization step. *)
}

(** Parameters for RFC 7009 Token Revocation and RFC 7662 Token Introspection. *)
type token_endpoint_op = {
  endpoint : string;  (** Revocation or introspection endpoint URL. *)
  token : string;  (** Access or refresh token to revoke or introspect. *)
  token_type_hint : string option;  (** Optional hint (e.g. ["access_token"] or ["refresh_token"]). *)
  client_id : string option;  (** Optional client identifier. *)
  client_secret : string option;  (** Optional client secret. *)
}

(** Parameters for building an RFC 6749 / RFC 7636 browser authorization URL. *)
type authorization_url_params = {
  auth_endpoint : string;  (** Authorization server endpoint URL. *)
  client_id : string;  (** Client identifier. *)
  response_type : string;  (** OAuth 2.0 [response_type] (typically ["code"]). *)
  redirect_uri : string option;  (** Optional redirect callback URI. *)
  scope : string option;  (** Optional space-delimited scope string. *)
  state : string option;  (** Optional CSRF protection [state] token. *)
  code_challenge : string option;  (** Optional RFC 7636 PKCE [code_challenge]. *)
  code_challenge_method : string option;  (** Optional PKCE method (e.g. ["S256"]). *)
}

(** Parsed redirect query parameters captured by [localhost_intercept]. *)
type intercept_result = {
  code : string option;  (** Captured [code] query parameter, if present. *)
  state : string option;  (** Captured [state] query parameter, if present. *)
  oauth_error : string option;  (** Captured [error] query parameter, if present. *)
  error_description : string option;  (** Captured [error_description] query parameter, if present. *)
}

(** Configures [req] (or allocates a fresh [Request.t] via [build_*]) for an
    OAuth 2.0 Password Grant (`http_request_init_oauth2_password_grant`).
    @param params Password grant parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
val init_password_grant : password_grant -> Request.t -> (unit, Error.t) result

(** Configures [req] for an OAuth 2.0 Refresh Token Grant
    (`http_request_init_oauth2_refresh_token_grant`).
    @param params Refresh grant parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
val init_refresh_token_grant :
  refresh_grant -> Request.t -> (unit, Error.t) result

(** Configures [req] for an OAuth 2.0 Authorization Code + PKCE Grant
    (`http_request_init_oauth2_authorization_code_grant`).
    @param params Authorization code grant parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
val init_authorization_code_grant :
  authorization_code_grant -> Request.t -> (unit, Error.t) result

(** Configures [req] for an OAuth 2.0 Client Credentials Grant
    (`http_request_init_oauth2_client_credentials_grant`).
    @param params Client credentials grant parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
val init_client_credentials_grant :
  client_credentials_grant -> Request.t -> (unit, Error.t) result

(** Configures [req] for an RFC 7523 JWT Bearer Grant
    (`http_request_init_oauth2_jwt_bearer_grant`).
    @param params JWT bearer grant parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
val init_jwt_bearer_grant :
  jwt_bearer_grant -> Request.t -> (unit, Error.t) result

(** Configures [req] for an RFC 8628 Device Authorization Request
    (`http_request_init_oauth2_device_authorization_request`).
    @param params Device authorization parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
val init_device_authorization :
  device_authorization_params -> Request.t -> (unit, Error.t) result

(** Configures [req] for an RFC 8628 Device Access Token Poll Request
    (`http_request_init_oauth2_device_access_token_request`).
    @param params Device token polling parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
val init_device_access_token :
  device_token_params -> Request.t -> (unit, Error.t) result

(** Configures [req] for an RFC 7009 Token Revocation Request
    (`http_request_init_oauth2_token_revocation`).
    @param params Token revocation parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
val init_token_revocation :
  token_endpoint_op -> Request.t -> (unit, Error.t) result

(** Configures [req] for an RFC 7662 Token Introspection Request
    (`http_request_init_oauth2_token_introspection`).
    @param params Token introspection parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
val init_token_introspection :
  token_endpoint_op -> Request.t -> (unit, Error.t) result

(** Constructs a URL-encoded OAuth 2.0 authorization redirect URL
    (`http_oauth2_build_authorization_url`).
    @param params Authorization URL parameters.
    @return [Ok url_string] or [Error err]. *)
val build_authorization_url :
  authorization_url_params -> (string, Error.t) result

(** Accepts a single OAuth 2.0 loopback browser redirect on `127.0.0.1:<port>`
    with the OCaml 5.5 runtime lock released (`http_oauth2_localhost_intercept`).
    @param html_response Optional complete HTTP/1.1 response sent to browser.
    @param port Validated explicit TCP port (`1..65535`).
    @return [Ok intercept_result] or [Error err]. *)
val localhost_intercept :
  ?html_response:string -> Types.Port.t -> (intercept_result, Error.t) result
