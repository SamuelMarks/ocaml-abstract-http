(** Exhaustive unit tests for [Check_coverage], [Check_doc_coverage],
    [Check_lint], and [Update_shields] in `cah_tools`. *)

open Cah_tools
open Ocaml_abstract_http.Result_syntax

(** Alias for {!Test_support}. *)
module T = Test_support

(** Creates a fresh temporary directory under `Filename.get_temp_dir_name ()`.
    @param prefix Directory name prefix.
    @return Absolute path of created directory. *)
let make_temp_dir prefix =
  let base =
    Filename.concat (Filename.get_temp_dir_name ())
      (Printf.sprintf "%s_%d_%d" prefix (Unix.getpid ()) (Random.int 1_000_000))
  in
  Unix.mkdir base 0o755;
  base

(** Writes `content` to `path` in binary mode.
    @param path File path.
    @param content File text.
    @return [()]. *)
let write_text path content =
  let oc = open_out_bin path in
  output_string oc content;
  close_out oc

(** Recursively removes a temporary directory tree.
    @param path Root directory or file path.
    @return [()]. *)
let rec rm_rf path =
  if Sys.file_exists path then
    if Sys.is_directory path then (
      Array.iter (fun e -> rm_rf (Filename.concat path e)) (Sys.readdir path);
      Unix.rmdir path)
    else Sys.remove path

(** Runs `fn dir` with `Sys.chdir dir` and restores the original CWD afterwards.
    @param prefix Temp directory prefix.
    @param fn Test callback receiving the temporary root path.
    @return Result of `fn`. *)
let with_temp_cwd prefix fn =
  let orig = Sys.getcwd () in
  let dir = make_temp_dir prefix in
  let res =
    try fn dir
    with exn ->
      Sys.chdir orig;
      rm_rf dir;
      raise exn
  in
  Sys.chdir orig;
  rm_rf dir;
  res

(** Tests every branch of {!Check_doc_coverage} (lexer, parser, classes,
    signatures, records, variants, CLI stats, and IO errors).
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_check_doc_coverage () =
  let rich_valid_ml =
    "(** Rich\tmodule\r\ndoc. *)\n\
     (** Open doc. *)\n\
     open Stdlib;;\n\
     (** Include doc. *)\n\
     include List;;\n\
     ;;\n\
     (**) (* regular (* nested \"str\\n\\\"x\" {q|in\ncmt|q} {notq} *) comment *)\n\
     [@@@ocaml.text \"attr\"]\n\
     (** Exn doc. *)\n\
     exception Boom of int\n\
     (** Top ext.\n\
         @param x In.\n\
         @return Out. *)\n\
     external top_ext : (int -> int) -> int = \"stub\"\n\
     (** Rec type A. *)\n\
     type 'a rec_a = {\n\
       mutable f1 : 'a; (** Trailing field doc. *)\n\
       f_wrap : int;\n      (** Wrapped trailing field doc. *)\n\
       (** Leading field doc. *)\n\
       f2 : char;\n\
     }\n\
     (** Rec type B. *)\n\
     and rec_b = private\n\
       (** Ctor A. *)\n\
       | CtorA of {\n\
           inline_f : int; (** Inline doc. *)\n\
         }\n\
       | CtorB (** Trailing ctor doc. *)\n\
     (** Poly type. *)\n\
     type poly = [\n\
       (** Tag A. *)\n\
       | `TagA\n\
       | `TagB of int (** Tag B. *)\n\
     ]\n\
     (** Empty list alias. *)\n\
     type list_alias = [ ]\n\
     (** Obj alias. *)\n\
     type obj_alias = < m : int >;;\n\
     (** Mod alias. *)\n\
     type mod_alias = String.t\n\
     (** Bare sum. *)\n\
     type bare_sum = Bare1 (** Bare1 doc. *)\n\
     (** Ext type. *)\n\
     type ext = ..;;\n\
     (** Ext += ctor. *)\n\
     type ext +=\n\
       | ExtA (** ExtA doc. *)\n\
     (** Nested module. *)\n\
     module M : sig\n\
       (** Sig type. *)\n\
       type t\n\
       (** Poly val.\n\
           @param x Arg.\n\
           @return Out. *)\n\
       val poly_fn : 'a. 'a -> 'a\n\
       (** Locally abstract val.\n\
           @param label Arg.\n\
           @param opt Opt.\n\
           @return Out. *)\n\
       val loc_fn : type a. label:a -> ?opt:int -> a\n\
       (** Const val. *)\n\
       val zero : int\n\
       (** Op val.\n\
           @param a Left.\n\
           @return Out. *)\n\
       val ( |?> ) : int -> int\n\
       (** Bind op val.\t\r\n\
           @param a Left.\n\
           @return Out. *)\n\
       val ( let* ) : int -> int\n\
       (** Ext prim.\n\
           @param x In.\n\
           @return Out. *)\n\
       external ext_fn : int -> int = \"stub\"\n\
     end = struct\n\
       (** Impl type. *)\n\
       type t = int\n\
       (** Poly fn.\n\
           @param x Arg.\n\
           @return Out. *)\n\
       let poly_fn x = x\n\
       (** Loc fn.\n\
           @param label Arg.\n\
           @param opt Opt.\n\
           @return Out. *)\n\
       let loc_fn ~label ?(opt = 0) = ignore opt; label\n\
       (** Zero. *)\n\
       let zero = 0\n\
       (** Op impl.\n\
           @param a Left.\n\
           @return Out. *)\n\
       let ( |?> ) a = a\n\
       (** Bind op impl.\n\
           @param a Left.\n\
           @return Out. *)\n\
       let ( let* ) a = a\n\
       (** Ext.\n\
           @param x In.\n\
           @return Out. *)\n\
       external ext_fn : int -> int = \"stub\"\n\
     end\n\
     (** Class type doc. *)\n\
     class type ct = object\n\
       (** Method m.\n\
           @return Int. *)\n\
       method m : int\n\
     end\n\
     (** Virtual class.\n\
         @param init_x Init.\n\
         @param unit Unit. *)\n\
     class virtual ['a] base_cls (init_x : int) () = object\n\
       (** Mutable val. *)\n\
       val mutable v = init_x\n\
       (** Init block. *)\n\
       initializer v <- v + 1\n\
       (** Virtual method.\n\
           @param y Arg.\n\
           @return Out. *)\n\
       method virtual virt_m : int -> int\n\
       (** Private method.\n\
           @param unit Unit.\n\
           @return Int. *)\n\
       method private priv_m () = v\n\
     end\n\
     (** Concrete class. *)\n\
     class child_cls = object\n\
       (** Inherit base. *)\n\
       inherit [int] base_cls 0 ()\n\
       (** Plain val. *)\n\
       val tag = 'a'\n\
       (** Escaped char val. *)\n\
       val esc = '\\n'\n\
       (** Quoted str val. *)\n\
       val qs = {delim_a|hello\nworld|delim_a}\n\
       (** Impl virt.\n\
           @param y Arg.\n\
           @return Int. *)\n\
       method virt_m (y : int) : int = y + Char.code tag + Char.code esc + String.length qs\n\
     end\n\
     (** Mutually recursive fns.\n\
         @param M First-class module.\n\
         @param lp Labeled pat.\n\
         @param lv Labeled var.\n\
         @param x Labeled paren.\n\
         @param y Opt paren.\n\
         @param z Underscore param.\n\
         @param w Typed param.\n\
         @param _arg Tuple arg.\n\
         @param unit Unit.\n\
         @return Int. *)\n\
     let rec fn_a (type t) (module M : Set.S) ~lp:(a, b) ~lv:c ~(x : int) ?(y : int option) _z (w : int) (1, 2) () : int =\n\
       let open Int in\n\
       let ( let* ) o f = Option.bind o f in\n\
       let _ = (let* v = y in Some (add v (x + a + b + c + w))) in\n\
       fn_b 1\n\
     (** Second binding.\n\
         @param v Input.\n\
         @return Int. *)\n\
     and fn_b = fun (v : int) -> v + 1\n\
     (** Function-kw binding.\n\
         @param x Matched int.\n\
         @return Int. *)\n\
     let fn_match = function 0 -> 1 | n -> n\n\
     (** Operator binding.\n\
         @param a Left.\n\
         @param b Right.\n\
         @return Sum. *)\n\
     let ( |+> ) a b = a + b\n\
     (** Prime ident. *)\n\
     let x' = 1\n\
     (** Entrypoint. *)\n\
     let () = ignore (fn_match (x' |+> 2));;\n"
  in
  let vs_ok =
    Check_doc_coverage.check_source ~is_mli:false ~file:"rich.ml" rich_valid_ml
  in
  let* () = T.check_true ~msg:"rich_valid_ml 0 violations" (vs_ok = []) in
  let vs_empty =
    Check_doc_coverage.check_source ~is_mli:false ~file:"empty.ml" ""
  in
  let* () = T.check_true ~msg:"empty file violation" (List.length vs_empty = 1) in
  let undocumented_ml =
    "let x = 1\n\
     (**   *)\n\
     let empty_doc y = y\n\
     (** Bad callable. *)\n\
     let missing_tags ~lbl a = lbl + a\n\
     (** Bad function kw. *)\n\
     let bad_fn_kw = function 0 -> 0 | _ -> 1\n\
     exception UndocExn\n\
     module UndocMod = struct\n\
       type undoc_rec = {\n\
         uf : int;\n\
         (** Doc for ok1. *)\n\
         ok1 : int;\n\
         uf2 : int;\n\n\
         (** Doc for ok2. *)\n\
         ok2 : int;\n\
       }\n\
       type undoc_sum = U1 | U2 of { uif : int }\n\
     end\n\
     module type UndocSig = sig\n\
       val no_doc : int -> int\n\
       (**   *)\n\
       val empty_v : int -> int\n\
       (** No params in doc. *)\n\
       val too_few : int -> int\n\
       (** Both labels missing.\n\
           @param w1 Wrong 1.\n\
           @param w2 Wrong 2. *)\n\
       val missing_lbl : ~x:int -> ?y:int -> int\n\
     end\n\
     class undoc_cls p = object\n\
       inherit child_cls\n\
       val uv = p\n\
       initializer ignore uv\n\
       method um a = a\n\
       (**   *)\n\
       method empty_m a = a\n\
     end\n\
     (** Cls missing param. *)\n\
     class bad_param_cls p = object\n\
       (** Val. *)\n\
       val v = p\n\
     end\n\
     (* unterminated edge tokens: ' \"unterm *)\n"
  in
  let vs_bad =
    Check_doc_coverage.check_source ~is_mli:false ~file:"bad.ml" undocumented_ml
  in
  let* () = T.check_true ~msg:"many violations caught" (List.length vs_bad >= 12) in
  let _ =
    List.map
      (Check_doc_coverage.check_source ~is_mli:false ~file:"edge.ml")
      [
        "(** Edge. *)\t\r\x0c\n(** V. *)\nlet x = 1.5_0\n";
        "(** Doc\r\n *)\n(** Top. *)\nlet open Stdlib in ()\n;;\n(** D1. *) (* c *) [@attr [nested] (* c2 *) \"s\" \n]\nlet a = begin 1 end +\n(** mid *)\n(2)\n(** after *)\n(** eof *)\n";
        "(** Orphan. *) 42\n";
        "(** M. *)\n(** Op. *)\nlet x = ( let )\n";
        "(** Ops. *)\n(** F.\n @param a A.\n @return R. *)\nlet f ~a = (!a, a $ a, a % a, a & a, a * a, a + a, a - a, a / a, a < a, a > a, a @ a, a ^ a)\n";
        "(** M. *)\n(** S. *)\ntype s =\n| (** c1 *)\nA of { r : { a : int }; (** r *)\n}\n(** c2 *)\n| B\n";
        "(** M. *)\n(** S2. *)\ntype p_init = [ [@a] (** only *) | `P1 (** next_p *)\n| `P2 ]\n(** S3. *)\ntype s3 = C1\n(** next_u *)\n| C2\n";
        "(** M. *)\n(** T_of. *)\nlet q = '\n(** after_quote *)\ntype t_of = A of\n(** after_of *)\nint\n(** Open_in. *)\nlet open Stdlib in\n(** after_in *)\n()\n(** Bop. *)\nlet*\n(** after_bop *)\nx = 1\n";
        "(** M. *)\n(** Kw. *)\nlet kw = if true then\n(** th *)\n1 else\n(** el *)\ntry\n(** tr *)\nwhile false do\n(** do_d *)\n() done with\n(** wi *)\n_ when\n(** wh *)\ntrue -> fun\n(** fn *)\n_ -> function\n(** fc *)\n_ -> match\n(** ma *)\n1 with _ -> lazy\n(** lz *)\nassert\n(** as_d *)\ntrue\n";
        "(** M. *)\n(** Opts.\n @param lp A.\n @param op B.\n @param ov C.\n @param ol D.\n @return R. *)\nlet opts ~lp:((a)) ?op:((b)) ?ov:c ?ol = a + b + c + (match ol with None -> 0 | Some v -> v)\n";
        "let uncl ~a:( = 1";
        "let uncl2 (";
        "class";
        "class c = object (self) val x = 1 inherit b val = 1 method = self end";
        "(** M. *)\n(** K. *)\nlet k = let a =\n(** in_d *)\n1 in\n(** in2 *)\nif true then\n(** th *)\n1 else\n(** el *)\ntry\n(** tr *)\n(while false do\n(** do_d *)\n() done; match 1 with\n(** wi *)\n| x when\n(** wh *)\ntrue -> (fun _ ->\n(** fn *)\n(function _ ->\n(** fc *)\nassert\n(** as_d *)\n(lazy\n(** lz *)\ntrue != lazy false)) 1) 1) with _ -> 0\n";
        "(** M. *)\n(** L. *)\nlet l = [ 1 ]\n(** brk *)\nlet r = { contents = 1 }\n(** brc *)\nlet n = 1\n(** num *)\nlet c = 'a'\n(** chr *)\n";
        "exception";
        "module = struct begin end";
        "type = int and";
        "type ('a) t = { a : { b : int }";
        "type 'a u = [ `A of [ `B ]";
        "type (** d1 *) c1 = int and (** d2 *) c2 = int";
        "val";
        "(** V.\n @param a A.\n @return R. *)\nval v : (int -> int) -> (module Set.S) -> object end -> ?opt:int -> label:int -> int";
        "class = object val = 1 method = 1 end";
        "class virtual vc : object method m : (int -> int) method n end";
        "(**   *)\nclass empty_c = object (** d *) initializer (begin () end) end";
        "let = 1 and";
        "let (x) = (let y = 1 in begin y end) and z = fun ((a) : int)";
        "let u (~(a : int";
        "type u = A of { x : int";
        "\"esc\\\nline\"";
        "\"unterminated\\";
        "\"unterminated";
        "(***x";
        "(* *";
        "(* unterminated";
        "[@unterminated";
        "{";
        "{bad|";
        "{|unterminated\nquoted";
        "'";
        "'\\xunterminated";
      ]
  in
  with_temp_cwd "ocah_doc_cov" (fun dir ->
      Sys.chdir dir;
      Unix.mkdir "lib" 0o755;
      Unix.mkdir "lib/_build" 0o755;
      Unix.mkdir "lib/.hidden" 0o755;
      if not Sys.win32 then Unix.symlink "no_target" "lib/broken.ml";
      Unix.mkdir "lib_ctypes" 0o755;
      Unix.mkdir "tools" 0o755;
      Unix.mkdir "_build" 0o755;
      Unix.mkdir ".hidden" 0o755;
      write_text "lib/ignore.txt" "not ocaml";
      let rc_empty = Check_doc_coverage.run [] in
      let* () = T.check_true ~msg:"empty dirs pass" (rc_empty = 0) in
      write_text "lib/good.ml" "(** Good module. *)\n(** Val. *)\nlet v = 1\n";
      write_text "lib/good.mli" "(** Good sig. *)\n(** Val. *)\nval v : int\n";
      let rc_pass = Check_doc_coverage.run [] in
      let* () = T.check_true ~msg:"doc run pass" (rc_pass = 0) in
      let rc_single = Check_doc_coverage.run [ "lib/good.ml"; "lib/ignore.txt" ] in
      let* () = T.check_true ~msg:"doc single file" (rc_single = 0) in
      write_text "lib/unreadable.ml" "let u = 1\n";
      Unix.chmod "lib/unreadable.ml" 0o000;
      let rc_unr = Check_doc_coverage.run [ "lib/unreadable.ml" ] in
      Unix.chmod "lib/unreadable.ml" 0o644;
      Sys.remove "lib/unreadable.ml";
      let* () = T.check_true ~msg:"doc unreadable=2" (rc_unr = 2) in
      write_text "lib/bad.ml" "let undoc = 1\n";
      let rc_fail = Check_doc_coverage.run [ "lib" ] in
      let* () = T.check_true ~msg:"doc run fail=1" (rc_fail = 1) in
      let rc_miss = Check_doc_coverage.run [ "does_not_exist" ] in
      if not Sys.win32 then Unix.unlink "lib/broken.ml";
      T.check_true ~msg:"doc missing=2" (rc_miss = 2))

(** Tests every rule and branch of {!Check_lint}.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_check_lint () =
  let bad_lib_ml =
    "\t\r\x0c(* multi\nline *)\n"
    ^ "(* " ^ "BISECT-IGNORE" ^ " *)\n"
    ^ "[@" ^ "coverage off]\n"
    ^ "[@" ^ "warning \"-32\"]\n"
    ^ "external cast : 'a -> 'b = \"%" ^ "identity\"\n"
    ^ "let f_A0_' xs arr b s opt res =\n"
    ^ "  let _ = Obj" ^ ".magic 1 in\n"
    ^ "  let _ = Option" ^ ".get opt in\n"
    ^ "  let _ = Result" ^ ".get_ok res in\n"
    ^ "  let _ = Result" ^ ".get_error res in\n"
    ^ "  let _ = List" ^ ".hd xs in\n"
    ^ "  let _ = List" ^ ".tl xs in\n"
    ^ "  let _ = List" ^ ".nth xs 0 in\n"
    ^ "  let _ = List" ^ ".assoc 1 xs in\n"
    ^ "  let _ = Array" ^ ".unsafe_get arr 0 in\n"
    ^ "  let _ = Bytes" ^ ".unsafe_set b 0 'a' in\n"
    ^ "  let _ = String" ^ ".unsafe_get s 0 in\n"
    ^ "  let _ = Error.Invalid_argument in\n"
    ^ "  let _ = (invalid_arg, assert true, raise, raise_notrace, exit, Not_found, Failure \"x\", Invalid_argument \"y\") in\n"
    ^ "  let q = {q_a|hello\nworld|q_a} in\n"
    ^ "  let r = { not_quoted = 1 } in\n"
    ^ "  let ch = 'z' in\n"
    ^ "  let esc = \"a\\\n\n\\\"b\" in\n"
    ^ "  ignore (q, r, ch, esc);\n"
    ^ "  failwith \"boom\"\n"
  in
  let vs_ml =
    Check_lint.check_ocaml_source ~strict_lib_rules:true ~is_mli:false
      ~file:"lib/bad.ml" bad_lib_ml
  in
  let* () = T.check_true ~msg:"all ml lint rules triggered" (List.length vs_ml >= 15) in
  let vs_err_ml =
    Check_lint.check_ocaml_source ~strict_lib_rules:true ~is_mli:false
      ~file:"lib\\error.ml" "let k = Invalid_argument\n"
  in
  let* () = T.check_true ~msg:"error.ml Invalid_argument allowed" (vs_err_ml = []) in
  let bad_mli =
    "val a : (int, string) result\n\
     val b : (int, Foo.t) result\n\
     val c : (int, Foo.Bar.t) result\n\
     val d : (int, Error.t) result\n\
     val e : (int, Ocaml_abstract_http.Error.t) result\n"
  in
  let vs_mli =
    Check_lint.check_ocaml_source ~strict_lib_rules:true ~is_mli:true
      ~file:"lib/bad.mli" bad_mli
  in
  let* () = T.check_true ~msg:"3 bad result types" (List.length vs_mli = 3) in
  let vs_err_mli =
    Check_lint.check_ocaml_source ~strict_lib_rules:true ~is_mli:true
      ~file:"lib\\error.mli" "val check : int -> (unit, t) result\n"
  in
  let* () = T.check_true ~msg:"error.mli t allowed" (vs_err_mli = []) in
  let _ =
    List.map
      (Check_lint.check_ocaml_source ~strict_lib_rules:false ~is_mli:false
         ~file:"edge.ml")
      [
        "\"unterm\\";
        "\"unterm";
        "(* (* nested \"s\" *) unterm";
        "[@attr [nested] (* c *) \"s\" \n unterm";
        "{|unterm";
        "{bad";
        "{ab+";
      ]
  in
  with_temp_cwd "ocah_lint" (fun dir ->
      Sys.chdir dir;
      Unix.mkdir "lib" 0o755;
      Unix.mkdir "lib/_build" 0o755;
      if not Sys.win32 then Unix.symlink "no_target" "lib/broken.ml";
      Unix.mkdir "lib/.hidden" 0o755;
      Unix.mkdir "lib_ctypes" 0o755;
      Unix.mkdir "tools" 0o755;
      Unix.mkdir "test" 0o755;
      Unix.mkdir "_build" 0o755;
      write_text "lib/clean.ml" "let x = 1\n";
      write_text "lib/clean.mli" "val x : int\n";
      write_text "lib_ctypes/clean.ml" "let y = 2\n";
      write_text "tools/note.txt" "ignore";
      let rc0 = Check_lint.run [] in
      let* () = T.check_true ~msg:"lint clean=0" (rc0 = 0) in
      let rc_f =
        Check_lint.run
          [
            Filename.concat dir "lib/clean.ml";
            Filename.concat dir "lib_ctypes/clean.ml";
            "lib/clean.mli";
            "tools/note.txt";
          ]
      in
      let* () = T.check_true ~msg:"lint explicit files=0" (rc_f = 0) in
      write_text "lib/unreadable.ml" "let u = 1\n";
      Unix.chmod "lib/unreadable.ml" 0o000;
      let rc_io = Check_lint.run [ "lib/unreadable.ml" ] in
      Unix.chmod "lib/unreadable.ml" 0o644;
      Sys.remove "lib/unreadable.ml";
      let* () = T.check_true ~msg:"lint io err=2" (rc_io = 2) in
      write_text "lib/panic.ml" "let f () = failwith \"no\"\n";
      let rc1 = Check_lint.run [ "lib" ] in
      let* () = T.check_true ~msg:"lint fail=1" (rc1 = 1) in
      let rc2 = Check_lint.run [ "missing_dir" ] in
      if not Sys.win32 then Unix.unlink "lib/broken.ml";
      T.check_true ~msg:"lint missing=2" (rc2 = 2))

(** Tests every XML, Bisect summary, module instrumentation, and CLI branch of
    {!Check_coverage} and {!Update_shields}.
    @param () Unit argument.
    @return [Ok ()] or [Error err]. *)
let test_check_coverage_and_shields () =
  let good_xml =
    "<coverage line-rate=\"1.0\" branch-rate=\"1.0\">\n\
     <class filename=\"lib/a.ml\" line-rate=\"1.0\">\n\
     <line number=\"1\" hits=\"5\" branch=\"true\" condition-coverage=\"100% (2/2)\"/>\n\
     <line number=\"2\" hits=\"1\"/>\n\
     </class>\n\
     <class filename=\"other/ignored.ml\" line-rate=\"0.0\">\n\
     <line number=\"1\" hits=\"0\"/>\n\
     </class>\n\
     </coverage>\n"
  in
  let bad_xml =
    "<coverage line-rate=\"0.8\" branch-rate=\"0.5\">\n\
     <class filename=\"lib/a.ml\" line-rate=\"0.5\">\n\
     <line number=\"2\" hits=\"0\" branch=\"true\" condition-coverage=\"50% (1/2)\"/>\n\
     </class>\n\
     <unterminated\n"
  in
  let _ =
    Check_coverage.check_cobertura_xml ~target_prefixes:[ "lib/" ]
      "<class filename=\"lib/a.ml\" line-rate=\"unterminated>"
  in
  let gaps_ok =
    Check_coverage.check_cobertura_xml ~target_prefixes:[ "lib\\" ] good_xml
  in
  let* () = T.check_true ~msg:"good xml 0 gaps" (gaps_ok = []) in
  let gaps_bad =
    Check_coverage.check_cobertura_xml ~target_prefixes:[ "lib/" ] bad_xml
  in
  let* () = T.check_true ~msg:"bad xml 3 gaps" (List.length gaps_bad = 3) in
  let gaps_empty =
    Check_coverage.check_cobertura_xml ~target_prefixes:[ "lib/" ] "<coverage/>"
  in
  let* () = T.check_true ~msg:"no target class gap" (List.length gaps_empty = 1) in
  let sum_ok =
    "100.00% 10/10 lib/a.ml\n\
     100 % 5/5 lib/b.ml\n\
     100% 5/5 lib/c.ml\r\n\
     100.00\t% 5/5 lib/d.ml\n\
     none 0/0 lib/types_only.ml\n\
     50.00% 1/2 test/ignored.ml\n"
  in
  let sum_bad = "80.00% 8/10 lib/a.ml\n" in
  let* () =
    T.check_true ~msg:"sum ok"
      (Check_coverage.check_bisect_summary ~target_prefixes:[ "lib/" ] sum_ok = [])
  in
  let* () =
    T.check_true ~msg:"sum bad"
      (List.length
         (Check_coverage.check_bisect_summary ~target_prefixes:[ "lib/" ] sum_bad)
      = 1)
  in
  let* () =
    T.check_true ~msg:"colors & clamp"
      (String.equal (Update_shields.shield_color 100.0) "brightgreen"
      && String.equal (Update_shields.shield_color 95.0) "green"
      && String.equal (Update_shields.shield_color 85.0) "yellowgreen"
      && String.equal (Update_shields.shield_color 75.0) "yellow"
      && String.equal (Update_shields.shield_color 65.0) "orange"
      && String.equal (Update_shields.shield_color 20.0) "red"
      && String.equal (Update_shields.format_percentage (-5.0)) "0"
      && String.equal (Update_shields.format_percentage 105.0) "100"
      && String.equal (Update_shields.format_percentage 100.0) "100"
      && String.equal (Update_shields.format_percentage 98.50) "98.5"
      && String.equal (Update_shields.format_percentage 98.55) "98.55")
  in
  let _ =
    Update_shields.parse_bisect_percentage
      "bad\t\r\na/b\n10/5\n0/0 file.ml\n"
  in
  let _ =
    Update_shields.parse_bisect_percentage
      "4611686018427387902/4611686018427387903 file.ml\n"
  in
  let _ =
    Update_shields.parse_bisect_percentage
      "Project coverage: 999999/1000000\n"
  in
  let r_empty = Update_shields.upsert_shield Update_shields.Doc_coverage 100.0 "" in
  let r_plain =
    Update_shields.upsert_shield Update_shields.Doc_coverage 100.0 "Plain intro\r\n"
  in
  let r_heading_only =
    Update_shields.upsert_shield Update_shields.Doc_coverage 100.0 "# Title\n"
  in
  let r_heading_cr =
    Update_shields.upsert_shield Update_shields.Doc_coverage 100.0
      "# Title\r> Quote\rBody"
  in
  let r_heading =
    Update_shields.upsert_shield Update_shields.Doc_coverage 100.0
      "# Title\r\n\r\n> Quote\r\n\r\nBody\n"
  in
  let r_with_test =
    Update_shields.upsert_shield Update_shields.Test_coverage 99.5 r_heading
  in
  let ci_badge =
    "[![CI](https://github.com/SamuelMarks/ocaml-abstract-http/actions/workflows/ci.yml/badge.svg)](.github/workflows/ci.yml)"
  in
  let r_lic =
    Update_shields.upsert_shield Update_shields.Doc_coverage 100.0
      ("# Title\n\n" ^ ci_badge
     ^ "\n[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)\n"
      )
  in
  let r_replace =
    Update_shields.upsert_shield Update_shields.Test_coverage 100.0
      (Update_shields.upsert_shield Update_shields.Doc_coverage 95.0 r_lic)
  in
  let _ =
    List.map
      (Update_shields.upsert_shield Update_shields.Doc_coverage 99.0)
      [
        "[![x](https://img.shields.io/badge/doc%20coverage-80%25-yellow.svg)]\n";
        "[![x](https://img.shields.io/badge/doc_coverage-80%25-yellow.svg)]\n";
        "[![other](https://img.shields.io/badge/other-1-blue.svg)]\n";
      ]
  in
  let _ =
    List.map
      (Update_shields.upsert_shield Update_shields.Test_coverage 99.0)
      [
        "[![x](https://img.shields.io/badge/test%20coverage-80%25-yellow.svg)]\n";
        "[![x](https://img.shields.io/badge/test_coverage-80%25-yellow.svg)]\n";
        "[![other](https://img.shields.io/badge/other-1-blue.svg)]\n";
      ]
  in
  let* () =
    T.check_true ~msg:"upsert variants"
      (String.length r_empty > 0
      && String.length r_plain > 0
      && String.length r_heading_only > 0
      && String.length r_heading_cr > 0
      && String.length r_with_test > 0
      && String.length r_replace > 0
      && String.includes ~affix:ci_badge r_replace)
  in
  let _ = Update_shields.parse_cobertura_percentage "<coverage line-rate=\"1.0\"" in
  let _ = Update_shields.parse_cobertura_percentage "<coverage line-rate=\"unterm>" in
  let _ =
    Update_shields.parse_cobertura_percentage
      "<?xml version=\"1.0\"?>\n<coverage line-rate=\"1.0\">\n<class filename=\"lib/a.ml\" line-rate=\"0.5\"/>\n</coverage>"
  in
  let _ = Update_shields.parse_bisect_percentage "no ratios here" in
  let _ = Update_shields.parse_bisect_percentage "10/10 file.ml\n" in
  let _ = Update_shields.parse_bisect_percentage "Project coverage: 9/10\n" in
  let _ = Update_shields.parse_cobertura_percentage "<none/>" in
  let _ = Update_shields.parse_cobertura_percentage "<coverage branch-rate=\"1.0\">" in
  let _ = Update_shields.parse_cobertura_percentage "<coverage line-rate=\"bad\">" in
  let _ = Update_shields.parse_cobertura_percentage "<coverage line-rate=\"1.0\" branch-rate=\"bad\"/>" in
  let _ = Update_shields.parse_cobertura_percentage good_xml in
  with_temp_cwd "ocah_cov_shields" (fun dir ->
      Sys.chdir dir;
      Unix.mkdir "lib" 0o755;
      Unix.mkdir "lib_ctypes" 0o755;
      Unix.mkdir "tools" 0o755;
      write_text "lib/a.ml" "(** Doc. *)\t\r\n(** V. *)\nlet (v) = 1\n";
      write_text "lib/types_only.ml" "(** Doc. *)\n(** T. *)\ntype t = int\n";
      write_text "tools/foo_main.ml" "(** Main. *)\n(** Entry. *)\nlet () = ()\n";
      write_text "lib/note.txt" "ignore";
      write_text "coverage.xml" good_xml;
      write_text "bad.xml" bad_xml;
      write_text "none.xml" "<none/>";
      write_text "bad.summary" "no ratios\n";
      write_text "coverage.summary"
        "100.00% 10/10 lib/a.ml\nProject coverage: 10/10 (100.00%)\n";
      let* () = T.check_true ~msg:"no args=2" (Check_coverage.run [] = 2) in
      let* () = T.check_true ~msg:"bad flag=2" (Check_coverage.run [ "--bad" ] = 2) in
      let* () =
        T.check_true ~msg:"extra pos=2"
          (Check_coverage.run [ "a.xml"; "b.xml" ] = 2)
      in
      let* () =
        T.check_true ~msg:"missing xml=2"
          (Check_coverage.run [ "missing.xml" ] = 2)
      in
      let* () =
        T.check_true ~msg:"missing sum=2"
          (Check_coverage.run [ "coverage.xml"; "--summary"; "missing.sum" ] = 2)
      in
      let* () =
        T.check_true ~msg:"cov pass=0"
          (Check_coverage.run
             [
               "coverage.xml";
               "--summary";
               "coverage.summary";
               "--dirs";
               "lib/,tools,no_such_dir";
             ]
          = 0)
      in
      write_text "lib/untested.ml" "let u = 1\n";
      write_text "lib/excluded.ml" ("[@" ^ "coverage off]\nlet e = 1\n");
      write_text "lib/excluded2.ml" ("[@@@" ^ "coverage off]\nlet e = 1\n");
      write_text "lib/excluded3.ml" ("(* BISECT-" ^ "IGNORE *)\nlet e = 1\n");
      write_text "lib/unreadable.ml" "let u = 1\n";
      Unix.chmod "lib/unreadable.ml" 0o000;
      let* () =
        T.check_true ~msg:"cov fail=1"
          (Check_coverage.run [ "coverage.xml"; "--dirs"; "lib" ] = 1)
      in
      Unix.chmod "lib/unreadable.ml" 0o644;
      Sys.remove "lib/unreadable.ml";
      Sys.remove "lib/untested.ml";
      Sys.remove "lib/excluded.ml";
      Sys.remove "lib/excluded2.ml";
      Sys.remove "lib/excluded3.ml";
      write_text "README.md" "# Project\n\nBody.\n";
      let* () = T.check_true ~msg:"shields no flags=2" (Update_shields.run [] = 2) in
      let* () =
        T.check_true ~msg:"shields bad flag=2"
          (Update_shields.run [ "--unknown" ] = 2)
      in
      let* () =
        T.check_true ~msg:"shields missing readme=2"
          (Update_shields.run [ "--readme"; "nope.md"; "--doc-dirs"; "lib" ] = 2)
      in
      let* () =
        T.check_true ~msg:"shields missing doc dir=2"
          (Update_shields.run [ "--doc-dirs"; "nope_dir" ] = 2)
      in
      let* () =
        T.check_true ~msg:"shields missing sum=2"
          (Update_shields.run [ "--coverage-summary"; "nope.sum" ] = 2)
      in
      let* () =
        T.check_true ~msg:"shields bad sum=2"
          (Update_shields.run [ "--coverage-summary"; "bad.summary" ] = 2)
      in
      let* () =
        T.check_true ~msg:"shields missing xml=2"
          (Update_shields.run
             [ "--coverage-summary"; "coverage.summary"; "--coverage-xml"; "nope.xml" ]
          = 2)
      in
      let* () =
        T.check_true ~msg:"shields xml only missing=2"
          (Update_shields.run [ "--coverage-xml"; "nope.xml" ] = 2)
      in
      let* () =
        T.check_true ~msg:"shields xml only bad=2"
          (Update_shields.run [ "--coverage-xml"; "none.xml" ] = 2)
      in
      Unix.chmod "README.md" 0o444;
      let* () =
        T.check_true ~msg:"shields readonly readme=2"
          (Update_shields.run [ "--readme"; "README.md"; "--doc-dirs"; "lib" ] = 2)
      in
      Unix.chmod "README.md" 0o644;
      let* () =
        T.check_true ~msg:"shields sum100+badxml=99.99"
          (Update_shields.run
             [
               "--readme";
               "README.md";
               "--coverage-summary";
               "coverage.summary";
               "--coverage-xml";
               "bad.xml";
             ]
          = 0)
      in
      write_text "README.md" "# Project\n\nBody.\n";
      let* () =
        T.check_true ~msg:"shields drift check=1"
          (Update_shields.run
             [
               "--readme";
               "README.md";
               "--doc-dirs";
               "lib";
               "--coverage-summary";
               "coverage.summary";
               "--coverage-xml";
               "coverage.xml";
               "--c-coverage";
               "c.json";
               "--check";
             ]
          = 1)
      in
      let* () =
        T.check_true ~msg:"shields update=0"
          (Update_shields.run
             [
               "--readme";
               "README.md";
               "--doc-dirs";
               "lib";
               "--coverage-summary";
               "coverage.summary";
               "--coverage-xml";
               "coverage.xml";
             ]
          = 0)
      in
      let* () =
        T.check_true ~msg:"shields up to date=0"
          (Update_shields.run
             [
               "--readme";
               "README.md";
               "--doc-dirs";
               "lib";
               "--coverage-xml";
               "coverage.xml";
               "--check";
             ]
          = 0)
      in
      let* () =
        T.check_true ~msg:"shields sum only=0"
          (Update_shields.run
             [ "--readme"; "README.md"; "--coverage-summary"; "coverage.summary" ]
          = 0)
      in
      Ok ())

(** Suite entrypoint executing all `cah_tools` test cases. *)
let () =
  T.run_suite "tools"
    [
      T.test "check_doc_coverage" test_check_doc_coverage;
      T.test "check_lint" test_check_lint;
      T.test "check_coverage_and_shields" test_check_coverage_and_shields;
    ]
