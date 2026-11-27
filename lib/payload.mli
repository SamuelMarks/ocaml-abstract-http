(** Binary-safe zero-truncation HTTP body, multipart, and certificate payload buffers.

    Supports embedded `\x00` bytes across OCaml [string], [bytes] slices, and C-layout
    [Bigarray.Array1] [Bigstring] buffers with checked bounds validation and zero exceptions. *)

(** Safe C-layout byte [Bigarray.Array1] operations. *)
module Bigstring : sig
  (** C-layout 1D unsigned-byte bigarray compatible with zero-copy C pointer access. *)
  type t =
    (char, Bigarray.int8_unsigned_elt, Bigarray.c_layout) Bigarray.Array1.t

  (** Allocates a zero-initialized [Bigstring.t] of [len] bytes.
      @param len Non-negative byte capacity to allocate.
      @return [Ok buf] when `len >= 0`, or [Error Invalid_value] when `len < 0`. *)
  val create : int -> (t, Error.t) result

  (** Returns the byte length of [buf].
      @param buf Bigstring buffer.
      @return Number of bytes in [buf]. *)
  val length : t -> int

  (** Reads the byte at [idx] with bounds checking.
      @param buf Bigstring buffer.
      @param idx Zero-based byte index.
      @return [Ok ch] when `0 <= idx < length buf`, else [Error Buffer_bounds]. *)
  val get : t -> int -> (char, Error.t) result

  (** Writes [ch] at [idx] with bounds checking.
      @param buf Bigstring buffer.
      @param idx Zero-based byte index.
      @param ch Character byte to store.
      @return [Ok ()] when `0 <= idx < length buf`, else [Error Buffer_bounds]. *)
  val set : t -> int -> char -> (unit, Error.t) result

  (** Creates a zero-copy sub-view of [buf] spanning [offset .. offset + length - 1].
      @param offset Non-negative byte start offset.
      @param length Non-negative slice byte length.
      @param buf Backing bigstring buffer.
      @return [Ok view] when within bounds, else [Error Buffer_bounds]. *)
  val sub : offset:int -> length:int -> t -> (t, Error.t) result

  (** Copies an OCaml [string] (including any `\x00` bytes) into a fresh [Bigstring.t].
      @param s Source string.
      @return Newly allocated [Bigstring.t] copy. *)
  val of_string : string -> t

  (** Copies [buf] into a fresh OCaml [string] (preserving all `\x00` bytes).
      @param buf Source bigstring buffer.
      @return Newly allocated OCaml [string]. *)
  val to_string : t -> string

  (** Copies an OCaml [bytes] buffer into a fresh [Bigstring.t].
      @param b Source bytes buffer.
      @return Newly allocated [Bigstring.t] copy. *)
  val of_bytes : bytes -> t

  (** Copies [buf] into a fresh OCaml [bytes] buffer.
      @param buf Source bigstring buffer.
      @return Newly allocated [bytes] buffer. *)
  val to_bytes : t -> bytes

  (** Byte-for-byte structural equality between two [Bigstring.t] buffers.
      @param a First bigstring buffer.
      @param b Second bigstring buffer.
      @return [true] when lengths and all bytes match. *)
  val equal : t -> t -> bool
end

(** Closed sum type of bounds-validated binary HTTP payloads. *)
type t =
  | Empty  (** Zero-byte empty payload (`NULL` / `0` at FFI boundary). *)
  | String of string  (** Immutable OCaml string payload (binary-safe with `\x00`). *)
  | Bytes_slice of {
      buf : bytes;  (** Backing mutable OCaml [bytes] buffer. *)
      offset : int;  (** Validated start byte offset (`>= 0`). *)
      length : int;  (** Validated slice byte length (`>= 0`). *)
    }  (** Bounds-checked slice into a [bytes] buffer. *)
  | Bigstring_slice of {
      buf : Bigstring.t;  (** Backing C-layout [Bigstring.t] buffer. *)
      offset : int;  (** Validated start byte offset (`>= 0`). *)
      length : int;  (** Validated slice byte length (`>= 0`). *)
    }  (** Bounds-checked slice into a C-layout [Bigstring.t] buffer. *)

(** Empty zero-byte payload constant. *)
val empty : t

(** Wraps an OCaml [string] as a payload ([Empty] when `String.length s = 0`).
    @param s Binary or UTF-8 string payload.
    @return [Payload.t] value. *)
val of_string : string -> t

(** Validates and wraps a [bytes] slice (`offset` defaults to `0`, `length` to remaining bytes).
    @param offset Optional start byte offset (default `0`).
    @param length Optional slice byte length (default `Bytes.length buf - offset`).
    @param buf Backing [bytes] buffer.
    @return [Ok payload] when slice bounds are valid, else [Error Buffer_bounds]. *)
val of_bytes : ?offset:int -> ?length:int -> bytes -> (t, Error.t) result

(** Validates and wraps a [Bigstring.t] slice (`offset` defaults to `0`, `length` to remaining bytes).
    @param offset Optional start byte offset (default `0`).
    @param length Optional slice byte length (default `Bigstring.length buf - offset`).
    @param buf Backing [Bigstring.t] buffer.
    @return [Ok payload] when slice bounds are valid, else [Error Buffer_bounds]. *)
val of_bigstring :
  ?offset:int -> ?length:int -> Bigstring.t -> (t, Error.t) result

(** Returns the exact byte length of [p].
    @param p Payload value.
    @return Non-negative byte length. *)
val byte_length : t -> int

(** Checks whether [byte_length p = 0].
    @param p Payload value.
    @return [true] when empty (`0` bytes). *)
val is_empty : t -> bool

(** Materializes [p] into a fresh OCaml [string] preserving all binary `\x00` bytes.
    @param p Payload value.
    @return Binary string contents of [p]. *)
val to_string : t -> string

(** Materializes [p] into a fresh mutable [bytes] buffer.
    @param p Payload value.
    @return Newly allocated [bytes] copy of [p]. *)
val to_bytes : t -> bytes

(** Materializes [p] into a fresh C-layout [Bigstring.t].
    @param p Payload value.
    @return Newly allocated [Bigstring.t] copy of [p]. *)
val to_bigstring : t -> Bigstring.t

(** Content-wise byte equality across any two [Payload.t] representations.
    @param a First payload.
    @param b Second payload.
    @return [true] when both represent identical byte sequences. *)
val equal : t -> t -> bool

(** Pretty-prints a concise summary of [p] (representation + byte length) onto [fmt].
    @param fmt Destination formatter.
    @param p Payload value.
    @return [()]. *)
val pp : Format.formatter -> t -> unit
