(** RFC 6265 cookie records and persistent [HttpCookieJar] handle management. *)

(** Immutable snapshot of an RFC 6265 cookie entry. *)
module Cookie : sig
  (** Structured representation of a stored HTTP cookie. *)
  type t = {
    name : string;  (** Cookie identifier token. *)
    value : string;  (** Cookie value string. *)
    domain : string option;  (** Optional RFC 6265 [Domain] attribute. *)
    path : string option;  (** Optional RFC 6265 [Path] attribute. *)
    same_site : string option;  (** Optional [SameSite] policy ([Lax], [Strict], [None]). *)
    expires : int64;  (** Unix epoch expiration timestamp (`0L` for session cookies). *)
    secure : bool;  (** [true] when restricted to HTTPS transport. *)
    http_only : bool;  (** [true] when hidden from client-side scripts. *)
  }

  (** Tests structural equality between two [Cookie.t] records.
      @param a First cookie record.
      @param b Second cookie record.
      @return [true] when all fields match. *)
  val equal : t -> t -> bool

  (** Pretty-prints a [Cookie.t] onto [fmt].
      @param fmt Destination formatter.
      @param c Cookie record to render.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** Abstract handle to a C [HttpCookieJar]. *)
type t

(** Allocates an empty [Cookie_jar.t].
    @param () Unit argument.
    @return [Ok jar] or [Error Out_of_memory]. *)
val create : unit -> (t, Error.t) result

(** Idempotently releases C memory owned by [jar].
    @param jar Cookie jar handle to close.
    @return [Ok ()] or [Error err]. *)
val close : t -> (unit, Error.t) result

(** Checks whether [jar] has already been closed.
    @param jar Cookie jar handle to inspect.
    @return [true] if closed, [false] if open. *)
val is_closed : t -> bool

(** Bracketed helper allocating a [Cookie_jar.t], running [f], and closing
    unconditionally.
    @param f Computation receiving the open [Cookie_jar.t].
    @return Result of [f] combined with cleanup via [Error.keep_first]. *)
val with_jar : (t -> ('a, Error.t) result) -> ('a, Error.t) result

(** Inserts or updates a simple [(name, value)] cookie in [jar].
    @param name Non-empty cookie name (CR/LF/NUL rejected).
    @param value Cookie value (CR/LF/NUL rejected).
    @param jar Target cookie jar handle.
    @return [Ok ()] or [Error err]. *)
val set : string -> string -> t -> (unit, Error.t) result

(** Looks up a cookie value by [name] (`Ok None` when absent).
    @param name Cookie name to look up.
    @param jar Cookie jar handle to query.
    @return [Ok (Some value)], [Ok None], or [Error Closed_handle]. *)
val get : string -> t -> (string option, Error.t) result

(** Parses a raw RFC 6265 [Set-Cookie] header value into [jar].
    @param raw_set_cookie Raw [Set-Cookie] header value.
    @param jar Target cookie jar handle.
    @return [Ok ()] or [Error err]. *)
val parse_set_cookie : string -> t -> (unit, Error.t) result

(** Builds an outgoing RFC 6265 [Cookie] header string filtered for
    [?request_url] (`Ok None` when no cookies match).
    @param request_url Optional target URL for Domain/Path/Secure filtering.
    @param jar Source cookie jar handle.
    @return [Ok (Some header_val)], [Ok None], or [Error err]. *)
val build_header : ?request_url:string -> t -> (string option, Error.t) result

(** Returns the number of cookies currently stored in [jar].
    @param jar Cookie jar handle to inspect.
    @return [Ok count] or [Error Closed_handle]. *)
val count : t -> (int, Error.t) result

(** Materializes all stored cookies in [jar] as immutable [Cookie.t] records.
    @param jar Cookie jar handle to snapshot.
    @return [Ok cookies] or [Error Closed_handle]. *)
val cookies : t -> (Cookie.t list, Error.t) result

(** Internal accessor returning the underlying [Ffi_bridge.cookie_jar_box] when
    open.
    @param jar Cookie jar handle.
    @return [Ok raw_box] or [Error Closed_handle]. *)
val to_raw_box : t -> (Ffi_bridge.cookie_jar_box, Error.t) result
