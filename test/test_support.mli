(** Strongly-typed, zero-`unwrap` test combinators and suite runner for
    [Ocaml_abstract_http] integration and unit test suites. *)

(** Named test case returning [(unit, Ocaml_abstract_http.Error.t) result]. *)
type test_case = {
  name : string;  (** Descriptive test case label. *)
  fn : unit -> (unit, Ocaml_abstract_http.Error.t) result;  (** Test body. *)
}

(** Constructs a named [test_case].
    @param name Test case title.
    @param fn Fallible test computation.
    @return [test_case] record. *)
val test :
  string -> (unit -> (unit, Ocaml_abstract_http.Error.t) result) -> test_case

(** Fails with a descriptive [Invalid_value] error when [cond] is [false].
    @param msg Diagnostic assertion message.
    @param cond Boolean condition expected to be [true].
    @return [Ok ()] when [cond] holds, else [Error err]. *)
val check_true :
  msg:string -> bool -> (unit, Ocaml_abstract_http.Error.t) result

(** Asserts equality between [expected] and [actual] using [eq] and [pp].
    @param msg Diagnostic label.
    @param eq Equality predicate.
    @param pp Pretty-printer for mismatch reporting.
    @param expected Expected value.
    @param actual Actual value.
    @return [Ok ()] when [eq expected actual], else [Error err]. *)
val check_eq :
  msg:string ->
  eq:('a -> 'a -> bool) ->
  pp:(Format.formatter -> 'a -> unit) ->
  expected:'a ->
  actual:'a ->
  (unit, Ocaml_abstract_http.Error.t) result

(** Asserts that [res] is [Ok v] and returns [Ok v] (or propagates [Error]).
    @param msg Context label attached if [res] is [Error].
    @param res Result value to inspect.
    @return [Ok v] or annotated [Error]. *)
val check_ok :
  msg:string ->
  ('a, Ocaml_abstract_http.Error.t) result ->
  ('a, Ocaml_abstract_http.Error.t) result

(** Asserts that [res] is [Error err] and returns [Ok err] (failing if [res]
    unexpectedly succeeded with [Ok _]).
    @param msg Diagnostic label if [res] unexpectedly succeeded.
    @param res Result expected to fail.
    @return [Ok captured_err] when [res = Error captured_err], else [Error]. *)
val check_err :
  msg:string ->
  ('a, Ocaml_abstract_http.Error.t) result ->
  (Ocaml_abstract_http.Error.t, Ocaml_abstract_http.Error.t) result

(** Asserts that [opt] is [Some v] without using `Option.get`.
    @param msg Diagnostic label when [opt = None].
    @param opt Optional value expected to be [Some _].
    @return [Ok v] or [Error err]. *)
val check_some :
  msg:string -> 'a option -> ('a, Ocaml_abstract_http.Error.t) result

(** Asserts that [opt] is [None].
    @param msg Diagnostic label when [opt = Some _].
    @param opt Optional value expected to be [None].
    @return [Ok ()] or [Error err]. *)
val check_none :
  msg:string -> 'a option -> (unit, Ocaml_abstract_http.Error.t) result

(** Runs [cases] sequentially under [suite_name] and exits non-zero if any case
    returns [Error] or raises an unexpected exception.
    @param suite_name Suite header label.
    @param cases Ordered list of [test_case] items.
    @return [()] on 100% pass (exits with code `1` on any failure). *)
val run_suite : string -> test_case list -> unit
