(** RFC 6750 Bearer and RFC 7617 HTTP Basic authentication helpers on
    [Request.t]. *)

(** Sets an RFC 6750 `Authorization: Bearer <token>` header on [req].
    @param token Non-empty Bearer access token (CR/LF/NUL-free).
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val set_bearer : string -> Request.t -> (unit, Error.t) result

(** Sets an RFC 7617 `Authorization: Basic <encoded>` header using a
    pre-encoded Base64 token on [req].
    @param encoded Pre-encoded Base64 `"username:password"` string.
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val set_basic_encoded : string -> Request.t -> (unit, Error.t) result

(** Base64-encodes [username] and [password] via
    [http_request_set_auth_basic_userpwd] and sets `Authorization: Basic ...`
    on [req].
    @param username Account username (must not contain `:` or CR/LF/NUL).
    @param password Account password (CR/LF/NUL-free).
    @param req Target request handle.
    @return [Ok ()] or [Error err]. *)
val set_basic_credentials :
  username:string -> password:string -> Request.t -> (unit, Error.t) result
