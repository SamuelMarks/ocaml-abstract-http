(** Implementation of binary-safe [Bigstring] and [Payload] buffers. *)

(** Safe C-layout byte [Bigarray.Array1] operations. *)
module Bigstring = struct
  (** C-layout 1D unsigned-byte bigarray. *)
  type t =
    (char, Bigarray.int8_unsigned_elt, Bigarray.c_layout) Bigarray.Array1.t

  (** Allocates a zero-initialized [Bigstring.t] of [len] bytes.
      @param len Non-negative byte capacity.
      @return [Ok buf] when `len >= 0`, else [Error Invalid_value]. *)
  let create len =
    if len < 0 then
      Error
        (Error.make ~operation:"Bigstring.create"
           (Error.Invalid_value
              { field = "len"; reason = "bigstring length must be >= 0" }))
    else
      let ba =
        Bigarray.Array1.create Bigarray.char Bigarray.c_layout len
      in
      Bigarray.Array1.fill ba '\x00';
      Ok ba

  (** Returns the byte length of [buf].
      @param buf Bigstring buffer.
      @return Number of bytes in [buf]. *)
  let length buf = Bigarray.Array1.dim buf

  (** Reads the byte at [idx] with bounds checking.
      @param buf Bigstring buffer.
      @param idx Zero-based byte index.
      @return [Ok ch] when within bounds, else [Error Buffer_bounds]. *)
  let get buf idx =
    let cap = length buf in
    if idx >= 0 && idx < cap then Ok (Bigarray.Array1.get buf idx)
    else
      Error
        (Error.make ~operation:"Bigstring.get"
           (Error.Buffer_bounds { offset = idx; length = 1; capacity = cap }))

  (** Writes [ch] at [idx] with bounds checking.
      @param buf Bigstring buffer.
      @param idx Zero-based byte index.
      @param ch Character byte to store.
      @return [Ok ()] when within bounds, else [Error Buffer_bounds]. *)
  let set buf idx ch =
    let cap = length buf in
    if idx >= 0 && idx < cap then (
      Bigarray.Array1.set buf idx ch;
      Ok ())
    else
      Error
        (Error.make ~operation:"Bigstring.set"
           (Error.Buffer_bounds { offset = idx; length = 1; capacity = cap }))

  (** Creates a zero-copy sub-view of [buf] spanning [offset .. offset + length - 1].
      @param offset Non-negative byte start offset.
      @param length Non-negative slice byte length.
      @param buf Backing bigstring buffer.
      @return [Ok view] when within bounds, else [Error Buffer_bounds]. *)
  let sub ~offset ~length:slice_len buf =
    let cap = length buf in
    if offset >= 0 && slice_len >= 0 && offset <= cap - slice_len then
      Ok (Bigarray.Array1.sub buf offset slice_len)
    else
      Error
        (Error.make ~operation:"Bigstring.sub"
           (Error.Buffer_bounds
              { offset; length = slice_len; capacity = cap }))

  (** Copies an OCaml [string] into a fresh [Bigstring.t].
      @param s Source string.
      @return Newly allocated [Bigstring.t]. *)
  let of_string s =
    let len = String.length s in
    let ba = Bigarray.Array1.create Bigarray.char Bigarray.c_layout len in
    for i = 0 to len - 1 do
      Bigarray.Array1.set ba i s.[i]
    done;
    ba

  (** Copies [buf] into a fresh OCaml [string].
      @param buf Source bigstring buffer.
      @return Newly allocated [string]. *)
  let to_string buf =
    let len = length buf in
    String.init len (fun i -> Bigarray.Array1.get buf i)

  (** Copies an OCaml [bytes] buffer into a fresh [Bigstring.t].
      @param b Source bytes buffer.
      @return Newly allocated [Bigstring.t]. *)
  let of_bytes b =
    let len = Bytes.length b in
    let ba = Bigarray.Array1.create Bigarray.char Bigarray.c_layout len in
    for i = 0 to len - 1 do
      Bigarray.Array1.set ba i (Bytes.get b i)
    done;
    ba

  (** Copies [buf] into a fresh OCaml [bytes] buffer.
      @param buf Source bigstring buffer.
      @return Newly allocated [bytes] buffer. *)
  let to_bytes buf =
    let len = length buf in
    Bytes.init len (fun i -> Bigarray.Array1.get buf i)

  (** Byte-for-byte structural equality between two [Bigstring.t] buffers.
      @param a First bigstring buffer.
      @param b Second bigstring buffer.
      @return [true] when lengths and all bytes match. *)
  let equal a b =
    let la = length a in
    let lb = length b in
    if not (Int.equal la lb) then false
    else
      let rec loop i =
        if i >= la then true
        else if Char.equal (Bigarray.Array1.get a i) (Bigarray.Array1.get b i)
        then loop (i + 1)
        else false
      in
      loop 0
end

(** Closed sum type of bounds-validated binary HTTP payloads. *)
type t =
  | Empty  (** Zero-byte empty payload. *)
  | String of string  (** Immutable OCaml string payload. *)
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
let empty = Empty

(** Wraps an OCaml [string] as a payload ([Empty] when empty).
    @param s Source string.
    @return [Payload.t] value. *)
let of_string s = if Int.equal (String.length s) 0 then Empty else String s

(** Validates slice bounds `(offset, len)` against `capacity`.
    @param operation Calling function name for diagnostics.
    @param offset Requested byte offset.
    @param length Requested byte length.
    @param capacity Backing buffer capacity.
    @return [Ok ()] when valid, else [Error Buffer_bounds]. *)
let check_slice_bounds ~operation ~offset ~length ~capacity =
  if offset >= 0 && length >= 0 && offset <= capacity - length then Ok ()
  else
    Error
      (Error.make ~operation
         (Error.Buffer_bounds { offset; length; capacity }))

(** Validates and wraps a [bytes] slice.
    @param offset Optional start byte offset (default `0`).
    @param length Optional slice byte length (default `Bytes.length buf - offset`).
    @param buf Backing [bytes] buffer.
    @return [Ok payload] when valid, else [Error Buffer_bounds]. *)
let of_bytes ?(offset = 0) ?length buf =
  let cap = Bytes.length buf in
  let slice_len =
    match length with Some l -> l | None -> cap - offset
  in
  match
    check_slice_bounds ~operation:"Payload.of_bytes" ~offset ~length:slice_len
      ~capacity:cap
  with
  | Error _ as e -> e
  | Ok () ->
      if Int.equal slice_len 0 then Ok Empty
      else Ok (Bytes_slice { buf; offset; length = slice_len })

(** Validates and wraps a [Bigstring.t] slice.
    @param offset Optional start byte offset (default `0`).
    @param length Optional slice byte length (default `Bigstring.length buf - offset`).
    @param buf Backing [Bigstring.t] buffer.
    @return [Ok payload] when valid, else [Error Buffer_bounds]. *)
let of_bigstring ?(offset = 0) ?length buf =
  let cap = Bigstring.length buf in
  let slice_len =
    match length with Some l -> l | None -> cap - offset
  in
  match
    check_slice_bounds ~operation:"Payload.of_bigstring" ~offset
      ~length:slice_len ~capacity:cap
  with
  | Error _ as e -> e
  | Ok () ->
      if Int.equal slice_len 0 then Ok Empty
      else Ok (Bigstring_slice { buf; offset; length = slice_len })

(** Returns the exact byte length of [p].
    @param p Payload value.
    @return Non-negative byte length. *)
let byte_length p =
  match p with
  | Empty -> 0
  | String s -> String.length s
  | Bytes_slice { length; _ } -> length
  | Bigstring_slice { length; _ } -> length

(** Checks whether [p] has zero bytes.
    @param p Payload value.
    @return [true] when `byte_length p = 0`. *)
let is_empty p = Int.equal (byte_length p) 0

(** Materializes [p] into a fresh OCaml [string].
    @param p Payload value.
    @return Binary string contents of [p]. *)
let to_string p =
  match p with
  | Empty -> ""
  | String s -> s
  | Bytes_slice { buf; offset; length } -> Bytes.sub_string buf offset length
  | Bigstring_slice { buf; offset; length } ->
      String.init length (fun i -> Bigarray.Array1.get buf (offset + i))

(** Materializes [p] into a fresh mutable [bytes] buffer.
    @param p Payload value.
    @return Newly allocated [bytes] copy of [p]. *)
let to_bytes p =
  match p with
  | Empty -> Bytes.empty
  | String s -> Bytes.of_string s
  | Bytes_slice { buf; offset; length } -> Bytes.sub buf offset length
  | Bigstring_slice { buf; offset; length } ->
      Bytes.init length (fun i -> Bigarray.Array1.get buf (offset + i))

(** Materializes [p] into a fresh C-layout [Bigstring.t].
    @param p Payload value.
    @return Newly allocated [Bigstring.t] copy of [p]. *)
let to_bigstring p =
  match p with
  | Empty -> Bigstring.of_string ""
  | String s -> Bigstring.of_string s
  | Bytes_slice { buf; offset; length } ->
      let ba =
        Bigarray.Array1.create Bigarray.char Bigarray.c_layout length
      in
      for i = 0 to length - 1 do
        Bigarray.Array1.set ba i (Bytes.get buf (offset + i))
      done;
      ba
  | Bigstring_slice { buf; offset; length } ->
      let ba =
        Bigarray.Array1.create Bigarray.char Bigarray.c_layout length
      in
      for i = 0 to length - 1 do
        Bigarray.Array1.set ba i (Bigarray.Array1.get buf (offset + i))
      done;
      ba

(** Content-wise byte equality across any two [Payload.t] representations.
    @param a First payload.
    @param b Second payload.
    @return [true] when both represent identical byte sequences. *)
let equal a b = String.equal (to_string a) (to_string b)

(** Pretty-prints a concise summary of [p] onto [fmt].
    @param fmt Destination formatter.
    @param p Payload value.
    @return [()]. *)
let pp fmt p =
  match p with
  | Empty -> Format.pp_print_string fmt "Payload.Empty"
  | String s -> Format.fprintf fmt "Payload.String(%dB)" (String.length s)
  | Bytes_slice { length; _ } ->
      Format.fprintf fmt "Payload.Bytes_slice(%dB)" length
  | Bigstring_slice { length; _ } ->
      Format.fprintf fmt "Payload.Bigstring_slice(%dB)" length
