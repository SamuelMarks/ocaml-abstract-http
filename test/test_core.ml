(** Comprehensive unit tests covering [Error], [Result_syntax], [Types],
    [Payload], [Ffi_bridge], [Registry], [Headers], [Cookie_jar], [Multipart],
    [Cancel_token], [Config], [Request], [Response], [Future], [Multi], [Auth],
    [Oauth2], [Log], [Test_support], and [Loopback_server]. *)

open Ocaml_abstract_http
open Ocaml_abstract_http.Result_syntax

(** Alias for {!Test_support}. *)
module T = Test_support

(** Exhaustive list of all 27 {!Error.kind} variants for total branch coverage. *)
let all_error_kinds : Error.kind list =
  [
    Error.Invalid_argument;
    Error.Out_of_memory;
    Error.Io;
    Error.Not_supported;
    Error.Timeout;
    Error.Syscall;
    Error.Ws_framing;
    Error.Ws_handshake;
    Error.Sse_parse;
    Error.Sse_oom;
    Error.Ws_closed;
    Error.Access_denied;
    Error.Already_exists;
    Error.Redirect_loop;
    Error.Message_too_large;
    Error.Connection_refused;
    Error.Host_unreachable;
    Error.Canceled;
    Error.Unknown_c_code { code = -4242 };
    Error.Closed_handle { resource = "Headers" };
    Error.Null_pointer { parameter = "ptr" };
    Error.Invalid_value { field = "f"; reason = "r" };
    Error.Buffer_bounds { offset = 1; length = 2; capacity = 2 };
    Error.Callback_failed { callback = "cb"; detail = "boom" };
    Error.Type_witness_mismatch { resource = "Tls"; slot_id = 7 };
    Error.Domain_violation { expected_domain = 0; actual_domain = 1 };
    Error.Dynamic_symbol_missing { library = "lib"; symbol = "sym" };
  ]

(** Tests every variant, C code mapping, category, retryability, ordering, and
    formatting branch in {!Error}.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_error () =
  let module R = Cah_raw.C_abstract_http_error in
  let c_codes =
    [
      R.c_abstract_http_err_inval;
      R.c_abstract_http_err_nomem;
      R.c_abstract_http_err_io;
      R.c_abstract_http_err_notsup;
      R.c_abstract_http_err_timeout;
      R.c_abstract_http_err_syscall;
      R.c_abstract_http_err_ws_framing;
      R.c_abstract_http_err_ws_handshake;
      R.c_abstract_http_err_sse_parse;
      R.c_abstract_http_err_sse_oom;
      R.c_abstract_http_err_ws_closed;
      R.c_abstract_http_err_acces;
      R.c_abstract_http_err_exist;
      R.c_abstract_http_err_loop;
      R.c_abstract_http_err_msgsize;
      R.c_abstract_http_err_connrefused;
      R.c_abstract_http_err_hostunreach;
      R.c_abstract_http_err_canceled;
      -7777;
    ]
  in
  let* () = T.check_ok ~msg:"check_c_rc 0" (Error.check_c_rc ~operation:"ok" 0) in
  let* () =
    iter_list
      (fun rc ->
        let* e = T.check_err ~msg:"c_rc" (Error.check_c_rc ~detail:"d" ~operation:"op" rc) in
        let back = Error.to_c_rc e in
        T.check_true ~msg:"non-zero back" (back <> 0))
      c_codes
  in
  let zero_unk = Error.make ~operation:"z" (Error.Unknown_c_code { code = 0 }) in
  let* () =
    T.check_true ~msg:"unknown 0 -> io"
      (Int.equal (Error.to_c_rc zero_unk) R.c_abstract_http_err_io)
  in
  let all_cats =
    [
      Error.Transport;
      Error.Protocol;
      Error.Tls_or_auth;
      Error.Timeout_err;
      Error.Memory;
      Error.Validation;
      Error.Lifecycle;
      Error.Concurrency;
      Error.Canceled_err;
    ]
  in
  let* () =
    iter_list
      (fun c ->
        let* () = T.check_true ~msg:"cat eq" (Error.equal_category c c) in
        T.check_true ~msg:"cat str" (String.length (Error.category_to_string c) > 0))
      all_cats
  in
  let* () =
    T.check_true ~msg:"cat neq"
      (not (Error.equal_category Error.Transport Error.Protocol))
  in
  let* retryable_count =
    fold_list
      (fun acc k ->
        let e = Error.make ~operation:"k" k in
        let _rc = Error.to_c_rc e in
        let _cat = Error.category e in
        let _ks = Error.kind_to_string k in
        let* () = T.check_true ~msg:"kind eq" (Error.equal_kind k k) in
        let s1 = Error.to_string e in
        let e_det = Error.with_detail "extra" (Error.with_operation "k2" e) in
        let s2 = Format.asprintf "%a" Error.pp e_det in
        let* () = T.check_true ~msg:"fmt non-empty" (String.length s1 > 0 && String.length s2 > 0) in
        Ok (if Error.is_retryable e then acc + 1 else acc))
      0 all_error_kinds
  in
  let* () = T.check_true ~msg:"5 retryable kinds" (Int.equal retryable_count 5) in
  let e_a = Error.make ~operation:"op1" Error.Io in
  let e_b = Error.make ~operation:"op1" Error.Timeout in
  let e_c = Error.make ~operation:"op2" Error.Io in
  let e_d = Error.make ~detail:"d1" ~operation:"op1" Error.Io in
  let* () = T.check_true ~msg:"cmp kind" (Error.compare e_a e_b <> 0) in
  let* () = T.check_true ~msg:"cmp op" (Error.compare e_a e_c <> 0) in
  let* () = T.check_true ~msg:"cmp detail" (Error.compare e_a e_d <> 0) in
  let* () = T.check_true ~msg:"equal self" (Error.equal e_d e_d) in
  let* () = T.check_true ~msg:"not equal" (not (Error.equal e_a e_d)) in
  let* v = T.check_ok ~msg:"keep_first ok" (Error.keep_first (Ok 9) (Ok ())) in
  let* () = T.check_true ~msg:"keep_first val" (Int.equal v 9) in
  let* kf1 = T.check_err ~msg:"keep_first e1+ok" (Error.keep_first (Error e_a) (Ok ())) in
  let* () = T.check_true ~msg:"kf1=e_a" (Error.equal kf1 e_a) in
  let* kf2 = T.check_err ~msg:"keep_first e1+e2" (Error.keep_first (Error e_a) (Error e_b)) in
  let* () = T.check_true ~msg:"kf2=e_a" (Error.equal kf2 e_a) in
  let* kf3 = T.check_err ~msg:"keep_first ok+e2" (Error.keep_first (Ok 1) (Error e_b)) in
  T.check_true ~msg:"kf3=e_b" (Error.equal kf3 e_b)

(** Tests every combinator and error short-circuit in {!Result_syntax}.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_result_syntax () =
  let err1 = Error.make ~operation:"rs1" Error.Invalid_argument in
  let err2 = Error.make ~operation:"rs2" Error.Io in
  let prod_ok =
    let+ x = return 3 and+ y = return 4 in
    x + y
  in
  let* sum = T.check_ok ~msg:"and+ ok" prod_ok in
  let* () = T.check_true ~msg:"sum=7" (Int.equal sum 7) in
  let prod_e1 =
    let+ x = fail err1 and+ y = return 4 in
    x + y
  in
  let* _ = T.check_err ~msg:"and+ err1" prod_e1 in
  let prod_e2 =
    let+ x = return 3 and+ y = fail err2 in
    x + y
  in
  let* _ = T.check_err ~msg:"and+ err2" prod_e2 in
  let bind_e =
    let* x = fail err1 in
    return (x + 1)
  in
  let* _ = T.check_err ~msg:"let* err" bind_e in
  let* () = T.check_ok ~msg:"guard true" (guard true (fun () -> err1)) in
  let* _ = T.check_err ~msg:"guard false" (guard false (fun () -> err1)) in
  let* mapped = T.check_ok ~msg:"map_list ok" (map_list (fun x -> Ok (x * 2)) [ 1; 2; 3 ]) in
  let* () = T.check_true ~msg:"mapped=[2;4;6]" (mapped = [ 2; 4; 6 ]) in
  let* _ =
    T.check_err ~msg:"map_list err"
      (map_list (fun x -> if x = 2 then Error err1 else Ok x) [ 1; 2; 3 ])
  in
  let acc_ref = ref 0 in
  let* () =
    T.check_ok ~msg:"iter_list ok"
      (iter_list (fun x -> acc_ref := !acc_ref + x; Ok ()) [ 1; 2; 3 ])
  in
  let* _ =
    T.check_err ~msg:"iter_list err"
      (iter_list (fun x -> if x = 2 then Error err1 else Ok ()) [ 1; 2; 3 ])
  in
  let* folded =
    T.check_ok ~msg:"fold_list ok"
      (fold_list (fun a x -> Ok (a + x)) 0 [ 1; 2; 3 ])
  in
  let* () = T.check_true ~msg:"folded=6" (Int.equal folded 6) in
  let* _ =
    T.check_err ~msg:"fold_list err"
      (fold_list (fun a x -> if x = 2 then Error err1 else Ok (a + x)) 0 [ 1; 2; 3 ])
  in
  let* fmapped =
    T.check_ok ~msg:"filter_map_list ok"
      (filter_map_list
         (fun x -> if x mod 2 = 0 then Ok (Some (x * 10)) else Ok None)
         [ 1; 2; 3; 4 ])
  in
  let* () = T.check_true ~msg:"fmapped=[20;40]" (fmapped = [ 20; 40 ]) in
  let* _ =
    T.check_err ~msg:"filter_map_list err"
      (filter_map_list (fun x -> if x = 2 then Error err1 else Ok None) [ 1; 2 ])
  in
  let* _ =
    T.check_err ~msg:"protect acquire err"
      (protect ~acquire:(fun () -> Error err1) ~release:(fun () -> Ok ()) (fun () -> Ok 1))
  in
  let* pv =
    T.check_ok ~msg:"protect ok"
      (protect ~acquire:(fun () -> Ok 5) ~release:(fun _ -> Ok ()) (fun v -> Ok (v + 1)))
  in
  let* () = T.check_true ~msg:"pv=6" (Int.equal pv 6) in
  let* _ =
    T.check_err ~msg:"protect release err"
      (protect ~acquire:(fun () -> Ok 5) ~release:(fun _ -> Error err2) (fun v -> Ok v))
  in
  Ok ()

(** Tests all validated domain newtypes and bitmask sets in {!Types}.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_types () =
  let open Types in
  let* _ = T.check_err ~msg:"port 0" (Port.of_int 0) in
  let* _ = T.check_err ~msg:"port 70000" (Port.of_int 70000) in
  let* p80 = T.check_ok ~msg:"port 80" (Port.of_int 80) in
  let* p0 = T.check_ok ~msg:"port eph" (Port.of_int_or_ephemeral 0) in
  let* _ = T.check_err ~msg:"port -1" (Port.of_int_or_ephemeral (-1)) in
  let* _ = T.check_err ~msg:"port 70000 eph" (Port.of_int_or_ephemeral 70000) in
  let* () =
    T.check_true ~msg:"port ops"
      (Port.equal p0 Port.ephemeral
      && Port.compare p0 p80 < 0
      && Port.to_int p80 = 80
      && String.equal (Port.to_string p80) "80"
      && String.equal (Format.asprintf "%a" Port.pp p80) "80")
  in
  let* _ = T.check_err ~msg:"tmo -1L" (Timeout_ms.of_int64 (-1L)) in
  let* _ = T.check_err ~msg:"tmo -1" (Timeout_ms.of_int (-1)) in
  let* t0 = T.check_ok ~msg:"tmo 0L" (Timeout_ms.of_int64 0L) in
  let* t5 = T.check_ok ~msg:"tmo 5" (Timeout_ms.of_int 5) in
  let* () =
    T.check_true ~msg:"tmo ops"
      (Timeout_ms.equal t0 Timeout_ms.default
      && Timeout_ms.compare Timeout_ms.seconds_3 Timeout_ms.seconds_30 < 0
      && Int64.equal (Timeout_ms.to_int64 t5) 5L
      && String.equal (Timeout_ms.to_string t5) "5ms"
      && String.equal (Format.asprintf "%a" Timeout_ms.pp t5) "5ms")
  in
  let* _ = T.check_err ~msg:"sc 99" (Status_code.of_int 99) in
  let* _ = T.check_err ~msg:"sc 600" (Status_code.of_int 600) in
  let* s100 = T.check_ok ~msg:"100" (Status_code.of_int 100) in
  let* s200 = T.check_ok ~msg:"200" (Status_code.of_int 200) in
  let* s302 = T.check_ok ~msg:"302" (Status_code.of_int 302) in
  let* s404 = T.check_ok ~msg:"404" (Status_code.of_int 404) in
  let* s503 = T.check_ok ~msg:"503" (Status_code.of_int 503) in
  let* () =
    T.check_true ~msg:"status classes"
      (Status_code.equal_class (Status_code.classify s100) Status_code.Informational
      && Status_code.equal_class (Status_code.classify s200) Status_code.Success
      && Status_code.equal_class (Status_code.classify s302) Status_code.Redirection
      && Status_code.equal_class (Status_code.classify s404) Status_code.Client_error
      && Status_code.equal_class (Status_code.classify s503) Status_code.Server_error
      && Status_code.is_informational s100
      && (not (Status_code.is_informational s200))
      && Status_code.is_success s200
      && (not (Status_code.is_success s100))
      && (not (Status_code.is_success s302))
      && Status_code.is_redirect s302
      && (not (Status_code.is_redirect s200))
      && (not (Status_code.is_redirect s404))
      && Status_code.is_client_error s404
      && (not (Status_code.is_client_error s302))
      && (not (Status_code.is_client_error s503))
      && Status_code.is_server_error s503
      && (not (Status_code.is_server_error s404))
      && Status_code.equal s200 s200
      && Status_code.compare s200 s404 < 0
      && Status_code.to_int s200 = 200
      && String.equal (Status_code.to_string s200) "200"
      && String.equal (Format.asprintf "%a" Status_code.pp s200) "200")
  in
  let* _ = T.check_err ~msg:"empty hdr" (Header_name.of_string "") in
  let* _ = T.check_err ~msg:"bad hdr" (Header_name.of_string "Bad Header") in
  let* h1 =
    T.check_ok ~msg:"tchar hdr"
      (Header_name.of_string "X-Token_09!#$%&'*+.^`|~-")
  in
  let* h2 = T.check_ok ~msg:"h2" (Header_name.of_string "x-token_09!#$%&'*+.^`|~-") in
  let* () =
    T.check_true ~msg:"hdr ops"
      (Header_name.equal h1 h2
      && Header_name.compare h1 h2 = 0
      && String.length (Header_name.to_string h1) > 0
      && String.length (Header_name.lowercase h1) > 0
      && String.length (Format.asprintf "%a" Header_name.pp h1) > 0)
  in
  let methods =
    [
      Method.Get;
      Method.Post;
      Method.Put;
      Method.Delete;
      Method.Patch;
      Method.Head;
      Method.Options;
      Method.Trace;
      Method.Query;
      Method.Connect;
    ]
  in
  let* () =
    iter_list
      (fun m ->
        let* m2 = T.check_ok ~msg:"meth c" (Method.of_c_int (Method.to_c_int m)) in
        let* m3 =
          T.check_ok ~msg:"meth str"
            (Method.of_string (" " ^ String.lowercase_ascii (Method.to_string m) ^ " "))
        in
        T.check_true ~msg:"meth eq"
          (Method.equal m m2
          && Method.equal m m3
          && Method.compare m m2 = 0
          && String.length (Format.asprintf "%a" Method.pp m) > 0))
      methods
  in
  let* _ = T.check_err ~msg:"bad meth c" (Method.of_c_int 999) in
  let* _ = T.check_err ~msg:"bad meth s" (Method.of_string "INVALID") in
  let policies = [ Retry_policy.No_retry; Retry_policy.Linear; Retry_policy.Exponential ] in
  let* () =
    iter_list
      (fun p ->
        let* p2 = T.check_ok ~msg:"pol c" (Retry_policy.of_c_int (Retry_policy.to_c_int p)) in
        T.check_true ~msg:"pol eq"
          (Retry_policy.equal p p2
          && Retry_policy.compare p p2 = 0
          && String.length (Format.asprintf "%a" Retry_policy.pp p) > 0))
      policies
  in
  let* _ = T.check_err ~msg:"bad pol" (Retry_policy.of_c_int 999) in
  let modalities =
    [
      Modality.Sync;
      Modality.Async;
      Modality.Thread_pool;
      Modality.Multiprocess;
      Modality.Greenthread;
      Modality.Message_passing;
    ]
  in
  let* () =
    iter_list
      (fun m ->
        let* m2 = T.check_ok ~msg:"mod c" (Modality.of_c_int (Modality.to_c_int m)) in
        T.check_true ~msg:"mod eq"
          (Modality.equal m m2
          && Modality.compare m m2 = 0
          && String.length (Format.asprintf "%a" Modality.pp m) > 0))
      modalities
  in
  let* _ = T.check_err ~msg:"bad mod" (Modality.of_c_int 999) in
  let hvs = [ Http_version.Http_1_0; Http_version.Http_1_1; Http_version.Http_2; Http_version.Http_3 ] in
  let* () =
    iter_list
      (fun v ->
        T.check_true ~msg:"hv"
          (Http_version.equal v v
          && Http_version.compare v v = 0
          && String.length (Format.asprintf "%a" Http_version.pp v) > 0))
      hvs
  in
  let hv_set =
    Http_version.Set.union
      (Http_version.Set.singleton Http_version.Http_1_1)
      (Http_version.Set.of_list hvs)
  in
  let hv_inter = Http_version.Set.inter hv_set Http_version.Set.any in
  let* hv_back =
    T.check_ok ~msg:"hv mask"
      (Http_version.Set.of_c_mask (Http_version.Set.to_c_mask hv_inter))
  in
  let* _ = T.check_err ~msg:"hv mask -1" (Http_version.Set.of_c_mask (-1)) in
  let* _ = T.check_err ~msg:"hv mask 999" (Http_version.Set.of_c_mask 999) in
  let* () =
    T.check_true ~msg:"hv set ops"
      (Http_version.Set.equal hv_inter hv_back
      && (not (Http_version.Set.mem Http_version.Http_1_0 Http_version.Set.default))
      && List.length (Http_version.Set.to_list hv_back) = 4
      && String.length (Format.asprintf "%a" Http_version.Set.pp hv_back) > 0)
  in
  let tvs = [ Tls_version.Tls_1_0; Tls_version.Tls_1_1; Tls_version.Tls_1_2; Tls_version.Tls_1_3 ] in
  let* () =
    iter_list
      (fun v ->
        T.check_true ~msg:"tv"
          (Tls_version.equal v v
          && Tls_version.compare v v = 0
          && String.length (Format.asprintf "%a" Tls_version.pp v) > 0))
      tvs
  in
  let tv_set =
    Tls_version.Set.union
      (Tls_version.Set.singleton Tls_version.Tls_1_2)
      (Tls_version.Set.of_list tvs)
  in
  let tv_inter = Tls_version.Set.inter tv_set Tls_version.Set.modern in
  let* tv_back =
    T.check_ok ~msg:"tv mask"
      (Tls_version.Set.of_c_mask (Tls_version.Set.to_c_mask tv_inter))
  in
  let* _ = T.check_err ~msg:"tv mask -1" (Tls_version.Set.of_c_mask (-1)) in
  let* _ = T.check_err ~msg:"tv mask 999" (Tls_version.Set.of_c_mask 999) in
  T.check_true ~msg:"tv set ops"
    (Tls_version.Set.equal tv_inter tv_back
    && (not (Tls_version.Set.mem Tls_version.Tls_1_0 Tls_version.Set.default))
    && List.length (Tls_version.Set.to_list tv_back) = 2
    && String.length (Format.asprintf "%a" Tls_version.Set.pp tv_back) > 0)

(** Tests {!Payload} and {!Payload.Bigstring} slices, bounds checks, and
    conversions.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_payload () =
  let module B = Payload.Bigstring in
  let* _ = T.check_err ~msg:"bs -1" (B.create (-1)) in
  let* bs = T.check_ok ~msg:"bs 4" (B.create 4) in
  let* _ = T.check_err ~msg:"bs get -1" (B.get bs (-1)) in
  let* _ = T.check_err ~msg:"bs get 4" (B.get bs 4) in
  let* _ = T.check_err ~msg:"bs set -1" (B.set bs (-1) 'a') in
  let* _ = T.check_err ~msg:"bs set 4" (B.set bs 4 'a') in
  let* () = T.check_ok ~msg:"bs set 0" (B.set bs 0 'x') in
  let* ch = T.check_ok ~msg:"bs get 0" (B.get bs 0) in
  let* () = T.check_true ~msg:"ch='x'" (Char.equal ch 'x') in
  let* _ = T.check_err ~msg:"sub -1" (B.sub ~offset:(-1) ~length:1 bs) in
  let* _ = T.check_err ~msg:"sub len -1" (B.sub ~offset:0 ~length:(-1) bs) in
  let* _ = T.check_err ~msg:"sub overflow" (B.sub ~offset:3 ~length:2 bs) in
  let* sub_bs = T.check_ok ~msg:"sub ok" (B.sub ~offset:0 ~length:2 bs) in
  let* () = T.check_true ~msg:"sub len 2" (B.length sub_bs = 2) in
  let bs_a = B.of_string "abcd" in
  let bs_b = B.of_bytes (Bytes.of_string "abcd") in
  let bs_c = B.of_string "abce" in
  let* () =
    T.check_true ~msg:"bs eq/conv"
      (B.equal bs_a bs_b
      && (not (B.equal bs_a sub_bs))
      && (not (B.equal bs_a bs_c))
      && String.equal (B.to_string bs_a) "abcd"
      && Bytes.equal (B.to_bytes bs_a) (Bytes.of_string "abcd"))
  in
  let p_emp = Payload.of_string "" in
  let p_str = Payload.of_string "hello" in
  let* _ = T.check_err ~msg:"p bytes oob" (Payload.of_bytes ~offset:(-1) (Bytes.of_string "hi")) in
  let* p_b0 = T.check_ok ~msg:"p bytes 0" (Payload.of_bytes ~length:0 (Bytes.of_string "hi")) in
  let* p_bfull = T.check_ok ~msg:"p bytes full" (Payload.of_bytes (Bytes.of_string "hello")) in
  let* p_bslice =
    T.check_ok ~msg:"p bytes slice"
      (Payload.of_bytes ~offset:1 ~length:5 (Bytes.of_string "_hello_"))
  in
  let* _ = T.check_err ~msg:"p bs oob" (Payload.of_bigstring ~offset:(-1) bs_a) in
  let* p_bs0 = T.check_ok ~msg:"p bs 0" (Payload.of_bigstring ~length:0 bs_a) in
  let* p_bsfull = T.check_ok ~msg:"p bs full" (Payload.of_bigstring (B.of_string "hello")) in
  let* p_bsslice =
    T.check_ok ~msg:"p bs slice"
      (Payload.of_bigstring ~offset:1 ~length:5 (B.of_string "_hello_"))
  in
  let all_p = [ p_emp; p_str; p_bslice; p_bsslice ] in
  let* () =
    iter_list
      (fun p ->
        let _s = Payload.to_string p in
        let _b = Payload.to_bytes p in
        let _ba = Payload.to_bigstring p in
        let _pp = Format.asprintf "%a" Payload.pp p in
        Ok ())
      all_p
  in
  T.check_true ~msg:"payload props"
    (Payload.is_empty Payload.empty
    && Payload.is_empty p_b0
    && Payload.is_empty p_bs0
    && (not (Payload.is_empty p_str))
    && Payload.byte_length p_bslice = 5
    && Payload.byte_length p_bsslice = 5
    && Payload.equal p_str p_bfull
    && Payload.equal p_bslice p_bsfull
    && Payload.equal p_str p_bsslice)

(** Tests {!Ffi_bridge} handle guards and {!Registry} witness checks.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_ffi_bridge_and_registry () =
  let* v = T.check_ok ~msg:"unwrap ok" (Ffi_bridge.unwrap_created ~operation:"t" (0, Some 11)) in
  let* () = T.check_true ~msg:"v=11" (Int.equal v 11) in
  let* e_null = T.check_err ~msg:"unwrap null" (Ffi_bridge.unwrap_created ~operation:"t" (0, None)) in
  let* () =
    T.check_true ~msg:"null kind"
      (Error.equal_kind e_null.kind (Error.Null_pointer { parameter = "t" }))
  in
  let* _ = T.check_err ~msg:"unwrap rc" (Ffi_bridge.unwrap_created ~operation:"t" (-1, None)) in
  let* () =
    T.check_ok ~msg:"crlf ok"
      (Ffi_bridge.ensure_no_crlf_nul ~field:"f" ~operation:"op" "abc")
  in
  let* _ =
    T.check_err ~msg:"nul"
      (Ffi_bridge.ensure_no_crlf_nul ~field:"f" ~operation:"op" "a\x00b")
  in
  let* _ =
    T.check_err ~msg:"cr"
      (Ffi_bridge.ensure_no_crlf_nul ~field:"f" ~operation:"op" "a\rb")
  in
  let* _ =
    T.check_err ~msg:"lf"
      (Ffi_bridge.ensure_no_crlf_nul ~field:"f" ~operation:"op" "a\nb")
  in
  let* () =
    T.check_ok ~msg:"no_nul ok"
      (Ffi_bridge.ensure_no_nul ~field:"f" ~operation:"op" "a\rb")
  in
  let* _ =
    T.check_err ~msg:"no_nul err"
      (Ffi_bridge.ensure_no_nul ~field:"f" ~operation:"op" "a\x00b")
  in
  let* () =
    T.check_ok ~msg:"cb rc ok"
      (Ffi_bridge.check_rc_with_cb_error ~operation:"op" 0 None)
  in
  let* _ =
    T.check_err ~msg:"cb rc err"
      (Ffi_bridge.check_rc_with_cb_error ~operation:"op" (-1) None)
  in
  let* _ =
    T.check_err ~msg:"cb pair err"
      (Ffi_bridge.check_rc_with_cb_error ~operation:"op" 0 (Some ("cb", "fail")))
  in
  let id_int : int Type.Id.t = Type.Id.make () in
  let id_str : string Type.Id.t = Type.Id.make () in
  let slot = Registry.alloc id_int 42 in
  let* found =
    T.check_ok ~msg:"reg find"
      (Registry.find ~resource:"R" ~operation:"op" id_int slot)
  in
  let* fv = T.check_some ~msg:"some 42" found in
  let* () = T.check_true ~msg:"fv=42" (Int.equal fv 42) in
  let* _ =
    T.check_err ~msg:"reg mismatch find"
      (Registry.find ~resource:"R" ~operation:"op" id_str slot)
  in
  let* _ =
    T.check_err ~msg:"reg mismatch replace"
      (Registry.replace ~resource:"R" ~operation:"op" id_str slot "bad")
  in
  let* () =
    T.check_ok ~msg:"reg replace ok"
      (Registry.replace ~resource:"R" ~operation:"op" id_int slot 99)
  in
  Registry.remove slot;
  let* gone =
    T.check_ok ~msg:"reg find none"
      (Registry.find ~resource:"R" ~operation:"op" id_int slot)
  in
  let* () = T.check_none ~msg:"is none" gone in
  let* _ =
    T.check_err ~msg:"reg replace missing"
      (Registry.replace ~resource:"R" ~operation:"op" id_int slot 100)
  in
  let* h = Headers.create () in
  let ptr_open = Ffi_bridge.box_ptr h in
  let dom_owner = Ffi_bridge.box_owner_domain h in
  let* () =
    T.check_true ~msg:"box ptr/dom"
      ((not (Nativeint.equal ptr_open 0n))
      && Int.equal dom_owner (Ffi_bridge.current_domain_id ()))
  in
  let cross_res =
    Domain.join
      (Domain.spawn (fun () ->
           Ffi_bridge.ensure_domain_open ~resource:"Headers" ~operation:"cross" h))
  in
  let* _ = T.check_err ~msg:"domain violation" cross_res in
  let* () = Headers.close h in
  let* _ =
    T.check_err ~msg:"domain closed"
      (Ffi_bridge.ensure_domain_open ~resource:"Headers" ~operation:"closed" h)
  in
  Ok ()

(** Tests {!Headers}, {!Cookie_jar}, {!Multipart}, and {!Cancel_token}.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_collections_and_tokens () =
  let* k_ct = Types.Header_name.of_string "Content-Type" in
  let* k_accept = Types.Header_name.of_string "Accept" in
  let* () =
    Headers.with_headers (fun h ->
        let* () = T.check_true ~msg:"open" (not (Headers.is_closed h)) in
        let* () = Headers.add k_ct "application/json" h in
        let* () = Headers.add_raw_checked "X-Extra" "1" h in
        let* _ = T.check_err ~msg:"bad raw" (Headers.add_raw_checked "Bad Key" "1" h) in
        let* _ = T.check_err ~msg:"crlf val" (Headers.add k_ct "a\r\nb" h) in
        let* v = Headers.get_required k_ct h in
        let* () = T.check_true ~msg:"ct match" (String.equal v "application/json") in
        let* _ = T.check_err ~msg:"missing req" (Headers.get_required k_accept h) in
        let* n = Headers.count h in
        let* () = T.check_true ~msg:"count=2" (n = 2) in
        let* item0 = Headers.nth 0 h in
        let* _ = T.check_some ~msg:"nth 0" item0 in
        let* item9 = Headers.nth 9 h in
        let* () = T.check_none ~msg:"nth 9" item9 in
        let seen = ref 0 in
        let* () = Headers.iter (fun _ -> incr seen; Ok ()) h in
        let* sum_len =
          Headers.fold (fun acc (k, v) -> Ok (acc + String.length k + String.length v)) 0 h
        in
        let* () = T.check_true ~msg:"iter/fold" (!seen = 2 && sum_len > 0) in
        let* () = Headers.remove k_ct h in
        let* _ = T.check_err ~msg:"remove missing" (Headers.remove k_ct h) in
        Ok ())
  in
  let* h_list = Headers.of_list [ ("X-A", "1"); ("X-B", "2") ] in
  let* () = Headers.close h_list in
  let* () = T.check_true ~msg:"closed" (Headers.is_closed h_list) in
  let* _ = T.check_err ~msg:"closed add" (Headers.add k_ct "x" h_list) in
  let* _ = T.check_err ~msg:"closed get" (Headers.get k_ct h_list) in
  let* _ = T.check_err ~msg:"closed rem" (Headers.remove k_ct h_list) in
  let* _ = T.check_err ~msg:"closed cnt" (Headers.count h_list) in
  let* _ = T.check_err ~msg:"closed nth" (Headers.nth 0 h_list) in
  let* _ = T.check_err ~msg:"closed iter" (Headers.iter (fun _ -> Ok ()) h_list) in
  let* _ = T.check_err ~msg:"closed fold" (Headers.fold (fun a _ -> Ok a) 0 h_list) in
  let* _ = T.check_err ~msg:"of_list bad" (Headers.of_list [ ("X-Ok", "1"); ("Bad Key", "2") ]) in
  let base_ck : Cookie_jar.Cookie.t =
    {
      name = "n";
      value = "v";
      domain = Some "example.com";
      path = Some "/";
      same_site = Some "Lax";
      expires = 100L;
      secure = true;
      http_only = true;
    }
  in
  let ck_variants =
    [
      { base_ck with name = "n2" };
      { base_ck with value = "v2" };
      { base_ck with domain = None };
      { base_ck with path = None };
      { base_ck with same_site = None };
      { base_ck with expires = 200L };
      { base_ck with secure = false };
      { base_ck with http_only = false };
    ]
  in
  let* () =
    T.check_true ~msg:"ck eq self"
      (Cookie_jar.Cookie.equal base_ck base_ck
      && String.length (Format.asprintf "%a" Cookie_jar.Cookie.pp base_ck) > 0)
  in
  let* () =
    iter_list
      (fun v -> T.check_true ~msg:"ck neq" (not (Cookie_jar.Cookie.equal base_ck v)))
      ck_variants
  in
  let* jar_closed = Cookie_jar.create () in
  let* () =
    Cookie_jar.with_jar (fun jar ->
        let* () = T.check_true ~msg:"jar open" (not (Cookie_jar.is_closed jar)) in
        let* _ = T.check_err ~msg:"empty ck name" (Cookie_jar.set "" "v" jar) in
        let* _ = T.check_err ~msg:"crlf ck name" (Cookie_jar.set "a\rb" "v" jar) in
        let* _ = T.check_err ~msg:"crlf ck val" (Cookie_jar.set "a" "v\nb" jar) in
        let* () = Cookie_jar.set "sid" "123" jar in
        let* got = Cookie_jar.get "sid" jar in
        let* gv = T.check_some ~msg:"sid" got in
        let* () = T.check_true ~msg:"sid=123" (String.equal gv "123") in
        let* miss = Cookie_jar.get "missing" jar in
        let* () = T.check_none ~msg:"missing" miss in
        let* _ = T.check_err ~msg:"get nul" (Cookie_jar.get "a\x00b" jar) in
        let* _ =
          T.check_err ~msg:"parse crlf"
            (Cookie_jar.parse_set_cookie "k=v\r\n" jar)
        in
        let* () =
          Cookie_jar.parse_set_cookie
            "tok=abc; Domain=example.com; Path=/api; SameSite=Strict; Max-Age=3600; Secure; HttpOnly"
            jar
        in
        let* h_all = Cookie_jar.build_header jar in
        let* _ = T.check_some ~msg:"hdr all" h_all in
        let* h_url = Cookie_jar.build_header ~request_url:"https://example.com/api/v1" jar in
        let* _ = T.check_some ~msg:"hdr url" h_url in
        let* _ =
          T.check_err ~msg:"hdr nul"
            (Cookie_jar.build_header ~request_url:"https://ex.com/\x00" jar)
        in
        let* cks = Cookie_jar.cookies jar in
        let* _ = Cookie_jar.to_raw_box jar in
        T.check_true ~msg:"cookies=2" (List.length cks = 2))
  in
  let* () = Cookie_jar.close jar_closed in
  let* () = T.check_true ~msg:"jar closed" (Cookie_jar.is_closed jar_closed) in
  let* _ = T.check_err ~msg:"closed set" (Cookie_jar.set "a" "b" jar_closed) in
  let* _ = T.check_err ~msg:"closed get" (Cookie_jar.get "a" jar_closed) in
  let* _ = T.check_err ~msg:"closed parse" (Cookie_jar.parse_set_cookie "a=b" jar_closed) in
  let* _ = T.check_err ~msg:"closed build" (Cookie_jar.build_header jar_closed) in
  let* _ = T.check_err ~msg:"closed count" (Cookie_jar.count jar_closed) in
  let* _ = T.check_err ~msg:"closed cookies" (Cookie_jar.cookies jar_closed) in
  let* _ = T.check_err ~msg:"closed raw" (Cookie_jar.to_raw_box jar_closed) in
  let* parts_c = Multipart.Parts.create () in
  let* () =
    Multipart.Parts.with_parts (fun p ->
        let* () = T.check_true ~msg:"parts open" (not (Multipart.Parts.is_closed p)) in
        let* n = Multipart.Parts.count p in
        T.check_true ~msg:"parts=0" (n = 0))
  in
  let* () = Multipart.Parts.close parts_c in
  let* () = T.check_true ~msg:"parts closed" (Multipart.Parts.is_closed parts_c) in
  let* _ = T.check_err ~msg:"parts cnt closed" (Multipart.Parts.count parts_c) in
  let* tok_c = Cancel_token.create () in
  let* () =
    Cancel_token.with_token (fun tok ->
        let* () =
          T.check_true ~msg:"tok init"
            ((not (Cancel_token.is_closed tok)) && not (Cancel_token.is_canceled tok))
        in
        let* () = Cancel_token.cancel tok in
        let* () = T.check_true ~msg:"tok canceled" (Cancel_token.is_canceled tok) in
        let* () = Cancel_token.reset tok in
        let* _ = Cancel_token.to_raw_box tok in
        T.check_true ~msg:"tok reset" (not (Cancel_token.is_canceled tok)))
  in
  let* () = Cancel_token.close tok_c in
  let* () =
    T.check_true ~msg:"tok closed"
      (Cancel_token.is_closed tok_c && not (Cancel_token.is_canceled tok_c))
  in
  let* _ = T.check_err ~msg:"cancel closed" (Cancel_token.cancel tok_c) in
  let* _ = T.check_err ~msg:"reset closed" (Cancel_token.reset tok_c) in
  let* _ = T.check_err ~msg:"raw closed" (Cancel_token.to_raw_box tok_c) in
  Ok ()

(** Tests {!Config}, {!Request}, {!Response}, {!Future}, {!Multi}, {!Auth},
    {!Oauth2}, {!Log}, {!Test_support}, and {!Loopback_server} edge cases.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_config_request_response_oauth () =
  let t10 = Types.Timeout_ms.seconds_3 in
  let s0 =
    Config.default
    |> Config.with_timeouts t10
    |> Config.with_timeouts ~connect:t10 ~read:t10 ~write:t10 t10
    |> Config.with_tls
    |> Config.with_tls ~verify_peer:false ~verify_host:false ~ca_path:"/tmp/ca.pem"
         ~ca_buffer:(Payload.of_string "PEM") ~client_cert_path:"/tmp/c.pem"
         ~client_key_path:"/tmp/k.pem" ~cert_pin_sha256:"sha256//pin"
         ~tls_versions:Types.Tls_version.Set.modern
    |> Config.with_retries ~count:2 ~policy:Types.Retry_policy.Exponential
    |> Config.with_modality Types.Modality.Async
    |> Config.with_modality ~min_threads:2 ~max_threads:6 Types.Modality.Thread_pool
  in
  let s_proxy =
    {
      s0 with
      proxy_url = Some "http://127.0.0.1:8080";
      proxy_username = Some "u";
      proxy_password = Some "p";
    }
  in
  let* () =
    Cookie_jar.with_jar (fun jar ->
        Config.with_config { s_proxy with cookie_jar = Some jar } (fun cfg ->
            let* () = T.check_true ~msg:"cfg open" (not (Config.is_closed cfg)) in
            let* _ = Config.to_raw_box cfg in
            let* rt = Config.to_spec cfg in
            T.check_true ~msg:"roundtrip"
              (rt.retry_count = 2
              && Payload.equal rt.ca_buffer (Payload.of_string "PEM"))))
  in
  let* () =
    Config.with_config { Config.default with min_threads = 5; max_threads = 0 }
      (fun _cfg -> Ok ())
  in
  let bad_specs =
    [
      { Config.default with retry_count = -1 };
      { Config.default with min_threads = -1 };
      { Config.default with max_threads = -1 };
      { Config.default with max_idle_conns = -1 };
      { Config.default with min_threads = 5; max_threads = 2 };
      { Config.default with user_agent = Some "a\x00b" };
      { Config.default with proxy_url = Some "a\x00b" };
      { Config.default with proxy_username = Some "a\x00b" };
      { Config.default with proxy_password = Some "a\x00b" };
      { Config.default with ca_path = Some "a\x00b" };
      { Config.default with client_cert_path = Some "a\x00b" };
      { Config.default with client_key_path = Some "a\x00b" };
      { Config.default with cert_pin_sha256 = Some "a\x00b" };
    ]
  in
  let* () =
    iter_list
      (fun bs ->
        let* _ = T.check_err ~msg:"bad spec" (Config.of_spec bs) in
        Ok ())
      bad_specs
  in
  let* closed_jar = Cookie_jar.create () in
  let* () = Cookie_jar.close closed_jar in
  let* _ =
    T.check_err ~msg:"closed jar spec"
      (Config.of_spec { Config.default with cookie_jar = Some closed_jar })
  in
  let* cfg_c = Config.of_spec Config.default in
  let* () = Config.close cfg_c in
  let* () = T.check_true ~msg:"cfg closed" (Config.is_closed cfg_c) in
  let* _ = T.check_err ~msg:"to_spec closed" (Config.to_spec cfg_c) in
  let* _ = T.check_err ~msg:"to_raw closed" (Config.to_raw_box cfg_c) in
  let* h_x = Types.Header_name.of_string "X-Test" in
  let* _ = T.check_err ~msg:"req empty url" (Request.create "") in
  let* _ = T.check_err ~msg:"req crlf url" (Request.create "http://ex.com/\r\n") in
  let* _ =
    T.check_err ~msg:"req bad hdr"
      (Request.create ~headers:[ (h_x, "bad\r\n") ] "http://example.com")
  in
  let* bs_body =
    Payload.of_bytes ~offset:0 ~length:3 (Bytes.of_string "abc")
  in
  let* ba_body =
    Payload.of_bigstring ~offset:0 ~length:3
      (Payload.Bigstring.of_string "xyz")
  in
  let* () =
    Request.with_request ~method_:Types.Method.Post
      ~headers:[ (h_x, "v1") ] ~body:(Payload.of_string "init")
      "http://example.com/a"
      (fun req ->
        let* () = T.check_true ~msg:"req open" (not (Request.is_closed req)) in
        let* u = Request.url req in
        let* () = T.check_true ~msg:"url" (u = Some "http://example.com/a") in
        let* m = Request.method_ req in
        let* () = T.check_true ~msg:"meth" (Types.Method.equal m Types.Method.Post) in
        let* () = Request.add_header_raw "X-Raw" "v2" req in
        let* _ = T.check_err ~msg:"bad raw key" (Request.add_header_raw "Bad Key" "v" req) in
        let* hv = Request.header h_x req in
        let* () = T.check_true ~msg:"hv" (hv = Some "v1") in
        let* all_h = Request.headers req in
        let* () = T.check_true ~msg:"2 hdrs" (List.length all_h = 2) in
        let* () = Request.set_body Payload.empty req in
        let* () = Request.set_body bs_body req in
        let* () = Request.set_body ba_body req in
        let* blen = Request.body_length req in
        let* () = T.check_true ~msg:"blen=3" (blen = 3) in
        let* () = Request.add_text_part ~content_type:"text/plain" ~name:"f1" "val1" req in
        let* () =
          Request.add_file_part ~content_type:"application/octet-stream"
            ~name:"f2" ~filename:"a.bin" (Payload.of_string "bin") req
        in
        let* () =
          Request.add_part
            {
              Multipart.Part_spec.name = "f3";
              filename = None;
              content_type = None;
              headers = [ (h_x, "pv") ];
              data = Payload.of_string "v3";
            }
            req
        in
        let* () = Request.add_part_header_last h_x "pv2" req in
        let* _ =
          T.check_err ~msg:"part hdr crlf"
            (Request.add_part_header_last h_x "bad\r\n" req)
        in
        let* _ =
          T.check_err ~msg:"part empty name"
            (Request.add_part (Multipart.Part_spec.text ~name:"" "x") req)
        in
        let* _ =
          T.check_err ~msg:"part crlf name"
            (Request.add_part (Multipart.Part_spec.text ~name:"a\rb" "x") req)
        in
        let* _ =
          T.check_err ~msg:"part crlf fn"
            (Request.add_file_part ~name:"f" ~filename:"a\nb" Payload.empty req)
        in
        let* _ =
          T.check_err ~msg:"part crlf ct"
            (Request.add_text_part ~content_type:"a\rb" ~name:"f" "x" req)
        in
        let* _ =
          T.check_err ~msg:"part spec hdr crlf"
            (Request.add_part
               (Multipart.Part_spec.text ~headers:[ (h_x, "a\nb") ] ~name:"f" "x")
               req)
        in
        let* pc = Request.parts_count req in
        let* () = T.check_true ~msg:"pc=4" (pc = 4) in
        let* () = Request.set_body Payload.empty req in
        let* () = Request.flatten_parts req in
        let* () = Request.set_on_chunk None req in
        let* _ =
          T.check_err ~msg:"neg expected_body_len"
            (Request.set_read_chunk ~expected_body_len:(-1) None req)
        in
        let* () = Request.set_read_chunk None req in
        let* () = Request.set_on_progress None req in
        let* () =
          Cancel_token.with_token (fun tok ->
              let* () = Request.set_cancel_token (Some tok) req in
              Request.set_cancel_token None req)
        in
        let* closed_tok = Cancel_token.create () in
        let* () = Cancel_token.close closed_tok in
        let* _ =
          T.check_err ~msg:"closed tok attach"
            (Request.set_cancel_token (Some closed_tok) req)
        in
        let* () = Auth.set_bearer "tok123" req in
        let* _ = T.check_err ~msg:"bearer empty" (Auth.set_bearer "" req) in
        let* _ = T.check_err ~msg:"bearer crlf" (Auth.set_bearer "a\nb" req) in
        let* () = Auth.set_basic_encoded "dXNlcjpwYXNz" req in
        let* _ = T.check_err ~msg:"basic empty" (Auth.set_basic_encoded "" req) in
        let* _ = T.check_err ~msg:"basic crlf" (Auth.set_basic_encoded "a\rb" req) in
        let* () = Auth.set_basic_credentials ~username:"alice" ~password:"secret" req in
        let* _ =
          T.check_err ~msg:"basic colon"
            (Auth.set_basic_credentials ~username:"al:ice" ~password:"s" req)
        in
        let* _ =
          T.check_err ~msg:"basic crlf u"
            (Auth.set_basic_credentials ~username:"al\rice" ~password:"s" req)
        in
        let* _ =
          T.check_err ~msg:"basic crlf p"
            (Auth.set_basic_credentials ~username:"alice" ~password:"s\np" req)
        in
        let* () =
          Oauth2.init_password_grant
            {
              token_endpoint = "https://ex.com/token";
              username = "u";
              password = "p";
              client_id = Some "cid";
              client_secret = Some "sec";
              scope = Some "read";
            }
            req
        in
        let* () =
          Oauth2.init_refresh_token_grant
            {
              token_endpoint = "https://ex.com/token";
              refresh_token = "rt";
              client_id = None;
              client_secret = None;
              scope = None;
            }
            req
        in
        let* () =
          Oauth2.init_authorization_code_grant
            {
              token_endpoint = "https://ex.com/token";
              code = "c";
              redirect_uri = Some "http://127.0.0.1/cb";
              client_id = Some "cid";
              client_secret = None;
              code_verifier = Some "ver";
            }
            req
        in
        let* () =
          Oauth2.init_client_credentials_grant
            {
              token_endpoint = "https://ex.com/token";
              client_id = Some "cid";
              client_secret = Some "sec";
              scope = Some "api";
            }
            req
        in
        let* () =
          Oauth2.init_jwt_bearer_grant
            {
              token_endpoint = "https://ex.com/token";
              assertion = "jwt.tok.sig";
              scope = None;
            }
            req
        in
        let* () =
          Oauth2.init_device_authorization
            {
              device_endpoint = "https://ex.com/device";
              client_id = "cid";
              scope = Some "dev";
            }
            req
        in
        let* () =
          Oauth2.init_device_access_token
            {
              token_endpoint = "https://ex.com/token";
              client_id = "cid";
              device_code = "dc";
            }
            req
        in
        let* () =
          Oauth2.init_token_revocation
            {
              endpoint = "https://ex.com/revoke";
              token = "t";
              token_type_hint = Some "access_token";
              client_id = Some "cid";
              client_secret = Some "sec";
            }
            req
        in
        let* () =
          Oauth2.init_token_introspection
            {
              endpoint = "https://ex.com/introspect";
              token = "t";
              token_type_hint = None;
              client_id = None;
              client_secret = None;
            }
            req
        in
        let* _ =
          T.check_err ~msg:"oauth empty req"
            (Oauth2.init_jwt_bearer_grant
               { token_endpoint = ""; assertion = "a"; scope = None }
               req)
        in
        let* _ =
          T.check_err ~msg:"oauth nul opt"
            (Oauth2.init_jwt_bearer_grant
               { token_endpoint = "https://ex.com"; assertion = "a"; scope = Some "a\x00b" }
               req)
        in
        Ok ())
  in
  let* req_c = Request.create "http://example.com" in
  let* () = Request.close req_c in
  let* () = T.check_true ~msg:"req closed" (Request.is_closed req_c) in
  let* _ = T.check_err ~msg:"set_url c" (Request.set_url "http://a" req_c) in
  let* _ = T.check_err ~msg:"url c" (Request.url req_c) in
  let* _ = T.check_err ~msg:"set_method c" (Request.set_method Types.Method.Get req_c) in
  let* _ = T.check_err ~msg:"method c" (Request.method_ req_c) in
  let* _ = T.check_err ~msg:"add_hdr c" (Request.add_header h_x "v" req_c) in
  let* _ = T.check_err ~msg:"hdr c" (Request.header h_x req_c) in
  let* _ = T.check_err ~msg:"hdrs c" (Request.headers req_c) in
  let* _ = T.check_err ~msg:"set_body c" (Request.set_body Payload.empty req_c) in
  let* _ = T.check_err ~msg:"body_len c" (Request.body_length req_c) in
  let* _ = T.check_err ~msg:"add_part c" (Request.add_text_part ~name:"a" "b" req_c) in
  let* _ = T.check_err ~msg:"part_hdr c" (Request.add_part_header_last h_x "v" req_c) in
  let* _ = T.check_err ~msg:"flatten c" (Request.flatten_parts req_c) in
  let* _ = T.check_err ~msg:"parts_cnt c" (Request.parts_count req_c) in
  let* _ = T.check_err ~msg:"on_chunk c" (Request.set_on_chunk None req_c) in
  let* _ = T.check_err ~msg:"read_chunk c" (Request.set_read_chunk None req_c) in
  let* _ = T.check_err ~msg:"on_prog c" (Request.set_on_progress None req_c) in
  let* _ = T.check_err ~msg:"cancel c" (Request.set_cancel_token None req_c) in
  let* _ = T.check_err ~msg:"to_raw c" (Request.to_raw_box req_c) in
  let* built_url =
    Oauth2.build_authorization_url
      {
        auth_endpoint = "https://ex.com/authorize";
        client_id = "cid";
        response_type = "code";
        redirect_uri = Some "http://127.0.0.1:8080/cb";
        scope = Some "openid profile";
        state = Some "xyz";
        code_challenge = Some "chal";
        code_challenge_method = Some "S256";
      }
  in
  let* () = T.check_true ~msg:"auth url" (String.includes ~affix:"code_challenge=chal" built_url) in
  let* _ =
    T.check_err ~msg:"intercept port 0"
      (Oauth2.localhost_intercept Types.Port.ephemeral)
  in
  let* p_valid = Types.Port.of_int 8123 in
  let* _ =
    T.check_err ~msg:"intercept nul html"
      (Oauth2.localhost_intercept ~html_response:"bad\x00html" p_valid)
  in
  let* res = Response.create () in
  let tmp_file = Filename.temp_file "ocah_resp_" ".bin" in
  let* () =
    Response.with_response res (fun r ->
        let* () = T.check_true ~msg:"res open" (not (Response.is_closed r)) in
        let* code = Response.status_int r in
        let* () = T.check_true ~msg:"init status=0" (code = 0) in
        let* _ = T.check_err ~msg:"status 0 invalid" (Response.status r) in
        let* h_none = Response.header h_x r in
        let* () = T.check_none ~msg:"no hdr" h_none in
        let* hl = Response.headers_list r in
        let* bl = Response.body_length r in
        let* bs = Response.body_string r in
        let* bb = Response.body_bytes r in
        let* bba = Response.body_bigstring r in
        let* _ = Response.to_raw_box r in
        let* () =
          T.check_true ~msg:"empty body"
            (hl = [] && bl = 0 && bs = "" && Bytes.length bb = 0
            && Payload.Bigstring.length bba = 0)
        in
        let* _ = T.check_err ~msg:"save empty" (Response.save_to_file "" r) in
        let* _ = T.check_err ~msg:"save nul" (Response.save_to_file "a\x00b" r) in
        Response.save_to_file tmp_file r)
  in
  if Sys.file_exists tmp_file then Sys.remove tmp_file;
  let* () = T.check_true ~msg:"res closed" (Response.is_closed res) in
  let* _ = T.check_err ~msg:"res status c" (Response.status_int res) in
  let* _ = T.check_err ~msg:"res hdr c" (Response.header h_x res) in
  let* _ = T.check_err ~msg:"res hl c" (Response.headers_list res) in
  let* _ = T.check_err ~msg:"res bl c" (Response.body_length res) in
  let* _ = T.check_err ~msg:"res bs c" (Response.body_string res) in
  let* _ = T.check_err ~msg:"res bba c" (Response.body_bigstring res) in
  let* _ = T.check_err ~msg:"res save c" (Response.save_to_file "/tmp/x" res) in
  let* _ = T.check_err ~msg:"res raw c" (Response.to_raw_box res) in
  let* fut = Future.create () in
  let* () =
    Future.with_future fut (fun f ->
        let* () = T.check_true ~msg:"fut open" (not (Future.is_closed f)) in
        let* rdy0 = Future.is_ready f in
        let* () = T.check_true ~msg:"not ready" (not rdy0) in
        let* p0 = Future.poll f in
        let* () = T.check_true ~msg:"pending" (p0 = `Pending) in
        let* () = Future.cancel f in
        let* _ = T.check_err ~msg:"poll canceled" (Future.poll f) in
        let* _ = T.check_err ~msg:"await canceled" (Future.await f) in
        Ok ())
  in
  let* () = T.check_true ~msg:"fut closed" (Future.is_closed fut) in
  let* _ = T.check_err ~msg:"fut ready c" (Future.is_ready fut) in
  let* _ = T.check_err ~msg:"fut await c" (Future.await fut) in
  let* _ = T.check_err ~msg:"fut cancel c" (Future.cancel fut) in
  let* multi_c = Multi.create () in
  let* () =
    Multi.with_multi (fun m ->
        let* () = T.check_true ~msg:"multi open" (not (Multi.is_closed m)) in
        Request.with_request "http://example.com" (fun rq ->
            let* () = Multi.add rq m in
            let* cnt = Multi.count m in
            T.check_true ~msg:"multi cnt=1" (cnt = 1)))
  in
  let* () = Multi.close multi_c in
  let* () = T.check_true ~msg:"multi closed" (Multi.is_closed multi_c) in
  let* _ = T.check_err ~msg:"multi add c" (Multi.add req_c multi_c) in
  let* _ = T.check_err ~msg:"multi cnt c" (Multi.count multi_c) in
  Log.debug "core_log_ok";
  Log.debugf "core_log_%d_%s" 42 "fmt";
  let* _ = T.check_err ~msg:"ts check_true" (T.check_true ~msg:"f" false) in
  let* _ =
    T.check_err ~msg:"ts check_eq"
      (T.check_eq ~msg:"neq" ~eq:Int.equal ~pp:Format.pp_print_int ~expected:1 ~actual:2)
  in
  let* () =
    T.check_eq ~msg:"eq" ~eq:Int.equal ~pp:Format.pp_print_int ~expected:2 ~actual:2
  in
  let* _ = T.check_err ~msg:"ts check_ok" (T.check_ok ~msg:"e" (Error (Error.make ~operation:"t" Error.Io))) in
  let* _ = T.check_err ~msg:"ts check_err" (T.check_err ~msg:"o" (Ok 1)) in
  let* _ = T.check_err ~msg:"ts check_some" (T.check_some ~msg:"n" None) in
  let* _ = T.check_err ~msg:"ts check_none" (T.check_none ~msg:"s" (Some 1)) in
  let* srv = Loopback_server.start () in
  let _p = Loopback_server.port srv in
  Loopback_server.reset_flaky srv;
  Loopback_server.stop srv;
  Loopback_server.reset_flaky srv;
  Loopback_server.stop srv;
  Ok ()

(** Suite entrypoint executing all core SDK unit test cases. *)
let () =
  T.run_suite "core"
    [
      T.test "error_algebra" test_error;
      T.test "result_syntax" test_result_syntax;
      T.test "validated_types" test_types;
      T.test "payload_and_bigstring" test_payload;
      T.test "ffi_bridge_and_registry" test_ffi_bridge_and_registry;
      T.test "collections_and_tokens" test_collections_and_tokens;
      T.test "config_request_response_oauth" test_config_request_response_oauth;
    ]
