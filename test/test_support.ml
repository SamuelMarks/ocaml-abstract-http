(** Strongly-typed, zero-`unwrap` test combinators and suite runner for
    [Ocaml_abstract_http] integration and unit test suites. *)

(** Alias for unified {!Ocaml_abstract_http.Error} module. *)
module E = Ocaml_abstract_http.Error

(** Named test case returning [(unit, Ocaml_abstract_http.Error.t) result]. *)
type test_case = {
  name : string;  (** Descriptive test case label. *)
  fn : unit -> (unit, E.t) result;  (** Test body. *)
}

(** Constructs a named [test_case].
    @param name Test case title.
    @param fn Fallible test computation.
    @return [test_case] record. *)
let test name fn = { name; fn }

(** Fails with a descriptive [Invalid_value] error when [cond] is [false].
    @param msg Diagnostic assertion message.
    @param cond Boolean condition expected to be [true].
    @return [Ok ()] when [cond] holds, else [Error err]. *)
let check_true ~msg cond =
  if cond then Ok ()
  else
    Error
      (E.make ~operation:"Test_support.check_true"
         (E.Invalid_value { field = "assertion"; reason = msg }))

(** Asserts equality between [expected] and [actual] using [eq] and [pp].
    @param msg Diagnostic label.
    @param eq Equality predicate.
    @param pp Pretty-printer for mismatch reporting.
    @param expected Expected value.
    @param actual Actual value.
    @return [Ok ()] when [eq expected actual], else [Error err]. *)
let check_eq ~msg ~eq ~pp ~expected ~actual =
  if eq expected actual then Ok ()
  else
    let detail =
      Format.asprintf "%s: expected=%a actual=%a" msg pp expected pp actual
    in
    Error
      (E.make ~operation:"Test_support.check_eq"
         (E.Invalid_value { field = "equality"; reason = detail }))

(** Asserts that [res] is [Ok v] and returns [Ok v].
    @param msg Context label attached if [res] is [Error].
    @param res Result value to inspect.
    @return [Ok v] or annotated [Error]. *)
let check_ok ~msg res =
  match res with Ok v -> Ok v | Error e -> Error (E.with_detail msg e)

(** Asserts that [res] is [Error err] and returns [Ok err].
    @param msg Diagnostic label if [res] unexpectedly succeeded.
    @param res Result expected to fail.
    @return [Ok captured_err] when [res = Error captured_err], else [Error]. *)
let check_err ~msg res =
  match res with
  | Error e -> Ok e
  | Ok _ ->
      Error
        (E.make ~operation:"Test_support.check_err"
           (E.Invalid_value
              { field = "expected_error"; reason = msg ^ " unexpectedly returned Ok" }))

(** Asserts that [opt] is [Some v] without using `Option.get`.
    @param msg Diagnostic label when [opt = None].
    @param opt Optional value expected to be [Some _].
    @return [Ok v] or [Error err]. *)
let check_some ~msg opt =
  match opt with
  | Some v -> Ok v
  | None ->
      Error
        (E.make ~operation:"Test_support.check_some"
           (E.Invalid_value { field = "option"; reason = msg ^ " was None" }))

(** Asserts that [opt] is [None].
    @param msg Diagnostic label when [opt = Some _].
    @param opt Optional value expected to be [None].
    @return [Ok ()] or [Error err]. *)
let check_none ~msg opt =
  match opt with
  | None -> Ok ()
  | Some _ ->
      Error
        (E.make ~operation:"Test_support.check_none"
           (E.Invalid_value { field = "option"; reason = msg ^ " was Some" }))

(** Runs [cases] sequentially under [suite_name] and exits non-zero on failure.
    @param suite_name Suite header label.
    @param cases Ordered list of [test_case] items.
    @return [()] on 100% pass. *)
let run_suite suite_name cases =
  let failures = ref 0 in
  List.iter
    (fun tc ->
      let outcome =
        try tc.fn ()
        with exn ->
          Error
            (E.make ~operation:tc.name
               (E.Callback_failed
                  { callback = tc.name; detail = Printexc.to_string exn }))
      in
      match outcome with
      | Ok () -> Printf.printf "  [PASS] %s :: %s\n%!" suite_name tc.name
      | Error err ->
          incr failures;
          Printf.eprintf "  [FAIL] %s :: %s -> %s\n%!" suite_name tc.name
            (E.to_string err))
    cases;
  if !failures > 0 then (
    Printf.eprintf "[SUITE FAILED] %s: %d/%d case(s) failed.\n%!" suite_name
      !failures (List.length cases);
    Stdlib.exit 1)
  else
    Printf.printf "[SUITE PASS] %s: %d/%d case(s) passed.\n%!" suite_name
      (List.length cases) (List.length cases)
