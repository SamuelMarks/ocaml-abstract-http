(** Implementation of all 9 RFC OAuth 2.0 request initializers, authorization
    URL construction, and loopback redirect interception. *)

open Result_syntax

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
  code : string;  (** Authorization code. *)
  redirect_uri : string option;  (** Optional redirect URI. *)
  client_id : string option;  (** Optional client identifier. *)
  client_secret : string option;  (** Optional client secret. *)
  code_verifier : string option;  (** Optional RFC 7636 PKCE verifier. *)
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
  assertion : string;  (** Signed JWT assertion. *)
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
  device_code : string;  (** Device verification code. *)
}

(** Parameters for RFC 7009 Token Revocation and RFC 7662 Token Introspection. *)
type token_endpoint_op = {
  endpoint : string;  (** Revocation or introspection endpoint URL. *)
  token : string;  (** Token to revoke or introspect. *)
  token_type_hint : string option;  (** Optional token type hint. *)
  client_id : string option;  (** Optional client identifier. *)
  client_secret : string option;  (** Optional client secret. *)
}

(** Parameters for building an RFC 6749 / RFC 7636 browser authorization URL. *)
type authorization_url_params = {
  auth_endpoint : string;  (** Authorization server endpoint URL. *)
  client_id : string;  (** Client identifier. *)
  response_type : string;  (** OAuth 2.0 [response_type]. *)
  redirect_uri : string option;  (** Optional redirect callback URI. *)
  scope : string option;  (** Optional scope string. *)
  state : string option;  (** Optional CSRF protection [state] token. *)
  code_challenge : string option;  (** Optional PKCE [code_challenge]. *)
  code_challenge_method : string option;  (** Optional PKCE challenge method. *)
}

(** Parsed redirect query parameters captured by [localhost_intercept]. *)
type intercept_result = {
  code : string option;  (** Captured [code] query parameter. *)
  state : string option;  (** Captured [state] query parameter. *)
  oauth_error : string option;  (** Captured [error] query parameter. *)
  error_description : string option;  (** Captured [error_description] query parameter. *)
}

(** Validates non-empty required C strings and NUL-free optional C strings.
    @param operation Calling function name.
    @param req_fields List of [(field_name, required_string)] pairs.
    @param opt_fields List of [(field_name, optional_string)] pairs.
    @return [Ok ()] or [Error Invalid_value]. *)
let check_strings ~operation req_fields opt_fields =
  let* () =
    Result_syntax.iter_list
      (fun (field, s) ->
        let* () =
          Result_syntax.guard
            (String.length s > 0)
            (fun () ->
              Error.make ~operation
                (Error.Invalid_value { field; reason = "must be non-empty" }))
        in
        Ffi_bridge.ensure_no_nul ~field ~operation s)
      req_fields
  in
  Result_syntax.iter_list
    (fun (field, opt) ->
      match opt with
      | None -> Ok ()
      | Some s -> Ffi_bridge.ensure_no_nul ~field ~operation s)
    opt_fields

(** Configures [req] for an OAuth 2.0 Password Grant.
    @param params Password grant parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
let init_password_grant (params : password_grant) req =
  let operation = "Oauth2.init_password_grant" in
  let* rbox = Request.to_raw_box req in
  let* () =
    check_strings ~operation
      [
        ("token_endpoint", params.token_endpoint);
        ("username", params.username);
        ("password", params.password);
      ]
      [
        ("client_id", params.client_id);
        ("client_secret", params.client_secret);
        ("scope", params.scope);
      ]
  in
  Error.check_c_rc ~operation
    (Ffi_bridge.oauth2_password rbox params.token_endpoint params.username
       params.password params.client_id params.client_secret params.scope)

(** Configures [req] for an OAuth 2.0 Refresh Token Grant.
    @param params Refresh grant parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
let init_refresh_token_grant (params : refresh_grant) req =
  let operation = "Oauth2.init_refresh_token_grant" in
  let* rbox = Request.to_raw_box req in
  let* () =
    check_strings ~operation
      [
        ("token_endpoint", params.token_endpoint);
        ("refresh_token", params.refresh_token);
      ]
      [
        ("client_id", params.client_id);
        ("client_secret", params.client_secret);
        ("scope", params.scope);
      ]
  in
  Error.check_c_rc ~operation
    (Ffi_bridge.oauth2_refresh rbox params.token_endpoint params.refresh_token
       params.client_id params.client_secret params.scope)

(** Configures [req] for an OAuth 2.0 Authorization Code + PKCE Grant.
    @param params Authorization code grant parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
let init_authorization_code_grant (params : authorization_code_grant) req =
  let operation = "Oauth2.init_authorization_code_grant" in
  let* rbox = Request.to_raw_box req in
  let* () =
    check_strings ~operation
      [ ("token_endpoint", params.token_endpoint); ("code", params.code) ]
      [
        ("redirect_uri", params.redirect_uri);
        ("client_id", params.client_id);
        ("client_secret", params.client_secret);
        ("code_verifier", params.code_verifier);
      ]
  in
  Error.check_c_rc ~operation
    (Ffi_bridge.oauth2_auth_code rbox params.token_endpoint params.code
       params.redirect_uri params.client_id params.client_secret
       params.code_verifier)

(** Configures [req] for an OAuth 2.0 Client Credentials Grant.
    @param params Client credentials grant parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
let init_client_credentials_grant (params : client_credentials_grant) req =
  let operation = "Oauth2.init_client_credentials_grant" in
  let* rbox = Request.to_raw_box req in
  let* () =
    check_strings ~operation
      [ ("token_endpoint", params.token_endpoint) ]
      [
        ("client_id", params.client_id);
        ("client_secret", params.client_secret);
        ("scope", params.scope);
      ]
  in
  Error.check_c_rc ~operation
    (Ffi_bridge.oauth2_client_creds rbox params.token_endpoint params.client_id
       params.client_secret params.scope)

(** Configures [req] for an RFC 7523 JWT Bearer Grant.
    @param params JWT bearer grant parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
let init_jwt_bearer_grant (params : jwt_bearer_grant) req =
  let operation = "Oauth2.init_jwt_bearer_grant" in
  let* rbox = Request.to_raw_box req in
  let* () =
    check_strings ~operation
      [
        ("token_endpoint", params.token_endpoint);
        ("assertion", params.assertion);
      ]
      [ ("scope", params.scope) ]
  in
  Error.check_c_rc ~operation
    (Ffi_bridge.oauth2_jwt_bearer rbox params.token_endpoint params.assertion
       params.scope)

(** Configures [req] for an RFC 8628 Device Authorization Request.
    @param params Device authorization parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
let init_device_authorization (params : device_authorization_params) req =
  let operation = "Oauth2.init_device_authorization" in
  let* rbox = Request.to_raw_box req in
  let* () =
    check_strings ~operation
      [
        ("device_endpoint", params.device_endpoint);
        ("client_id", params.client_id);
      ]
      [ ("scope", params.scope) ]
  in
  Error.check_c_rc ~operation
    (Ffi_bridge.oauth2_device_auth rbox params.device_endpoint params.client_id
       params.scope)

(** Configures [req] for an RFC 8628 Device Access Token Poll Request.
    @param params Device token polling parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
let init_device_access_token (params : device_token_params) req =
  let operation = "Oauth2.init_device_access_token" in
  let* rbox = Request.to_raw_box req in
  let* () =
    check_strings ~operation
      [
        ("token_endpoint", params.token_endpoint);
        ("client_id", params.client_id);
        ("device_code", params.device_code);
      ]
      []
  in
  Error.check_c_rc ~operation
    (Ffi_bridge.oauth2_device_token rbox params.token_endpoint params.client_id
       params.device_code)

(** Configures [req] for an RFC 7009 Token Revocation Request.
    @param params Token revocation parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
let init_token_revocation (params : token_endpoint_op) req =
  let operation = "Oauth2.init_token_revocation" in
  let* rbox = Request.to_raw_box req in
  let* () =
    check_strings ~operation
      [ ("endpoint", params.endpoint); ("token", params.token) ]
      [
        ("token_type_hint", params.token_type_hint);
        ("client_id", params.client_id);
        ("client_secret", params.client_secret);
      ]
  in
  Error.check_c_rc ~operation
    (Ffi_bridge.oauth2_revoke rbox params.endpoint params.token
       params.token_type_hint params.client_id params.client_secret)

(** Configures [req] for an RFC 7662 Token Introspection Request.
    @param params Token introspection parameters.
    @param req Target open [Request.t].
    @return [Ok ()] or [Error err]. *)
let init_token_introspection (params : token_endpoint_op) req =
  let operation = "Oauth2.init_token_introspection" in
  let* rbox = Request.to_raw_box req in
  let* () =
    check_strings ~operation
      [ ("endpoint", params.endpoint); ("token", params.token) ]
      [
        ("token_type_hint", params.token_type_hint);
        ("client_id", params.client_id);
        ("client_secret", params.client_secret);
      ]
  in
  Error.check_c_rc ~operation
    (Ffi_bridge.oauth2_introspect rbox params.endpoint params.token
       params.token_type_hint params.client_id params.client_secret)

(** Constructs a URL-encoded OAuth 2.0 authorization redirect URL.
    @param params Authorization URL parameters.
    @return [Ok url_string] or [Error err]. *)
let build_authorization_url (params : authorization_url_params) =
  let operation = "Oauth2.build_authorization_url" in
  let* () =
    check_strings ~operation
      [
        ("auth_endpoint", params.auth_endpoint);
        ("client_id", params.client_id);
        ("response_type", params.response_type);
      ]
      [
        ("redirect_uri", params.redirect_uri);
        ("scope", params.scope);
        ("state", params.state);
        ("code_challenge", params.code_challenge);
        ("code_challenge_method", params.code_challenge_method);
      ]
  in
  Ffi_bridge.unwrap_created ~operation
    (Ffi_bridge.oauth2_build_url params.auth_endpoint params.client_id
       params.response_type params.redirect_uri params.scope params.state
       params.code_challenge params.code_challenge_method)

(** Default HTTP/1.1 browser response returned by [localhost_intercept]. *)
let default_intercept_html =
  "HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nConnection: close\r\n\r\n<html><body>Authentication complete.</body></html>"

(** Accepts a single OAuth 2.0 loopback browser redirect on `127.0.0.1:<port>`.
    @param html_response Optional complete HTTP/1.1 response sent to browser.
    @param port Validated explicit TCP port (`1..65535`).
    @return [Ok intercept_result] or [Error err]. *)
let localhost_intercept ?(html_response = default_intercept_html) port =
  let operation = "Oauth2.localhost_intercept" in
  let p_int = Types.Port.to_int port in
  let* () =
    Result_syntax.guard (p_int > 0) (fun () ->
        Error.make ~operation
          (Error.Invalid_value
             { field = "port"; reason = "OAuth2 intercept port must be >= 1" }))
  in
  let* () =
    Ffi_bridge.ensure_no_nul ~field:"html_response" ~operation html_response
  in
  let+ code, state, oauth_error, error_description =
    Ffi_bridge.unwrap_created ~operation
      (Ffi_bridge.oauth2_intercept p_int html_response)
  in
  { code; state; oauth_error; error_description }
