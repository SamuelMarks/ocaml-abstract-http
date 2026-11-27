(** OCaml 5.5 multicore [Domain] worker pools executing parallel HTTP transfers
    with domain-local [Client.t] handles. *)

open Result_syntax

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
let recommended_domains () = max 1 (Domain.recommended_domain_count ())

(** Safely evaluates [task client], converting any uncaught OCaml exception
    into a structured [Error.Callback_failed].
    @param task Task closure receiving the domain-local [Client.t].
    @param cli Open domain-local [Client.t].
    @return [('a, Error.t) result]. *)
let run_task_safe task cli =
  try task cli
  with exn ->
    Error
      (Error.make ~operation:"Domains.run_pool"
         (Callback_failed
            { callback = "domain_task"; detail = Printexc.to_string exn }))

(** Executes [tasks] concurrently across up to [?domains] OCaml 5.5 domains.
    @param domains Optional worker domain cap (`>= 1`).
    @param base_url Optional base URL applied to each domain-local [Client.t].
    @param config Optional [Config.spec] applied to each domain-local [Client.t].
    @param tasks Ordered list of `(Client.t -> ('a, Error.t) result)` tasks.
    @return [Ok ordered_results] or first [Error]. *)
let run_pool ?domains ?base_url ?config tasks =
  let cap = match domains with Some d -> d | None -> recommended_domains () in
  if cap < 1 then
    Error
      (Error.make ~operation:"Domains.run_pool"
         (Invalid_value { field = "domains"; reason = "must be at least 1" }))
  else
    match tasks with
    | [] -> Ok []
    | _ ->
        Client.with_global (fun () ->
            let task_arr = Array.of_list tasks in
            let total = Array.length task_arr in
            let n_workers = min cap total in
            let default_err =
              Error
                (Error.make ~operation:"Domains.run_pool" Error.Canceled)
            in
            let results = Array.make total default_err in
            let mtx = Mutex.create () in
            let next_idx = ref 0 in
            let claim_index () =
              Mutex.lock mtx;
              let idx = !next_idx in
              if idx < total then next_idx := idx + 1;
              Mutex.unlock mtx;
              idx
            in
            let worker () =
              Client.with_client ?base_url ?config (fun cli ->
                  let rec loop () =
                    let idx = claim_index () in
                    if idx >= total then Ok ()
                    else (
                      results.(idx) <- run_task_safe task_arr.(idx) cli;
                      loop ())
                  in
                  loop ())
            in
            let spawned =
              Array.init n_workers (fun _ -> Domain.spawn worker)
            in
            let worker_results = Array.map Domain.join spawned in
            let rec check_workers i =
              if i >= n_workers then Ok ()
              else
                let* () = worker_results.(i) in
                check_workers (i + 1)
            in
            let* () = check_workers 0 in
            let rec collect i acc =
              if i < 0 then Ok acc
              else
                let* v = results.(i) in
                collect (i - 1) (v :: acc)
            in
            collect (total - 1) [])

(** Maps [f] over [inputs] in parallel across up to [?domains] OCaml 5.5
    domains.
    @param domains Optional worker domain cap (`>= 1`).
    @param base_url Optional base URL for domain-local clients.
    @param config Optional [Config.spec] for domain-local clients.
    @param f Worker function `(Client.t -> 'a -> ('b, Error.t) result)`.
    @param inputs Ordered input list.
    @return [Ok ordered_outputs] or first [Error]. *)
let map_parallel ?domains ?base_url ?config f inputs =
  let tasks = List.map (fun x cli -> f cli x) inputs in
  run_pool ?domains ?base_url ?config tasks

(** Executes a batch of pure [request_spec] descriptions in parallel across
    OCaml 5.5 domains.
    @param domains Optional worker domain cap (`>= 1`).
    @param base_url Optional base URL for domain-local clients.
    @param config Optional [Config.spec] for domain-local clients.
    @param specs Ordered list of [request_spec] items.
    @return [Ok snapshots] in input order, or first [Error]. *)
let send_batch ?domains ?base_url ?config specs =
  map_parallel ?domains ?base_url ?config
    (fun cli spec ->
      Request.with_request ~method_:spec.method_ ~headers:spec.headers
        ~body:spec.body spec.url (fun req -> Client.send_snapshot req cli))
    specs
