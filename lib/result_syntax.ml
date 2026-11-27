(** Monadic binding operators, safe list traversals, and bracketed resource
    protection implementation. *)

(** Monadic bind operator sequencing two [('a, Error.t) result] computations.
    @param r Upstream result computation.
    @param f Continuation invoked when [r] is [Ok v].
    @return [f v] when [r = Ok v], or [Error e] when [r = Error e]. *)
let ( let* ) r f = match r with Ok v -> f v | Error _ as e -> e

(** Functor map operator transforming a successful [('a, Error.t) result].
    @param r Upstream result computation.
    @param f Pure transformation applied when [r] is [Ok v].
    @return [Ok (f v)] when [r = Ok v], or [Error e] when [r = Error e]. *)
let ( let+ ) r f = match r with Ok v -> Ok (f v) | Error _ as e -> e

(** Applicative product operator pairing two [('a, Error.t) result] values.
    @param a First result computation.
    @param b Second result computation.
    @return [Ok (va, vb)] when both succeed, or the first [Error] encountered. *)
let ( and+ ) a b =
  match (a, b) with
  | Ok va, Ok vb -> Ok (va, vb)
  | (Error _ as e), _ -> e
  | Ok _, (Error _ as e) -> e

(** Wraps a pure value in [Ok].
    @param v Value to lift.
    @return [Ok v]. *)
let return v = Ok v

(** Wraps an [Error.t] in [Error].
    @param err Structured error value.
    @return [Error err]. *)
let fail err = Error err

(** Asserts boolean condition [cond], failing with [err ()] when [false].
    @param cond Boolean invariant to check.
    @param err Thunk producing [Error.t] only when [cond] is [false].
    @return [Ok ()] when [cond] is [true], else [Error (err ())]. *)
let guard cond err = if cond then Ok () else Error (err ())

(** Maps a fallible function left-to-right across [xs], short-circuiting on error.
    @param f Fallible element mapper.
    @param xs Input list.
    @return [Ok mapped_list] or the first [Error] encountered. *)
let map_list f xs =
  let rec loop rem acc =
    match rem with
    | [] -> Ok (List.rev acc)
    | x :: rest -> (
        match f x with
        | Ok y -> loop rest (y :: acc)
        | Error _ as e -> e)
  in
  loop xs []

(** Applies a fallible side-effecting function left-to-right across [xs].
    @param f Fallible element consumer.
    @param xs Input list.
    @return [Ok ()] or the first [Error] encountered. *)
let rec iter_list f xs =
  match xs with
  | [] -> Ok ()
  | x :: rest -> (
      match f x with Ok () -> iter_list f rest | Error _ as e -> e)

(** Folds a fallible accumulator step left-to-right across [xs].
    @param f Fallible fold step [('acc -> 'a -> ('acc, Error.t) result)].
    @param init Initial accumulator state.
    @param xs Input list.
    @return [Ok final_acc] or the first [Error] encountered. *)
let rec fold_list f init xs =
  match xs with
  | [] -> Ok init
  | x :: rest -> (
      match f init x with
      | Ok next -> fold_list f next rest
      | Error _ as e -> e)

(** Maps a fallible optional selector across [xs], keeping only [Some] outputs.
    @param f Fallible element filter-mapper.
    @param xs Input list.
    @return [Ok filtered_list] or the first [Error] encountered. *)
let filter_map_list f xs =
  let rec loop rem acc =
    match rem with
    | [] -> Ok (List.rev acc)
    | x :: rest -> (
        match f x with
        | Ok (Some y) -> loop rest (y :: acc)
        | Ok None -> loop rest acc
        | Error _ as e -> e)
  in
  loop xs []

(** Acquires a resource, runs [body], and unconditionally runs [release],
    preserving the primary [body] error if both [body] and [release] fail.
    @param acquire Resource acquisition thunk.
    @param release Idempotent cleanup function invoked after [body].
    @param body Computation using the acquired resource.
    @return Result of [body] combined with [release] via [Error.keep_first]. *)
let protect ~acquire ~release body =
  match acquire () with
  | Error _ as e -> e
  | Ok r ->
      let primary = body r in
      let cleanup = release r in
      Error.keep_first primary cleanup
