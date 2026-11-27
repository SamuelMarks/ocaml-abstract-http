(** Monadic binding operators, safe list traversals, and bracketed resource
    protection over [('a, Error.t) result]. *)

(** Monadic bind operator sequencing two [('a, Error.t) result] computations.
    @param r Upstream result computation.
    @param f Continuation invoked when [r] is [Ok v].
    @return [f v] when [r = Ok v], or [Error e] when [r = Error e]. *)
val ( let* ) : ('a, Error.t) result -> ('a -> ('b, Error.t) result) -> ('b, Error.t) result

(** Functor map operator transforming a successful [('a, Error.t) result].
    @param r Upstream result computation.
    @param f Pure transformation applied when [r] is [Ok v].
    @return [Ok (f v)] when [r = Ok v], or [Error e] when [r = Error e]. *)
val ( let+ ) : ('a, Error.t) result -> ('a -> 'b) -> ('b, Error.t) result

(** Applicative product operator pairing two [('a, Error.t) result] values.
    @param a First result computation.
    @param b Second result computation.
    @return [Ok (va, vb)] when both succeed, or the first [Error] encountered. *)
val ( and+ ) : ('a, Error.t) result -> ('b, Error.t) result -> ('a * 'b, Error.t) result

(** Wraps a pure value in [Ok].
    @param v Value to lift.
    @return [Ok v]. *)
val return : 'a -> ('a, Error.t) result

(** Wraps an [Error.t] in [Error].
    @param err Structured error value.
    @return [Error err]. *)
val fail : Error.t -> ('a, Error.t) result

(** Asserts boolean condition [cond], failing with [err ()] when [false].
    @param cond Boolean invariant to check.
    @param err Thunk producing [Error.t] only when [cond] is [false].
    @return [Ok ()] when [cond] is [true], else [Error (err ())]. *)
val guard : bool -> (unit -> Error.t) -> (unit, Error.t) result

(** Maps a fallible function left-to-right across [xs], short-circuiting on error.
    @param f Fallible element mapper.
    @param xs Input list.
    @return [Ok mapped_list] or the first [Error] encountered. *)
val map_list : ('a -> ('b, Error.t) result) -> 'a list -> ('b list, Error.t) result

(** Applies a fallible side-effecting function left-to-right across [xs].
    @param f Fallible element consumer.
    @param xs Input list.
    @return [Ok ()] or the first [Error] encountered. *)
val iter_list : ('a -> (unit, Error.t) result) -> 'a list -> (unit, Error.t) result

(** Folds a fallible accumulator step left-to-right across [xs].
    @param f Fallible fold step [('acc -> 'a -> ('acc, Error.t) result)].
    @param init Initial accumulator state.
    @param xs Input list.
    @return [Ok final_acc] or the first [Error] encountered. *)
val fold_list :
  ('acc -> 'a -> ('acc, Error.t) result) ->
  'acc ->
  'a list ->
  ('acc, Error.t) result

(** Maps a fallible optional selector across [xs], keeping only [Some] outputs.
    @param f Fallible element filter-mapper.
    @param xs Input list.
    @return [Ok filtered_list] or the first [Error] encountered. *)
val filter_map_list :
  ('a -> ('b option, Error.t) result) -> 'a list -> ('b list, Error.t) result

(** Acquires a resource, runs [body], and unconditionally runs [release],
    preserving the primary [body] error if both [body] and [release] fail.
    @param acquire Resource acquisition thunk.
    @param release Idempotent cleanup function invoked after [body].
    @param body Computation using the acquired resource.
    @return Result of [body] combined with [release] via [Error.keep_first]. *)
val protect :
  acquire:(unit -> ('r, Error.t) result) ->
  release:('r -> (unit, Error.t) result) ->
  ('r -> ('a, Error.t) result) ->
  ('a, Error.t) result
