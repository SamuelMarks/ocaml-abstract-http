(** Validated domain newtypes, HTTP protocol enumerations, and immutable bitmask sets.

    All raw integer boundaries (`1..65535` ports, non-negative timeouts, `100..599` HTTP status
    codes, RFC 9110 header tokens, and protocol bitmasks) are validated at construction time
    into strongly-typed abstract or closed sum types returning [('a, Error.t) result]. *)

(** Validated TCP/UDP port number (`1..65535`, plus [ephemeral] `0` for OS-assigned bind ports). *)
module Port : sig
  (** Abstract validated port number. *)
  type t

  (** Ephemeral port `0` requesting an OS-assigned loopback/listener port. *)
  val ephemeral : t

  (** Validates an explicit network port in `1..65535`.
      @param n Candidate port integer.
      @return [Ok port] when `1 <= n && n <= 65535`, or [Error Invalid_value] otherwise. *)
  val of_int : int -> (t, Error.t) result

  (** Validates either ephemeral port `0` or an explicit port in `1..65535`.
      @param n Candidate port integer.
      @return [Ok port] when `0 <= n && n <= 65535`, or [Error Invalid_value] otherwise. *)
  val of_int_or_ephemeral : int -> (t, Error.t) result

  (** Extracts the underlying integer port (`0..65535`).
      @param port Validated port value.
      @return Underlying integer port number. *)
  val to_int : t -> int

  (** Tests equality between two [Port.t] values.
      @param a First port.
      @param b Second port.
      @return [true] when both represent the same port number. *)
  val equal : t -> t -> bool

  (** Total ordering over [Port.t] values.
      @param a First port.
      @param b Second port.
      @return Negative, zero, or positive ordering integer. *)
  val compare : t -> t -> int

  (** Formats [port] as a decimal string.
      @param port Validated port value.
      @return Decimal port string. *)
  val to_string : t -> string

  (** Pretty-prints [port] onto [fmt].
      @param fmt Destination formatter.
      @param port Validated port value.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** Validated non-negative duration in milliseconds (`0L` denotes transport default / infinite). *)
module Timeout_ms : sig
  (** Abstract non-negative millisecond duration. *)
  type t

  (** Default zero timeout (`0L`) delegating to transport defaults. *)
  val default : t

  (** Standard 3,000ms reconnect timeout (`3_000L`). *)
  val seconds_3 : t

  (** Standard 30,000ms request timeout (`30_000L`). *)
  val seconds_30 : t

  (** Validates a 64-bit millisecond timeout (`>= 0L`).
      @param ms Candidate duration in milliseconds.
      @return [Ok timeout] when `ms >= 0L`, or [Error Invalid_value] when negative. *)
  val of_int64 : int64 -> (t, Error.t) result

  (** Validates an OCaml [int] millisecond timeout (`>= 0`).
      @param ms Candidate duration in milliseconds.
      @return [Ok timeout] when `ms >= 0`, or [Error Invalid_value] when negative. *)
  val of_int : int -> (t, Error.t) result

  (** Extracts the underlying 64-bit millisecond count.
      @param t Validated timeout value.
      @return Non-negative `int64` duration in milliseconds. *)
  val to_int64 : t -> int64

  (** Tests equality between two [Timeout_ms.t] values.
      @param a First timeout.
      @param b Second timeout.
      @return [true] when equal. *)
  val equal : t -> t -> bool

  (** Total ordering over [Timeout_ms.t] values.
      @param a First timeout.
      @param b Second timeout.
      @return Negative, zero, or positive ordering integer. *)
  val compare : t -> t -> int

  (** Formats [t] with `"ms"` suffix.
      @param t Validated timeout value.
      @return Human-readable duration string (e.g. `"250ms"`). *)
  val to_string : t -> string

  (** Pretty-prints [t] onto [fmt].
      @param fmt Destination formatter.
      @param t Validated timeout value.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** Validated RFC 9110 HTTP status code (`100..599`) and response class taxonomy. *)
module Status_code : sig
  (** RFC 9110 five-way HTTP status code classification. *)
  type status_class =
    | Informational  (** `100..199` provisional informational status. *)
    | Success  (** `200..299` successful completion status. *)
    | Redirection  (** `300..399` further redirection action required. *)
    | Client_error  (** `400..499` client request error status. *)
    | Server_error  (** `500..599` upstream/origin server error status. *)

  (** Abstract validated HTTP status code (`100..599`). *)
  type t

  (** Validates an integer HTTP status code in `100..599`.
      @param code Candidate HTTP status integer.
      @return [Ok status] when `100 <= code && code <= 599`, or [Error Invalid_value]. *)
  val of_int : int -> (t, Error.t) result

  (** Extracts the integer HTTP status code (`100..599`).
      @param s Validated status code.
      @return Integer HTTP status code. *)
  val to_int : t -> int

  (** Classifies [s] into its RFC 9110 [status_class].
      @param s Validated status code.
      @return Corresponding [status_class] variant. *)
  val classify : t -> status_class

  (** Checks whether [s] is `1xx` [Informational].
      @param s Validated status code.
      @return [true] when `100 <= to_int s <= 199`. *)
  val is_informational : t -> bool

  (** Checks whether [s] is `2xx` [Success].
      @param s Validated status code.
      @return [true] when `200 <= to_int s <= 299`. *)
  val is_success : t -> bool

  (** Checks whether [s] is `3xx` [Redirection].
      @param s Validated status code.
      @return [true] when `300 <= to_int s <= 399`. *)
  val is_redirect : t -> bool

  (** Checks whether [s] is `4xx` [Client_error].
      @param s Validated status code.
      @return [true] when `400 <= to_int s <= 499`. *)
  val is_client_error : t -> bool

  (** Checks whether [s] is `5xx` [Server_error].
      @param s Validated status code.
      @return [true] when `500 <= to_int s <= 599`. *)
  val is_server_error : t -> bool

  (** Tests equality between two [status_class] values.
      @param a First status class.
      @param b Second status class.
      @return [true] when identical. *)
  val equal_class : status_class -> status_class -> bool

  (** Tests equality between two [Status_code.t] values.
      @param a First status code.
      @param b Second status code.
      @return [true] when equal. *)
  val equal : t -> t -> bool

  (** Total ordering over [Status_code.t] values.
      @param a First status code.
      @param b Second status code.
      @return Negative, zero, or positive ordering integer. *)
  val compare : t -> t -> int

  (** Formats [s] as a 3-digit string.
      @param s Validated status code.
      @return Three-digit status string. *)
  val to_string : t -> string

  (** Pretty-prints [s] onto [fmt].
      @param fmt Destination formatter.
      @param s Validated status code.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** RFC 9110 Section 5.1 token-validated HTTP header field name (preventing CRLF/NUL injection). *)
module Header_name : sig
  (** Abstract RFC 9110 validated HTTP header field name. *)
  type t

  (** Validates a non-empty ASCII RFC 9110 `tchar` token string.
      @param raw Candidate header name string.
      @return [Ok name] when non-empty and composed strictly of valid `tchar` bytes, else [Error Invalid_value]. *)
  val of_string : string -> (t, Error.t) result

  (** Returns the original validated header name spelling.
      @param h Validated header name.
      @return Header field name string. *)
  val to_string : t -> string

  (** Returns the canonical ASCII-lowercased representation of [h].
      @param h Validated header name.
      @return Lowercased header field name string. *)
  val lowercase : t -> string

  (** Case-insensitive RFC 9110 header name equality.
      @param a First header name.
      @param b Second header name.
      @return [true] when [lowercase a = lowercase b]. *)
  val equal : t -> t -> bool

  (** Case-insensitive lexical ordering over [Header_name.t].
      @param a First header name.
      @param b Second header name.
      @return Negative, zero, or positive ordering integer. *)
  val compare : t -> t -> int

  (** Pretty-prints [h] onto [fmt].
      @param fmt Destination formatter.
      @param h Validated header name.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** Closed HTTP request method sum type mapped 1-to-1 to C `enum HttpMethod`. *)
module Method : sig
  (** Supported HTTP request verbs. *)
  type t =
    | Get  (** `HTTP_GET` (`0`). *)
    | Post  (** `HTTP_POST` (`1`). *)
    | Put  (** `HTTP_PUT` (`2`). *)
    | Delete  (** `HTTP_DELETE` (`3`). *)
    | Patch  (** `HTTP_PATCH` (`4`). *)
    | Head  (** `HTTP_HEAD` (`5`). *)
    | Options  (** `HTTP_OPTIONS` (`6`). *)
    | Trace  (** `HTTP_TRACE` (`7`). *)
    | Query  (** `HTTP_QUERY` (`8`, IETF SAFE-QUERY / RFC draft). *)
    | Connect  (** `HTTP_CONNECT` (`9`). *)

  (** Encodes [m] into its C `enum HttpMethod` integer discriminant.
      @param m HTTP method variant.
      @return C `enum HttpMethod` integer code. *)
  val to_c_int : t -> int

  (** Decodes a C `enum HttpMethod` integer discriminant into [t].
      @param code C integer discriminant.
      @return [Ok method_] when recognized, or [Error Invalid_value] otherwise. *)
  val of_c_int : int -> (t, Error.t) result

  (** Formats [m] as its canonical uppercase HTTP wire token (e.g. `"GET"`).
      @param m HTTP method variant.
      @return Uppercase wire token string. *)
  val to_string : t -> string

  (** Parses a case-insensitive HTTP method string into [t].
      @param s Candidate method token.
      @return [Ok method_] when recognized, or [Error Invalid_value] otherwise. *)
  val of_string : string -> (t, Error.t) result

  (** Tests equality between two [Method.t] values.
      @param a First HTTP method.
      @param b Second HTTP method.
      @return [true] when identical. *)
  val equal : t -> t -> bool

  (** Total ordering over [Method.t] values.
      @param a First HTTP method.
      @param b Second HTTP method.
      @return Negative, zero, or positive ordering integer. *)
  val compare : t -> t -> int

  (** Pretty-prints [m] onto [fmt].
      @param fmt Destination formatter.
      @param m HTTP method variant.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** Closed automatic retry backoff policy mapped to C `enum HttpRetryPolicy`. *)
module Retry_policy : sig
  (** Backoff strategy between retry attempts. *)
  type t =
    | No_retry  (** `HTTP_RETRY_NONE` — disable automatic retries. *)
    | Linear  (** `HTTP_RETRY_LINEAR` — constant/linear delay between retries. *)
    | Exponential  (** `HTTP_RETRY_EXPONENTIAL` — exponential backoff between retries. *)

  (** Encodes [p] into its C `enum HttpRetryPolicy` integer code.
      @param p Retry policy variant.
      @return C `enum HttpRetryPolicy` integer code. *)
  val to_c_int : t -> int

  (** Decodes a C `enum HttpRetryPolicy` integer into [t].
      @param code C integer discriminant.
      @return [Ok policy] when recognized, or [Error Invalid_value] otherwise. *)
  val of_c_int : int -> (t, Error.t) result

  (** Formats [p] as a lowercase identifier string.
      @param p Retry policy variant.
      @return Lowercase policy string. *)
  val to_string : t -> string

  (** Tests equality between two [Retry_policy.t] values.
      @param a First policy.
      @param b Second policy.
      @return [true] when identical. *)
  val equal : t -> t -> bool

  (** Total ordering over [Retry_policy.t] values.
      @param a First policy.
      @param b Second policy.
      @return Negative, zero, or positive ordering integer. *)
  val compare : t -> t -> int

  (** Pretty-prints [p] onto [fmt].
      @param fmt Destination formatter.
      @param p Retry policy variant.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** Closed execution concurrency modality mapped to C `enum ExecutionModality`. *)
module Modality : sig
  (** Execution scheduling architecture for a client/context. *)
  type t =
    | Sync  (** `MODALITY_SYNC` — synchronous blocking calls. *)
    | Async  (** `MODALITY_ASYNC` — non-blocking event-loop driven I/O. *)
    | Thread_pool  (** `MODALITY_THREAD_POOL` — OS worker thread pool dispatch. *)
    | Multiprocess  (** `MODALITY_MULTIPROCESS` — child process + IPC pipe dispatch. *)
    | Greenthread  (** `MODALITY_GREENTHREAD` — cooperative stackful/stackless coroutines. *)
    | Message_passing  (** `MODALITY_MESSAGE_PASSING` — actor mailbox message bus. *)

  (** Encodes [m] into its C `enum ExecutionModality` integer code.
      @param m Execution modality variant.
      @return C `enum ExecutionModality` integer code. *)
  val to_c_int : t -> int

  (** Decodes a C `enum ExecutionModality` integer into [t].
      @param code C integer discriminant.
      @return [Ok modality] when recognized, or [Error Invalid_value] otherwise. *)
  val of_c_int : int -> (t, Error.t) result

  (** Formats [m] as a lowercase identifier string.
      @param m Execution modality variant.
      @return Lowercase modality string. *)
  val to_string : t -> string

  (** Tests equality between two [Modality.t] values.
      @param a First modality.
      @param b Second modality.
      @return [true] when identical. *)
  val equal : t -> t -> bool

  (** Total ordering over [Modality.t] values.
      @param a First modality.
      @param b Second modality.
      @return Negative, zero, or positive ordering integer. *)
  val compare : t -> t -> int

  (** Pretty-prints [m] onto [fmt].
      @param fmt Destination formatter.
      @param m Execution modality variant.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** HTTP wire protocol versions (`HTTP/1.0`..`HTTP/3`) and immutable bitmask sets. *)
module Http_version : sig
  (** Individual HTTP protocol version flag. *)
  type t =
    | Http_1_0  (** `HTTP_VERSION_1_0` (`1 << 0`). *)
    | Http_1_1  (** `HTTP_VERSION_1_1` (`1 << 1`). *)
    | Http_2  (** `HTTP_VERSION_2` (`1 << 2`). *)
    | Http_3  (** `HTTP_VERSION_3` (`1 << 3`). *)

  (** Returns the single-bit C `enum HttpVersion` mask for [v].
      @param v HTTP protocol version.
      @return Single-bit C integer flag. *)
  val to_c_bit : t -> int

  (** Formats [v] as a standard protocol string (e.g. `"HTTP/2"`).
      @param v HTTP protocol version.
      @return Protocol label string. *)
  val to_string : t -> string

  (** Tests equality between two [Http_version.t] values.
      @param a First version.
      @param b Second version.
      @return [true] when identical. *)
  val equal : t -> t -> bool

  (** Total ordering over [Http_version.t] values.
      @param a First version.
      @param b Second version.
      @return Negative, zero, or positive ordering integer. *)
  val compare : t -> t -> int

  (** Pretty-prints [v] onto [fmt].
      @param fmt Destination formatter.
      @param v HTTP protocol version.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit

  (** Element alias for [Set] operations. *)
  type elt = t

  (** Immutable bitmask set of allowed [Http_version.t] protocols (`HttpConfig.version_mask`). *)
  module Set : sig
    (** Abstract immutable bitmask set of HTTP versions. *)
    type set

    (** Alias for [set]. *)
    type nonrec t = set

    (** Empty/`HTTP_VERSION_DEFAULT` (`0`) delegating version selection to the transport. *)
    val default : t

    (** Full `HTTP_VERSION_ANY` set enabling HTTP/1.0, HTTP/1.1, HTTP/2, and HTTP/3. *)
    val any : t

    (** Constructs a single-version bitmask set.
        @param v HTTP version to include.
        @return Singleton version set. *)
    val singleton : elt -> t

    (** Constructs a bitmask set from a list of versions.
        @param vs List of HTTP versions to enable.
        @return Combined bitmask set. *)
    val of_list : elt list -> t

    (** Expands [s] into an ordered list of enabled [Http_version.t] variants.
        @param s Version bitmask set.
        @return Ordered list of enabled HTTP versions. *)
    val to_list : t -> elt list

    (** Tests whether [v] is enabled in [s].
        @param v HTTP version to query.
        @param s Version bitmask set.
        @return [true] if [v]'s bit is set in [s]. *)
    val mem : elt -> t -> bool

    (** Computes the bitwise union of two version sets.
        @param a First version set.
        @param b Second version set.
        @return Union bitmask set. *)
    val union : t -> t -> t

    (** Computes the bitwise intersection of two version sets.
        @param a First version set.
        @param b Second version set.
        @return Intersection bitmask set. *)
    val inter : t -> t -> t

    (** Encodes [s] as a C `int` `version_mask`.
        @param s Version bitmask set.
        @return Raw C bitmask integer. *)
    val to_c_mask : t -> int

    (** Validates and decodes a C `version_mask` integer into [t].
        @param mask Candidate C bitmask integer.
        @return [Ok set] when only known version bits are set, else [Error Invalid_value]. *)
    val of_c_mask : int -> (t, Error.t) result

    (** Tests equality between two [Set.t] values.
        @param a First version set.
        @param b Second version set.
        @return [true] when identical. *)
    val equal : t -> t -> bool

    (** Pretty-prints [s] onto [fmt].
        @param fmt Destination formatter.
        @param s Version bitmask set.
        @return [()]. *)
    val pp : Format.formatter -> t -> unit
  end
end

(** TLS protocol versions (`TLS 1.0`..`TLS 1.3`) and immutable bitmask sets. *)
module Tls_version : sig
  (** Individual TLS protocol version flag. *)
  type t =
    | Tls_1_0  (** `HTTP_TLS_VERSION_1_0` (`1 << 0`). *)
    | Tls_1_1  (** `HTTP_TLS_VERSION_1_1` (`1 << 1`). *)
    | Tls_1_2  (** `HTTP_TLS_VERSION_1_2` (`1 << 2`). *)
    | Tls_1_3  (** `HTTP_TLS_VERSION_1_3` (`1 << 3`). *)

  (** Returns the single-bit C `enum HttpTlsVersion` mask for [v].
      @param v TLS protocol version.
      @return Single-bit C integer flag. *)
  val to_c_bit : t -> int

  (** Formats [v] as a standard TLS version label (e.g. `"TLSv1.3"`).
      @param v TLS protocol version.
      @return TLS protocol label string. *)
  val to_string : t -> string

  (** Tests equality between two [Tls_version.t] values.
      @param a First TLS version.
      @param b Second TLS version.
      @return [true] when identical. *)
  val equal : t -> t -> bool

  (** Total ordering over [Tls_version.t] values.
      @param a First TLS version.
      @param b Second TLS version.
      @return Negative, zero, or positive ordering integer. *)
  val compare : t -> t -> int

  (** Pretty-prints [v] onto [fmt].
      @param fmt Destination formatter.
      @param v TLS protocol version.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit

  (** Element alias for [Set] operations. *)
  type elt = t

  (** Immutable bitmask set of allowed [Tls_version.t] protocols (`HttpConfig.tls_version_mask`). *)
  module Set : sig
    (** Abstract immutable bitmask set of TLS versions. *)
    type set

    (** Alias for [set]. *)
    type nonrec t = set

    (** Empty/`HTTP_TLS_VERSION_DEFAULT` (`0`) delegating TLS policy to the transport. *)
    val default : t

    (** Full `HTTP_TLS_VERSION_ANY` set enabling TLS 1.0 through TLS 1.3. *)
    val any : t

    (** Modern recommended TLS bitmask enabling strictly `[Tls_1_2; Tls_1_3]`. *)
    val modern : t

    (** Constructs a single-version TLS bitmask set.
        @param v TLS version to include.
        @return Singleton TLS version set. *)
    val singleton : elt -> t

    (** Constructs a TLS bitmask set from a list of versions.
        @param vs List of TLS versions to enable.
        @return Combined TLS bitmask set. *)
    val of_list : elt list -> t

    (** Expands [s] into an ordered list of enabled [Tls_version.t] variants.
        @param s TLS bitmask set.
        @return Ordered list of enabled TLS versions. *)
    val to_list : t -> elt list

    (** Tests whether [v] is enabled in [s].
        @param v TLS version to query.
        @param s TLS bitmask set.
        @return [true] if [v]'s bit is set in [s]. *)
    val mem : elt -> t -> bool

    (** Computes the bitwise union of two TLS version sets.
        @param a First TLS version set.
        @param b Second TLS version set.
        @return Union TLS bitmask set. *)
    val union : t -> t -> t

    (** Computes the bitwise intersection of two TLS version sets.
        @param a First TLS version set.
        @param b Second TLS version set.
        @return Intersection TLS bitmask set. *)
    val inter : t -> t -> t

    (** Encodes [s] as a C `int` `tls_version_mask`.
        @param s TLS bitmask set.
        @return Raw C bitmask integer. *)
    val to_c_mask : t -> int

    (** Validates and decodes a C `tls_version_mask` integer into [t].
        @param mask Candidate C bitmask integer.
        @return [Ok set] when only known TLS version bits are set, else [Error Invalid_value]. *)
    val of_c_mask : int -> (t, Error.t) result

    (** Tests equality between two [Set.t] values.
        @param a First TLS version set.
        @param b Second TLS version set.
        @return [true] when identical. *)
    val equal : t -> t -> bool

    (** Pretty-prints [s] onto [fmt].
        @param fmt Destination formatter.
        @param s TLS bitmask set.
        @return [()]. *)
    val pp : Format.formatter -> t -> unit
  end
end
