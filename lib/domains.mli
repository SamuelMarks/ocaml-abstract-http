(** OCaml 5.5 multicore [Domain] worker pools executing parallel HTTP transfers
    with domain-local [Client.t] handles. *)

(** Pure specification of an outgoing HTTP request suitable for safe transfer
    across OCaml 5.5 domain boundaries. *)
type request_spec = {
  method_ : Types.Method.t;  (** HTTP verb to execute. *)
  url : string;  (** Absolute or relative target URL. *)
  headers : (Types.Header_name.t * string) list;  (** Validated request headers. *)
  body : Payload.t;  (** Binary request payload. *)
}

(** Queries the recommended number of parallel OCaml 5.5 worker domains (`>= 1`).
    @param () Unit argument.
    @return Positive recommended worker domain count. *)
val recommended_domains : unit -> int

(** Executes [tasks] concurrently across up to [?domains] OCaml 5.5 domains,
    allocating one domain-local [Client.t] per worker domain so domain-affinity
    invariants hold by construction.
    @param domains Optional worker domain cap (`>= 1`; defaults to
    [recommended_domains ()]).
    @param base_url Optional base URL applied to each domain-local [Client.t].
    @param config Optional [Config.spec] applied to each domain-local [Client.t].
    @param tasks Ordered list of `(Client.t -> ('a, Error.t) result)` tasks.
    @return [Ok ordered_results] matching [tasks] order, or the first [Error]
    encountered. *)
val run_pool :
  ?domains:int ->
  ?base_url:string ->
  ?config:Config.spec ->
  (Client.t -> ('a, Error.t) result) list ->
  ('a list, Error.t) result

(** Maps [f] over [inputs] in parallel across up to [?domains] OCaml 5.5
    domains using domain-local [Client.t] instances.
    @param domains Optional worker domain cap (`>= 1`).
    @param base_url Optional base URL for domain-local clients.
    @param config Optional [Config.spec] for domain-local clients.
    @param f Worker function `(Client.t -> 'a -> ('b, Error.t) result)`.
    @param inputs Ordered input list.
    @return [Ok ordered_outputs] or first [Error]. *)
val map_parallel :
  ?domains:int ->
  ?base_url:string ->
  ?config:Config.spec ->
  (Client.t -> 'a -> ('b, Error.t) result) ->
  'a list ->
  ('b list, Error.t) result

(** Executes a batch of pure [request_spec] descriptions in parallel across
    OCaml 5.5 domains and collects immutable [Response.snapshot] values in
    input order.
    @param domains Optional worker domain cap (`>= 1`).
    @param base_url Optional base URL for domain-local clients.
    @param config Optional [Config.spec] for domain-local clients.
    @param specs Ordered list of [request_spec] items.
    @return [Ok snapshots] in input order, or first [Error]. *)
val send_batch :
  ?domains:int ->
  ?base_url:string ->
  ?config:Config.spec ->
  request_spec list ->
  (Response.snapshot list, Error.t) result
