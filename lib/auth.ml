(** Implementation of Bearer and Basic HTTP authentication helpers. *)

open Result_syntax

(** Sets an RFC 6750 `Authorization: Bearer <token>` header on [req].
    @param token Non-empty Bearer access token.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let set_bearer token req =
  let* rbox = Request.to_raw_box req in
  let* () =
    Result_syntax.guard
      (String.length token > 0)
      (fun () ->
        Error.make ~operation:"Auth.set_bearer"
          (Error.Invalid_value
             { field = "token"; reason = "Bearer token must be non-empty" }))
  in
  let* () =
    Ffi_bridge.ensure_no_crlf_nul ~field:"token" ~operation:"Auth.set_bearer"
      token
  in
  Error.check_c_rc ~operation:"http_request_set_auth_bearer"
    (Ffi_bridge.auth_bearer rbox token)

(** Sets an RFC 7617 `Authorization: Basic <encoded>` header on [req].
    @param encoded Pre-encoded Base64 token.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let set_basic_encoded encoded req =
  let* rbox = Request.to_raw_box req in
  let* () =
    Result_syntax.guard
      (String.length encoded > 0)
      (fun () ->
        Error.make ~operation:"Auth.set_basic_encoded"
          (Error.Invalid_value
             { field = "encoded"; reason = "Basic token must be non-empty" }))
  in
  let* () =
    Ffi_bridge.ensure_no_crlf_nul ~field:"encoded"
      ~operation:"Auth.set_basic_encoded" encoded
  in
  Error.check_c_rc ~operation:"http_request_set_auth_basic"
    (Ffi_bridge.auth_basic rbox encoded)

(** Base64-encodes [username] and [password] and sets `Authorization: Basic ...`
    on [req].
    @param username Account username.
    @param password Account password.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
let set_basic_credentials ~username ~password req =
  let* rbox = Request.to_raw_box req in
  let* () =
    Result_syntax.guard
      (not (String.contains username ':'))
      (fun () ->
        Error.make ~operation:"Auth.set_basic_credentials"
          (Error.Invalid_value
             {
               field = "username";
               reason = "RFC 7617 Basic username must not contain ':'";
             }))
  in
  let* () =
    Ffi_bridge.ensure_no_crlf_nul ~field:"username"
      ~operation:"Auth.set_basic_credentials" username
  in
  let* () =
    Ffi_bridge.ensure_no_crlf_nul ~field:"password"
      ~operation:"Auth.set_basic_credentials" password
  in
  Error.check_c_rc ~operation:"http_request_set_auth_basic_userpwd"
    (Ffi_bridge.auth_basic_userpwd rbox username password)
