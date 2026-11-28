(** Implementation of RFC 6265 [Cookie] records and [Cookie_jar] handle
    operations. *)

open Result_syntax

(** Immutable snapshot of an RFC 6265 cookie entry. *)
module Cookie = struct
  (** Structured representation of a stored HTTP cookie. *)
  type t = {
    name : string;  (** Cookie identifier token. *)
    value : string;  (** Cookie value string. *)
    domain : string option;  (** Optional RFC 6265 [Domain] attribute. *)
    path : string option;  (** Optional RFC 6265 [Path] attribute. *)
    same_site : string option;  (** Optional [SameSite] policy. *)
    expires : int64;  (** Unix epoch expiration timestamp. *)
    secure : bool;  (** [true] when restricted to HTTPS transport. *)
    http_only : bool;  (** [true] when hidden from client-side scripts. *)
  }

  (** Tests structural equality between two [Cookie.t] records.
      @param a First cookie record.
      @param b Second cookie record.
      @return [true] when all fields match. *)
  let equal a b =
    String.equal a.name b.name
    && String.equal a.value b.value
    && Option.equal String.equal a.domain b.domain
    && Option.equal String.equal a.path b.path
    && Option.equal String.equal a.same_site b.same_site
    && Int64.equal a.expires b.expires
    && Bool.equal a.secure b.secure
    && Bool.equal a.http_only b.http_only

  (** Pretty-prints a [Cookie.t] onto [fmt].
      @param fmt Destination formatter.
      @param c Cookie record to render.
      @return [()]. *)
  let pp fmt c =
    Format.fprintf fmt "%s=%s(secure=%b,http_only=%b,expires=%Ld)" c.name
      c.value c.secure c.http_only c.expires
end

(** Boxed C [HttpCookieJar] handle. *)
type t = Ffi_bridge.cookie_jar_box

(** Allocates an empty [Cookie_jar.t].
    @param () Unit argument.
    @return [Ok jar] or [Error Out_of_memory]. *)
let create () =
  Ffi_bridge.unwrap_created ~operation:"Cookie_jar.create"
    (Ffi_bridge.cookie_jar_create (Ffi_bridge.current_domain_id ()))

(** Idempotently releases C memory owned by [jar].
    @param jar Cookie jar handle to close.
    @return [Ok ()] or [Error err]. *)
let close jar = Ffi_bridge.close_box ~operation:"Cookie_jar.close" jar

(** Checks whether [jar] has already been closed.
    @param jar Cookie jar handle to inspect.
    @return [true] if closed, [false] if open. *)
let is_closed jar = Ffi_bridge.box_is_closed jar

(** Bracketed helper allocating a [Cookie_jar.t], running [f], and closing
    unconditionally.
    @param f Computation receiving the open [Cookie_jar.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
let with_jar f = Result_syntax.protect ~acquire:create ~release:close f

(** Inserts or updates a simple [(name, value)] cookie in [jar].
    @param name Non-empty cookie name.
    @param value Cookie value.
    @param jar Target cookie jar handle.
    @return [Ok ()] or [Error err]. *)
let set name value jar =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Cookie_jar" ~operation:"Cookie_jar.set"
      jar
  in
  let* () =
    Result_syntax.guard
      (String.length name > 0)
      (fun () ->
        Error.make ~operation:"Cookie_jar.set"
          (Error.Invalid_value
             { field = "name"; reason = "cookie name must be non-empty" }))
  in
  let* () =
    Ffi_bridge.ensure_no_crlf_nul ~field:"name" ~operation:"Cookie_jar.set" name
  in
  let* () =
    Ffi_bridge.ensure_no_crlf_nul ~field:"value" ~operation:"Cookie_jar.set"
      value
  in
  Error.check_c_rc ~operation:"http_cookie_jar_set"
    (Ffi_bridge.cookie_jar_set jar name value)

(** Looks up a cookie value by [name] (`Ok None` when absent).
    @param name Cookie name to look up.
    @param jar Cookie jar handle to query.
    @return [Ok (Some value)], [Ok None], or [Error Closed_handle]. *)
let get name jar =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Cookie_jar" ~operation:"Cookie_jar.get"
      jar
  in
  let* () =
    Ffi_bridge.ensure_no_nul ~field:"name" ~operation:"Cookie_jar.get" name
  in
  let _rc, found = Ffi_bridge.cookie_jar_get jar name in
  Ok found

(** Parses a raw RFC 6265 [Set-Cookie] header value into [jar].
    @param raw_set_cookie Raw [Set-Cookie] header value.
    @param jar Target cookie jar handle.
    @return [Ok ()] or [Error err]. *)
let parse_set_cookie raw_set_cookie jar =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Cookie_jar"
      ~operation:"Cookie_jar.parse_set_cookie" jar
  in
  let* () =
    Ffi_bridge.ensure_no_crlf_nul ~field:"set_cookie"
      ~operation:"Cookie_jar.parse_set_cookie" raw_set_cookie
  in
  Error.check_c_rc ~operation:"http_cookie_jar_parse_set_cookie"
    (Ffi_bridge.cookie_jar_parse_set_cookie jar raw_set_cookie)

(** Builds an outgoing RFC 6265 [Cookie] header string filtered for
    [?request_url].
    @param request_url Optional target URL.
    @param jar Source cookie jar handle.
    @return [Ok (Some header_val)], [Ok None], or [Error err]. *)
let build_header ?request_url jar =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Cookie_jar"
      ~operation:"Cookie_jar.build_header" jar
  in
  let* () =
    match request_url with
    | None -> Ok ()
    | Some u ->
        Ffi_bridge.ensure_no_nul ~field:"request_url"
          ~operation:"Cookie_jar.build_header" u
  in
  let rc, hdr_opt = Ffi_bridge.cookie_jar_build_header jar request_url in
  let* () = Error.check_c_rc ~operation:"http_cookie_jar_build_header" rc in
  Ok hdr_opt

(** Returns the number of cookies currently stored in [jar].
    @param jar Cookie jar handle to inspect.
    @return [Ok count] or [Error Closed_handle]. *)
let count jar =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Cookie_jar" ~operation:"Cookie_jar.count"
      jar
  in
  let _rc, n = Ffi_bridge.cookie_jar_count jar in
  Ok n

(** Materializes all stored cookies in [jar] as immutable [Cookie.t] records.
    @param jar Cookie jar handle to snapshot.
    @return [Ok cookies] or [Error Closed_handle]. *)
let cookies jar =
  let* n = count jar in
  let rec loop i acc =
    if i < 0 then Ok acc
    else
      let _rc, item = Ffi_bridge.cookie_jar_nth jar i in
      let cur =
        Option.map
          (fun (name, value, domain, path, same_site, expires, secure, http_only)
             ->
            {
              Cookie.name;
              value;
              domain;
              path;
              same_site;
              expires;
              secure;
              http_only;
            })
          item
        |> Option.to_list
      in
      loop (i - 1) (cur @ acc)
  in
  loop (n - 1) []

(** Internal accessor returning the underlying [Ffi_bridge.cookie_jar_box].
    @param jar Cookie jar handle.
    @return [Ok raw_box] or [Error Closed_handle]. *)
let to_raw_box jar =
  let* () =
    Ffi_bridge.ensure_open ~resource:"Cookie_jar"
      ~operation:"Cookie_jar.to_raw_box" jar
  in
  Ok jar
