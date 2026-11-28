(** Implementation of validated domain newtypes, protocol enumerations, and bitmask sets. *)

(** Validated TCP/UDP port number (`1..65535`, plus [ephemeral] `0`). *)
module Port = struct
  (** Underlying validated integer port (`0..65535`). *)
  type t = int

  (** Ephemeral OS-assigned port `0`. *)
  let ephemeral = 0

  (** Validates an explicit port in `1..65535`.
      @param n Candidate port integer.
      @return [Ok port] when `1 <= n && n <= 65535`, else [Error Invalid_value]. *)
  let of_int n =
    if n >= 1 && n <= 65535 then Ok n
    else
      Error
        (Error.make ~operation:"Port.of_int"
           (Error.Invalid_value
              { field = "port"; reason = "port must be in 1..65535" }))

  (** Validates either `0` or `1..65535`.
      @param n Candidate port integer.
      @return [Ok port] when `0 <= n && n <= 65535`, else [Error Invalid_value]. *)
  let of_int_or_ephemeral n =
    if n >= 0 && n <= 65535 then Ok n
    else
      Error
        (Error.make ~operation:"Port.of_int_or_ephemeral"
           (Error.Invalid_value
              { field = "port"; reason = "port must be in 0..65535" }))

  (** Returns the integer representation of [port].
      @param port Validated port.
      @return Integer port (`0..65535`). *)
  let to_int port = port

  (** Tests equality between two ports.
      @param a First port.
      @param b Second port.
      @return [true] when equal. *)
  let equal a b = Int.equal a b

  (** Compares two ports.
      @param a First port.
      @param b Second port.
      @return Ordering integer. *)
  let compare a b = Int.compare a b

  (** Formats [port] as a decimal string.
      @param port Validated port.
      @return Decimal string. *)
  let to_string port = Int.to_string port

  (** Pretty-prints [port] onto [fmt].
      @param fmt Destination formatter.
      @param port Validated port.
      @return [()]. *)
  let pp fmt port = Format.pp_print_int fmt port
end

(** Validated non-negative millisecond timeout (`>= 0L`). *)
module Timeout_ms = struct
  (** Underlying non-negative 64-bit millisecond duration. *)
  type t = int64

  (** Default zero timeout (`0L`). *)
  let default = 0L

  (** Standard 3,000ms reconnect timeout (`3_000L`). *)
  let seconds_3 = 3_000L

  (** Standard 30,000ms request timeout (`30_000L`). *)
  let seconds_30 = 30_000L

  (** Validates a 64-bit millisecond count (`>= 0L`).
      @param ms Candidate duration in milliseconds.
      @return [Ok t] when non-negative, else [Error Invalid_value]. *)
  let of_int64 ms =
    if Int64.compare ms 0L >= 0 then Ok ms
    else
      Error
        (Error.make ~operation:"Timeout_ms.of_int64"
           (Error.Invalid_value
              { field = "timeout_ms"; reason = "timeout must be >= 0" }))

  (** Validates an OCaml [int] millisecond count (`>= 0`).
      @param ms Candidate duration in milliseconds.
      @return [Ok t] when non-negative, else [Error Invalid_value]. *)
  let of_int ms =
    if ms >= 0 then Ok (Int64.of_int ms)
    else
      Error
        (Error.make ~operation:"Timeout_ms.of_int"
           (Error.Invalid_value
              { field = "timeout_ms"; reason = "timeout must be >= 0" }))

  (** Extracts the underlying `int64` duration.
      @param t Validated timeout.
      @return Milliseconds as `int64`. *)
  let to_int64 t = t

  (** Tests equality between two timeouts.
      @param a First timeout.
      @param b Second timeout.
      @return [true] when equal. *)
  let equal a b = Int64.equal a b

  (** Compares two timeouts.
      @param a First timeout.
      @param b Second timeout.
      @return Ordering integer. *)
  let compare a b = Int64.compare a b

  (** Formats [t] with `"ms"` suffix.
      @param t Validated timeout.
      @return Formatted duration string. *)
  let to_string t = Int64.to_string t ^ "ms"

  (** Pretty-prints [t] onto [fmt].
      @param fmt Destination formatter.
      @param t Validated timeout.
      @return [()]. *)
  let pp fmt t = Format.pp_print_string fmt (to_string t)
end

(** Validated HTTP status code (`100..599`) and response class taxonomy. *)
module Status_code = struct
  (** RFC 9110 five-way HTTP status code classification. *)
  type status_class =
    | Informational  (** `100..199` provisional informational status. *)
    | Success  (** `200..299` successful completion status. *)
    | Redirection  (** `300..399` further redirection action required. *)
    | Client_error  (** `400..499` client request error status. *)
    | Server_error  (** `500..599` upstream/origin server error status. *)

  (** Underlying validated integer HTTP status (`100..599`). *)
  type t = int

  (** Validates an integer status code in `100..599`.
      @param code Candidate HTTP status integer.
      @return [Ok status] when in `100..599`, else [Error Invalid_value]. *)
  let of_int code =
    if code >= 100 && code <= 599 then Ok code
    else
      Error
        (Error.make ~operation:"Status_code.of_int"
           (Error.Invalid_value
              {
                field = "status_code";
                reason = "HTTP status code must be in 100..599";
              }))

  (** Extracts the integer HTTP status code.
      @param s Validated status code.
      @return Integer in `100..599`. *)
  let to_int s = s

  (** Classifies [s] into its RFC 9110 [status_class].
      @param s Validated status code.
      @return [status_class] variant. *)
  let classify s =
    if s < 200 then Informational
    else if s < 300 then Success
    else if s < 400 then Redirection
    else if s < 500 then Client_error
    else Server_error

  (** Checks whether [s] is `1xx`.
      @param s Validated status code.
      @return [true] for `100..199`. *)
  let is_informational s = s < 200

  (** Checks whether [s] is `2xx`.
      @param s Validated status code.
      @return [true] for `200..299`. *)
  let is_success s = s >= 200 && s < 300

  (** Checks whether [s] is `3xx`.
      @param s Validated status code.
      @return [true] for `300..399`. *)
  let is_redirect s = s >= 300 && s < 400

  (** Checks whether [s] is `4xx`.
      @param s Validated status code.
      @return [true] for `400..499`. *)
  let is_client_error s = s >= 400 && s < 500

  (** Checks whether [s] is `5xx`.
      @param s Validated status code.
      @return [true] for `500..599`. *)
  let is_server_error s = s >= 500

  (** Maps [status_class] to an ordinal rank (`0..4`).
      @param c Status class variant.
      @return Integer ordinal rank. *)
  let class_rank c =
    match c with
    | Informational -> 0
    | Success -> 1
    | Redirection -> 2
    | Client_error -> 3
    | Server_error -> 4

  (** Tests equality between two [status_class] values.
      @param a First status class.
      @param b Second status class.
      @return [true] when identical. *)
  let equal_class a b = Int.equal (class_rank a) (class_rank b)

  (** Tests equality between two status codes.
      @param a First status code.
      @param b Second status code.
      @return [true] when equal. *)
  let equal a b = Int.equal a b

  (** Compares two status codes.
      @param a First status code.
      @param b Second status code.
      @return Ordering integer. *)
  let compare a b = Int.compare a b

  (** Formats [s] as a string.
      @param s Validated status code.
      @return Decimal status string. *)
  let to_string s = Int.to_string s

  (** Pretty-prints [s] onto [fmt].
      @param fmt Destination formatter.
      @param s Validated status code.
      @return [()]. *)
  let pp fmt s = Format.pp_print_int fmt s
end

(** RFC 9110 Section 5.1 token-validated HTTP header field name. *)
module Header_name = struct
  (** Validated header name storing both original spelling and lowercased key. *)
  type t = {
    raw : string;  (** Original validated token spelling. *)
    lower : string;  (** Precomputed ASCII lowercase key for comparison. *)
  }

  (** Tests whether [c] is an RFC 9110 `tchar` token character.
      @param c Candidate character.
      @return [true] if [c] is a valid HTTP field-name token byte. *)
  let is_tchar c =
    match c with
    | 'a' .. 'z'
    | 'A' .. 'Z'
    | '0' .. '9'
    | '!'
    | '#'
    | '$'
    | '%'
    | '&'
    | '\''
    | '*'
    | '+'
    | '-'
    | '.'
    | '^'
    | '_'
    | '`'
    | '|'
    | '~' ->
        true
    | _ -> false

  (** Validates a non-empty RFC 9110 `tchar` string.
      @param raw Candidate header name string.
      @return [Ok name] when valid, else [Error Invalid_value]. *)
  let of_string raw =
    let len = String.length raw in
    if len = 0 then
      Error
        (Error.make ~operation:"Header_name.of_string"
           (Error.Invalid_value
              { field = "header_name"; reason = "header name must not be empty" }))
    else
      let rec check i =
        if i >= len then true
        else if is_tchar raw.[i] then check (i + 1)
        else false
      in
      if check 0 then
        Ok { raw; lower = String.lowercase_ascii raw }
      else
        Error
          (Error.make ~operation:"Header_name.of_string"
             (Error.Invalid_value
                {
                  field = "header_name";
                  reason = "header name contains invalid RFC 9110 token character";
                }))

  (** Returns the original validated header name spelling.
      @param h Validated header name.
      @return Original token string. *)
  let to_string h = h.raw

  (** Returns the canonical ASCII-lowercased header name.
      @param h Validated header name.
      @return Lowercased token string. *)
  let lowercase h = h.lower

  (** Case-insensitive equality over header names.
      @param a First header name.
      @param b Second header name.
      @return [true] when case-insensitively equal. *)
  let equal a b = String.equal a.lower b.lower

  (** Case-insensitive ordering over header names.
      @param a First header name.
      @param b Second header name.
      @return Ordering integer. *)
  let compare a b = String.compare a.lower b.lower

  (** Pretty-prints [h] onto [fmt].
      @param fmt Destination formatter.
      @param h Validated header name.
      @return [()]. *)
  let pp fmt h = Format.pp_print_string fmt h.raw
end

(** Closed HTTP request method sum type mapped to C `enum HttpMethod`. *)
module Method = struct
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
    | Query  (** `HTTP_QUERY` (`8`). *)
    | Connect  (** `HTTP_CONNECT` (`9`). *)

  (** Encodes [m] into C `enum HttpMethod`.
      @param m HTTP method variant.
      @return C integer discriminant. *)
  let to_c_int m =
    match m with
    | Get -> Cah_raw.HttpMethod.http_get
    | Post -> Cah_raw.HttpMethod.http_post
    | Put -> Cah_raw.HttpMethod.http_put
    | Delete -> Cah_raw.HttpMethod.http_delete
    | Patch -> Cah_raw.HttpMethod.http_patch
    | Head -> Cah_raw.HttpMethod.http_head
    | Options -> Cah_raw.HttpMethod.http_options
    | Trace -> Cah_raw.HttpMethod.http_trace
    | Query -> Cah_raw.HttpMethod.http_query
    | Connect -> Cah_raw.HttpMethod.http_connect

  (** Decodes a C `enum HttpMethod` integer into [t].
      @param code C integer discriminant.
      @return [Ok m] when recognized, else [Error Invalid_value]. *)
  let of_c_int code =
    if Int.equal code Cah_raw.HttpMethod.http_get then Ok Get
    else if Int.equal code Cah_raw.HttpMethod.http_post then Ok Post
    else if Int.equal code Cah_raw.HttpMethod.http_put then Ok Put
    else if Int.equal code Cah_raw.HttpMethod.http_delete then Ok Delete
    else if Int.equal code Cah_raw.HttpMethod.http_patch then Ok Patch
    else if Int.equal code Cah_raw.HttpMethod.http_head then Ok Head
    else if Int.equal code Cah_raw.HttpMethod.http_options then Ok Options
    else if Int.equal code Cah_raw.HttpMethod.http_trace then Ok Trace
    else if Int.equal code Cah_raw.HttpMethod.http_query then Ok Query
    else if Int.equal code Cah_raw.HttpMethod.http_connect then Ok Connect
    else
      Error
        (Error.make ~operation:"Method.of_c_int"
           (Error.Invalid_value
              {
                field = "method";
                reason = "unknown HttpMethod code " ^ Int.to_string code;
              }))

  (** Formats [m] as its canonical uppercase HTTP wire token.
      @param m HTTP method variant.
      @return Uppercase verb string. *)
  let to_string m =
    match m with
    | Get -> "GET"
    | Post -> "POST"
    | Put -> "PUT"
    | Delete -> "DELETE"
    | Patch -> "PATCH"
    | Head -> "HEAD"
    | Options -> "OPTIONS"
    | Trace -> "TRACE"
    | Query -> "QUERY"
    | Connect -> "CONNECT"

  (** Parses a case-insensitive HTTP method token into [t].
      @param s Candidate method token.
      @return [Ok m] when recognized, else [Error Invalid_value]. *)
  let of_string s =
    match String.uppercase_ascii (String.trim s) with
    | "GET" -> Ok Get
    | "POST" -> Ok Post
    | "PUT" -> Ok Put
    | "DELETE" -> Ok Delete
    | "PATCH" -> Ok Patch
    | "HEAD" -> Ok Head
    | "OPTIONS" -> Ok Options
    | "TRACE" -> Ok Trace
    | "QUERY" -> Ok Query
    | "CONNECT" -> Ok Connect
    | other ->
        Error
          (Error.make ~operation:"Method.of_string"
             (Error.Invalid_value
                { field = "method"; reason = "unknown HTTP verb '" ^ other ^ "'" }))

  (** Tests equality between two [Method.t] values.
      @param a First method.
      @param b Second method.
      @return [true] when identical. *)
  let equal a b = Int.equal (to_c_int a) (to_c_int b)

  (** Compares two [Method.t] values.
      @param a First method.
      @param b Second method.
      @return Ordering integer. *)
  let compare a b = Int.compare (to_c_int a) (to_c_int b)

  (** Pretty-prints [m] onto [fmt].
      @param fmt Destination formatter.
      @param m HTTP method variant.
      @return [()]. *)
  let pp fmt m = Format.pp_print_string fmt (to_string m)
end

(** Closed automatic retry backoff policy mapped to C `enum HttpRetryPolicy`. *)
module Retry_policy = struct
  (** Backoff strategy between retry attempts. *)
  type t =
    | No_retry  (** `HTTP_RETRY_NONE` — disable automatic retries. *)
    | Linear  (** `HTTP_RETRY_LINEAR` — linear delay between retries. *)
    | Exponential  (** `HTTP_RETRY_EXPONENTIAL` — exponential backoff. *)

  (** Encodes [p] into C `enum HttpRetryPolicy`.
      @param p Retry policy variant.
      @return C integer discriminant. *)
  let to_c_int p =
    match p with
    | No_retry -> Cah_raw.HttpRetryPolicy.http_retry_none
    | Linear -> Cah_raw.HttpRetryPolicy.http_retry_linear
    | Exponential -> Cah_raw.HttpRetryPolicy.http_retry_exponential

  (** Decodes a C `enum HttpRetryPolicy` integer into [t].
      @param code C integer discriminant.
      @return [Ok policy] when recognized, else [Error Invalid_value]. *)
  let of_c_int code =
    if Int.equal code Cah_raw.HttpRetryPolicy.http_retry_none then Ok No_retry
    else if Int.equal code Cah_raw.HttpRetryPolicy.http_retry_linear then
      Ok Linear
    else if Int.equal code Cah_raw.HttpRetryPolicy.http_retry_exponential then
      Ok Exponential
    else
      Error
        (Error.make ~operation:"Retry_policy.of_c_int"
           (Error.Invalid_value
              {
                field = "retry_policy";
                reason = "unknown HttpRetryPolicy code " ^ Int.to_string code;
              }))

  (** Formats [p] as a lowercase identifier string.
      @param p Retry policy variant.
      @return Lowercase string. *)
  let to_string p =
    match p with
    | No_retry -> "none"
    | Linear -> "linear"
    | Exponential -> "exponential"

  (** Tests equality between two [Retry_policy.t] values.
      @param a First policy.
      @param b Second policy.
      @return [true] when identical. *)
  let equal a b = Int.equal (to_c_int a) (to_c_int b)

  (** Compares two [Retry_policy.t] values.
      @param a First policy.
      @param b Second policy.
      @return Ordering integer. *)
  let compare a b = Int.compare (to_c_int a) (to_c_int b)

  (** Pretty-prints [p] onto [fmt].
      @param fmt Destination formatter.
      @param p Retry policy variant.
      @return [()]. *)
  let pp fmt p = Format.pp_print_string fmt (to_string p)
end

(** Closed execution concurrency modality mapped to C `enum ExecutionModality`. *)
module Modality = struct
  (** Execution scheduling architecture. *)
  type t =
    | Sync  (** `MODALITY_SYNC` — synchronous blocking calls. *)
    | Async  (** `MODALITY_ASYNC` — non-blocking event-loop driven I/O. *)
    | Thread_pool  (** `MODALITY_THREAD_POOL` — OS worker thread pool dispatch. *)
    | Multiprocess  (** `MODALITY_MULTIPROCESS` — child process + IPC pipe dispatch. *)
    | Greenthread  (** `MODALITY_GREENTHREAD` — cooperative coroutines. *)
    | Message_passing  (** `MODALITY_MESSAGE_PASSING` — actor message bus. *)

  (** Encodes [m] into C `enum ExecutionModality`.
      @param m Modality variant.
      @return C integer discriminant. *)
  let to_c_int m =
    match m with
    | Sync -> Cah_raw.ExecutionModality.modality_sync
    | Async -> Cah_raw.ExecutionModality.modality_async
    | Thread_pool -> Cah_raw.ExecutionModality.modality_thread_pool
    | Multiprocess -> Cah_raw.ExecutionModality.modality_multiprocess
    | Greenthread -> Cah_raw.ExecutionModality.modality_greenthread
    | Message_passing -> Cah_raw.ExecutionModality.modality_message_passing

  (** Decodes a C `enum ExecutionModality` integer into [t].
      @param code C integer discriminant.
      @return [Ok modality] when recognized, else [Error Invalid_value]. *)
  let of_c_int code =
    if Int.equal code Cah_raw.ExecutionModality.modality_sync then Ok Sync
    else if Int.equal code Cah_raw.ExecutionModality.modality_async then Ok Async
    else if Int.equal code Cah_raw.ExecutionModality.modality_thread_pool then
      Ok Thread_pool
    else if Int.equal code Cah_raw.ExecutionModality.modality_multiprocess then
      Ok Multiprocess
    else if Int.equal code Cah_raw.ExecutionModality.modality_greenthread then
      Ok Greenthread
    else if Int.equal code Cah_raw.ExecutionModality.modality_message_passing then
      Ok Message_passing
    else
      Error
        (Error.make ~operation:"Modality.of_c_int"
           (Error.Invalid_value
              {
                field = "modality";
                reason = "unknown ExecutionModality code " ^ Int.to_string code;
              }))

  (** Formats [m] as a lowercase identifier string.
      @param m Modality variant.
      @return Lowercase string. *)
  let to_string m =
    match m with
    | Sync -> "sync"
    | Async -> "async"
    | Thread_pool -> "thread_pool"
    | Multiprocess -> "multiprocess"
    | Greenthread -> "greenthread"
    | Message_passing -> "message_passing"

  (** Tests equality between two [Modality.t] values.
      @param a First modality.
      @param b Second modality.
      @return [true] when identical. *)
  let equal a b = Int.equal (to_c_int a) (to_c_int b)

  (** Compares two [Modality.t] values.
      @param a First modality.
      @param b Second modality.
      @return Ordering integer. *)
  let compare a b = Int.compare (to_c_int a) (to_c_int b)

  (** Pretty-prints [m] onto [fmt].
      @param fmt Destination formatter.
      @param m Modality variant.
      @return [()]. *)
  let pp fmt m = Format.pp_print_string fmt (to_string m)
end

(** HTTP wire protocol versions (`HTTP/1.0`..`HTTP/3`) and immutable bitmask sets. *)
module Http_version = struct
  (** Individual HTTP protocol version flag. *)
  type t =
    | Http_1_0  (** `HTTP_VERSION_1_0` (`1 << 0`). *)
    | Http_1_1  (** `HTTP_VERSION_1_1` (`1 << 1`). *)
    | Http_2  (** `HTTP_VERSION_2` (`1 << 2`). *)
    | Http_3  (** `HTTP_VERSION_3` (`1 << 3`). *)

  (** Ordered list of all defined HTTP versions. *)
  let all_versions = [ Http_1_0; Http_1_1; Http_2; Http_3 ]

  (** Returns the single-bit C `enum HttpVersion` mask for [v].
      @param v HTTP protocol version.
      @return Single-bit C integer flag. *)
  let to_c_bit v =
    match v with
    | Http_1_0 -> Cah_raw.HttpVersion.http_version_1_0
    | Http_1_1 -> Cah_raw.HttpVersion.http_version_1_1
    | Http_2 -> Cah_raw.HttpVersion.http_version_2
    | Http_3 -> Cah_raw.HttpVersion.http_version_3

  (** Formats [v] as a standard protocol string.
      @param v HTTP protocol version.
      @return Protocol label string. *)
  let to_string v =
    match v with
    | Http_1_0 -> "HTTP/1.0"
    | Http_1_1 -> "HTTP/1.1"
    | Http_2 -> "HTTP/2"
    | Http_3 -> "HTTP/3"

  (** Tests equality between two [Http_version.t] values.
      @param a First version.
      @param b Second version.
      @return [true] when identical. *)
  let equal a b = Int.equal (to_c_bit a) (to_c_bit b)

  (** Compares two [Http_version.t] values.
      @param a First version.
      @param b Second version.
      @return Ordering integer. *)
  let compare a b = Int.compare (to_c_bit a) (to_c_bit b)

  (** Pretty-prints [v] onto [fmt].
      @param fmt Destination formatter.
      @param v HTTP protocol version.
      @return [()]. *)
  let pp fmt v = Format.pp_print_string fmt (to_string v)

  (** Element alias for [Set] operations. *)
  type elt = t

  (** Immutable bitmask set of allowed [Http_version.t] protocols. *)
  module Set = struct
    (** Underlying validated C integer bitmask. *)
    type set = int

    (** Alias for [set]. *)
    type nonrec t = set

    (** Default zero mask (`HTTP_VERSION_DEFAULT`). *)
    let default = Cah_raw.HttpVersion.http_version_default

    (** Full `HTTP_VERSION_ANY` mask. *)
    let any = Cah_raw.HttpVersion.http_version_any

    (** Constructs a single-version bitmask set.
        @param v HTTP version to include.
        @return Singleton bitmask. *)
    let singleton v = to_c_bit v

    (** Constructs a bitmask set from a list of versions.
        @param vs List of HTTP versions.
        @return Combined bitmask. *)
    let of_list vs =
      List.fold_left (fun acc v -> acc lor to_c_bit v) 0 vs

    (** Tests whether [v] is enabled in [s].
        @param v HTTP version to query.
        @param s Bitmask set.
        @return [true] when set. *)
    let mem v s = s land to_c_bit v <> 0

    (** Expands [s] into an ordered list of enabled versions.
        @param s Bitmask set.
        @return Ordered list of enabled HTTP versions. *)
    let to_list s = List.filter (fun v -> mem v s) all_versions

    (** Computes bitwise union of [a] and [b].
        @param a First set.
        @param b Second set.
        @return Union bitmask. *)
    let union a b = a lor b

    (** Computes bitwise intersection of [a] and [b].
        @param a First set.
        @param b Second set.
        @return Intersection bitmask. *)
    let inter a b = a land b

    (** Encodes [s] as a C `version_mask` integer.
        @param s Bitmask set.
        @return Raw C bitmask integer. *)
    let to_c_mask s = s

    (** Validates and decodes a C `version_mask` integer.
        @param mask Candidate C bitmask integer.
        @return [Ok set] when only valid bits are present, else [Error Invalid_value]. *)
    let of_c_mask mask =
      if mask >= 0 && mask land lnot any = 0 then Ok mask
      else
        Error
          (Error.make ~operation:"Http_version.Set.of_c_mask"
             (Error.Invalid_value
                {
                  field = "version_mask";
                  reason = "invalid HttpVersion bitmask " ^ Int.to_string mask;
                }))

    (** Tests equality between two version sets.
        @param a First set.
        @param b Second set.
        @return [true] when identical. *)
    let equal a b = Int.equal a b

    (** Pretty-prints [s] onto [fmt].
        @param fmt Destination formatter.
        @param s Bitmask set.
        @return [()]. *)
    let pp fmt s =
      let items = List.map to_string (to_list s) in
      Format.fprintf fmt "[%s]" (String.concat "; " items)
  end
end

(** TLS protocol versions (`TLS 1.0`..`TLS 1.3`) and immutable bitmask sets. *)
module Tls_version = struct
  (** Individual TLS protocol version flag. *)
  type t =
    | Tls_1_0  (** `HTTP_TLS_VERSION_1_0` (`1 << 0`). *)
    | Tls_1_1  (** `HTTP_TLS_VERSION_1_1` (`1 << 1`). *)
    | Tls_1_2  (** `HTTP_TLS_VERSION_1_2` (`1 << 2`). *)
    | Tls_1_3  (** `HTTP_TLS_VERSION_1_3` (`1 << 3`). *)

  (** Ordered list of all defined TLS versions. *)
  let all_versions = [ Tls_1_0; Tls_1_1; Tls_1_2; Tls_1_3 ]

  (** Returns the single-bit C `enum HttpTlsVersion` mask for [v].
      @param v TLS protocol version.
      @return Single-bit C integer flag. *)
  let to_c_bit v =
    match v with
    | Tls_1_0 -> Cah_raw.HttpTlsVersion.http_tls_version_1_0
    | Tls_1_1 -> Cah_raw.HttpTlsVersion.http_tls_version_1_1
    | Tls_1_2 -> Cah_raw.HttpTlsVersion.http_tls_version_1_2
    | Tls_1_3 -> Cah_raw.HttpTlsVersion.http_tls_version_1_3

  (** Formats [v] as a standard TLS version label.
      @param v TLS protocol version.
      @return TLS label string. *)
  let to_string v =
    match v with
    | Tls_1_0 -> "TLSv1.0"
    | Tls_1_1 -> "TLSv1.1"
    | Tls_1_2 -> "TLSv1.2"
    | Tls_1_3 -> "TLSv1.3"

  (** Tests equality between two [Tls_version.t] values.
      @param a First TLS version.
      @param b Second TLS version.
      @return [true] when identical. *)
  let equal a b = Int.equal (to_c_bit a) (to_c_bit b)

  (** Compares two [Tls_version.t] values.
      @param a First TLS version.
      @param b Second TLS version.
      @return Ordering integer. *)
  let compare a b = Int.compare (to_c_bit a) (to_c_bit b)

  (** Pretty-prints [v] onto [fmt].
      @param fmt Destination formatter.
      @param v TLS protocol version.
      @return [()]. *)
  let pp fmt v = Format.pp_print_string fmt (to_string v)

  (** Element alias for [Set] operations. *)
  type elt = t

  (** Immutable bitmask set of allowed [Tls_version.t] protocols. *)
  module Set = struct
    (** Underlying validated C integer bitmask. *)
    type set = int

    (** Alias for [set]. *)
    type nonrec t = set

    (** Default zero mask (`HTTP_TLS_VERSION_DEFAULT`). *)
    let default = Cah_raw.HttpTlsVersion.http_tls_version_default

    (** Full `HTTP_TLS_VERSION_ANY` mask. *)
    let any = Cah_raw.HttpTlsVersion.http_tls_version_any

    (** Modern TLS 1.2 + TLS 1.3 bitmask. *)
    let modern =
      Cah_raw.HttpTlsVersion.http_tls_version_1_2
      lor Cah_raw.HttpTlsVersion.http_tls_version_1_3

    (** Constructs a single-version TLS bitmask set.
        @param v TLS version to include.
        @return Singleton bitmask. *)
    let singleton v = to_c_bit v

    (** Constructs a TLS bitmask set from a list of versions.
        @param vs List of TLS versions.
        @return Combined bitmask. *)
    let of_list vs =
      List.fold_left (fun acc v -> acc lor to_c_bit v) 0 vs

    (** Tests whether [v] is enabled in [s].
        @param v TLS version to query.
        @param s TLS bitmask set.
        @return [true] when set. *)
    let mem v s = s land to_c_bit v <> 0

    (** Expands [s] into an ordered list of enabled TLS versions.
        @param s TLS bitmask set.
        @return Ordered list of enabled TLS versions. *)
    let to_list s = List.filter (fun v -> mem v s) all_versions

    (** Computes bitwise union of [a] and [b].
        @param a First TLS set.
        @param b Second TLS set.
        @return Union bitmask. *)
    let union a b = a lor b

    (** Computes bitwise intersection of [a] and [b].
        @param a First TLS set.
        @param b Second TLS set.
        @return Intersection bitmask. *)
    let inter a b = a land b

    (** Encodes [s] as a C `tls_version_mask` integer.
        @param s TLS bitmask set.
        @return Raw C bitmask integer. *)
    let to_c_mask s = s

    (** Validates and decodes a C `tls_version_mask` integer.
        @param mask Candidate C bitmask integer.
        @return [Ok set] when only valid bits are present, else [Error Invalid_value]. *)
    let of_c_mask mask =
      if mask >= 0 && mask land lnot any = 0 then Ok mask
      else
        Error
          (Error.make ~operation:"Tls_version.Set.of_c_mask"
             (Error.Invalid_value
                {
                  field = "tls_version_mask";
                  reason = "invalid HttpTlsVersion bitmask " ^ Int.to_string mask;
                }))

    (** Tests equality between two TLS version sets.
        @param a First TLS set.
        @param b Second TLS set.
        @return [true] when identical. *)
    let equal a b = Int.equal a b

    (** Pretty-prints [s] onto [fmt].
        @param fmt Destination formatter.
        @param s TLS bitmask set.
        @return [()]. *)
    let pp fmt s =
      let items = List.map to_string (to_list s) in
      Format.fprintf fmt "[%s]" (String.concat "; " items)
  end
end
