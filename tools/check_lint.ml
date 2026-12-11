(** Static strong-typing, zero-unwrap, unified-error, and safety linter for OCaml 5.5 sources. *)

(** Single static-analysis lint violation reported for a source file. *)
type violation = {
  file : string;  (** Path to the offending file. *)
  line : int;  (** 1-based line number of the offending token. *)
  col : int;  (** 1-based column number of the offending token. *)
  rule : string;  (** Short rule code (e.g., ["no-obj-magic"], ["no-unwrap"]). *)
  message : string;  (** Detailed explanation of the violation. *)
}

(** Lexical token kind used by the lint scanner. *)
type ltok_kind =
  | L_comment of string  (** Regular comment or docstring body. *)
  | L_attr of string  (** Attribute payload inside [[@...]]. *)
  | L_str of string  (** String literal contents. *)
  | L_ident of string  (** Lowercase or uppercase identifier. *)
  | L_punct of string  (** Punctuation or operator symbol. *)

(** Positioned lint token. *)
type ltok = {
  kind : ltok_kind;  (** Token classification. *)
  lt_line : int;  (** 1-based line number. *)
  lt_col : int;  (** 1-based column number. *)
}

(** Checks whether [c] is a valid OCaml identifier character.
    @param c Character to inspect.
    @return [true] for ASCII letters, digits, ['_'], and ['\'']. *)
let is_id_char c =
  (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9')
  || c = '_' || c = '\x27'

(** Checks if [sub] occurs in [src] starting at byte index [pos].
    @param src Input string.
    @param pos Byte index into [src].
    @param sub Expected substring.
    @return [true] if [sub] matches at [pos]. *)
let has_at src pos sub =
  let slen = String.length src in
  let n = String.length sub in
  if pos + n > slen then false
  else
    let rec chk i =
      if i = n then true
      else if src.[pos + i] <> sub.[i] then false
      else chk (i + 1)
    in
    chk 0

(** Scans a regular string literal starting right after the opening double quote.
    @param src Source buffer.
    @param pos Index after opening quote.
    @param line Current 1-based line.
    @param col Current 1-based column.
    @return Tuple [(body, next_pos, end_line, end_col)]. *)
let scan_str src pos line col =
  let len = String.length src in
  let buf = Buffer.create 32 in
  let rec loop p ln cl =
    if p >= len then (Buffer.contents buf, len, ln, cl)
    else
      match src.[p] with
      | '\x22' -> (Buffer.contents buf, p + 1, ln, cl + 1)
      | '\x5c' ->
          if p + 1 >= len then (Buffer.contents buf, len, ln, cl + 1)
          else (
            Buffer.add_char buf src.[p];
            Buffer.add_char buf src.[p + 1];
            if src.[p + 1] = '\x0a' then loop (p + 2) (ln + 1) 1
            else loop (p + 2) ln (cl + 2))
      | '\x0a' ->
          Buffer.add_char buf '\x0a';
          loop (p + 1) (ln + 1) 1
      | c ->
          Buffer.add_char buf c;
          loop (p + 1) ln (cl + 1)
  in
  loop pos line col

(** Scans a nested OCaml comment starting right after ["(*"].
    @param src Source buffer.
    @param pos Index after ["(*"].
    @param line Current 1-based line.
    @param col Current 1-based column.
    @param depth Nesting depth (starts at [1]).
    @return Tuple [(next_pos, end_line, end_col)]. *)
let rec scan_cmt src pos line col depth =
  let len = String.length src in
  if pos >= len then (len, line, col)
  else if has_at src pos "*)" then
    if depth = 1 then (pos + 2, line, col + 2)
    else scan_cmt src (pos + 2) line (col + 2) (depth - 1)
  else if has_at src pos "(*" then
    scan_cmt src (pos + 2) line (col + 2) (depth + 1)
  else if src.[pos] = '\x22' then
    let _, p2, l2, c2 = scan_str src (pos + 1) line (col + 1) in
    scan_cmt src p2 l2 c2 depth
  else if src.[pos] = '\x0a' then scan_cmt src (pos + 1) (line + 1) 1 depth
  else scan_cmt src (pos + 1) line (col + 1) depth

(** Scans an attribute block starting right after ['['].
    @param src Source buffer.
    @param pos Index after ['['].
    @param line Current 1-based line.
    @param col Current 1-based column.
    @param depth Bracket depth (starts at [1]).
    @return Tuple [(next_pos, end_line, end_col)]. *)
let rec scan_attribute src pos line col depth =
  let len = String.length src in
  if pos >= len then (len, line, col)
  else
    match src.[pos] with
    | ']' ->
        if depth = 1 then (pos + 1, line, col + 1)
        else scan_attribute src (pos + 1) line (col + 1) (depth - 1)
    | '[' -> scan_attribute src (pos + 1) line (col + 1) (depth + 1)
    | '\x22' ->
        let _, p2, l2, c2 = scan_str src (pos + 1) line (col + 1) in
        scan_attribute src p2 l2 c2 depth
    | '(' when has_at src pos "(*" ->
        let p2, l2, c2 = scan_cmt src (pos + 2) line (col + 2) 1 in
        scan_attribute src p2 l2 c2 depth
    | '\x0a' -> scan_attribute src (pos + 1) (line + 1) 1 depth
    | _ -> scan_attribute src (pos + 1) line (col + 1) depth

(** Tokenizes an OCaml buffer into positioned [ltok] records.
    @param src Raw UTF-8 OCaml text.
    @return Ordered list of [ltok] items. *)
let tokenize src =
  let len = String.length src in
  let rec loop pos line col acc =
    if pos >= len then List.rev acc
    else
      let c = src.[pos] in
      if c = ' ' || c = '\x09' || c = '\x0d' || c = '\x0c' then
        loop (pos + 1) line (col + 1) acc
      else if c = '\x0a' then loop (pos + 1) (line + 1) 1 acc
      else if has_at src pos "(*" then
        let p2, l2, c2 = scan_cmt src (pos + 2) line (col + 2) 1 in
        let body = String.sub src (pos + 2) (max 0 (p2 - pos - 4)) in
        loop p2 l2 c2 ({ kind = L_comment body; lt_line = line; lt_col = col } :: acc)
      else if has_at src pos "[@" then
        let p2, l2, c2 = scan_attribute src (pos + 1) line (col + 1) 1 in
        let body = String.sub src (pos + 1) (max 0 (p2 - pos - 2)) in
        loop p2 l2 c2 ({ kind = L_attr body; lt_line = line; lt_col = col } :: acc)
      else if c = '\x22' then
        let body, p2, l2, c2 = scan_str src (pos + 1) line (col + 1) in
        loop p2 l2 c2 ({ kind = L_str body; lt_line = line; lt_col = col } :: acc)
      else if c = '{' && pos + 1 < len && (src.[pos + 1] = '|' || (src.[pos + 1] >= 'a' && src.[pos + 1] <= 'z')) then
        let rec rd p =
          if p >= len then None
          else if src.[p] = '|' then
            Some (String.sub src (pos + 1) (p - pos - 1), p + 1)
          else if (src.[p] >= 'a' && src.[p] <= 'z') || src.[p] = '_' then
            rd (p + 1)
          else None
        in
        (match rd (pos + 1) with
        | None ->
            loop (pos + 1) line (col + 1)
              ({ kind = L_punct "{"; lt_line = line; lt_col = col } :: acc)
        | Some (delim, bstart) ->
            let close_s = "|" ^ delim ^ "}" in
            let close_len = String.length close_s in
            let rec fe p ln cl =
              if p >= len then (len, ln, cl)
              else if has_at src p close_s then (p + close_len, ln, cl + close_len)
              else if src.[p] = '\x0a' then fe (p + 1) (ln + 1) 1
              else fe (p + 1) ln (cl + 1)
            in
            let p2, l2, c2 = fe bstart line (col + (bstart - pos)) in
            loop p2 l2 c2 ({ kind = L_str "<quoted>"; lt_line = line; lt_col = col } :: acc))
      else if c = '\x27' && pos + 2 < len && src.[pos + 2] = '\x27' then
        loop (pos + 3) line (col + 3) ({ kind = L_punct "CHAR"; lt_line = line; lt_col = col } :: acc)
      else if (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c = '_' then
        let rec eid p = if p < len && is_id_char src.[p] then eid (p + 1) else p in
        let p2 = eid (pos + 1) in
        let w = String.sub src pos (p2 - pos) in
        loop p2 line (col + (p2 - pos)) ({ kind = L_ident w; lt_line = line; lt_col = col } :: acc)
      else
        let s = String.make 1 c in
        loop (pos + 1) line (col + 1) ({ kind = L_punct s; lt_line = line; lt_col = col } :: acc)
  in
  loop 0 1 1 []

(** Normalizes Windows backslash directory separators (`\`) to POSIX forward slashes (`/`).
    @param path File or directory path string.
    @return Normalized forward-slash path string. *)
let normalize_slashes path =
  String.map (fun c -> if c = '\x5c' then '/' else c) path

(** Checks `.mli` `(..., <err>) result` occurrences so library interfaces use only [Error.t].
    @param file Logical file path.
    @param toks Non-comment token list.
    @return Violations for any non-[Error.t] result type parameter. *)
let check_unified_result_type ~file toks =
  let base = Filename.basename (normalize_slashes file) in
  let is_error_mli = String.equal base "error.mli" in
  let rec scan ts acc =
    match ts with
    | { kind = L_punct ","; _ }
      :: { kind = L_ident e1; lt_line; lt_col }
      :: { kind = L_punct ")"; _ }
      :: { kind = L_ident "result"; _ }
      :: rest ->
        let ok = is_error_mli && String.equal e1 "t" in
        let acc2 =
          if ok then acc
          else
            {
              file;
              line = lt_line;
              col = lt_col;
              rule = "unified-error-enum";
              message =
                Printf.sprintf
                  "Result error type '%s' violates single Error.t enum rule" e1;
            }
            :: acc
        in
        scan rest acc2
    | { kind = L_punct ","; _ }
      :: { kind = L_ident m1; lt_line; lt_col }
      :: { kind = L_punct "."; _ }
      :: { kind = L_ident t1; _ }
      :: { kind = L_punct ")"; _ }
      :: { kind = L_ident "result"; _ }
      :: rest ->
        let ok = String.equal m1 "Error" && String.equal t1 "t" in
        let acc2 =
          if ok then acc
          else
            {
              file;
              line = lt_line;
              col = lt_col;
              rule = "unified-error-enum";
              message =
                Printf.sprintf
                  "Result error type '%s.%s' must be 'Error.t' or 'Ocaml_abstract_http.Error.t'"
                  m1 t1;
            }
            :: acc
        in
        scan rest acc2
    | { kind = L_punct ","; _ }
      :: { kind = L_ident m1; lt_line; lt_col }
      :: { kind = L_punct "."; _ }
      :: { kind = L_ident m2; _ }
      :: { kind = L_punct "."; _ }
      :: { kind = L_ident t1; _ }
      :: { kind = L_punct ")"; _ }
      :: { kind = L_ident "result"; _ }
      :: rest ->
        let ok =
          String.equal m1 "Ocaml_abstract_http"
          && String.equal m2 "Error"
          && String.equal t1 "t"
        in
        let acc2 =
          if ok then acc
          else
            {
              file;
              line = lt_line;
              col = lt_col;
              rule = "unified-error-enum";
              message =
                Printf.sprintf
                  "Result error type '%s.%s.%s' must be 'Ocaml_abstract_http.Error.t'"
                  m1 m2 t1;
            }
            :: acc
        in
        scan rest acc2
    | _ :: rest -> scan rest acc
    | [] -> List.rev acc
  in
  scan toks []

(** Audits a single OCaml source or interface buffer for strong-typing and safety rules.
    @param strict_lib_rules Enforce library-level bans on exceptions, [exit], and unified [Error.t] results.
    @param is_mli Whether [content] represents an [.mli] signature file.
    @param file Logical file path for diagnostics and [Error.t] rule scoping.
    @param content Full UTF-8 source text.
    @return Ordered list of [violation] records (empty when clean). *)
let check_ocaml_source ~strict_lib_rules ~is_mli ~file content =
  let all_toks = tokenize content in
  let pragma_errs =
    List.filter_map
      (fun t ->
        match t.kind with
        | L_comment body
          when String.includes ~affix:("BISECT-" ^ "IGNORE") body ->
            Some
              {
                file;
                line = t.lt_line;
                col = t.lt_col;
                rule = "no-coverage-suppression";
                message = "Forbidden BISECT-" ^ "IGNORE comment";
              }
        | L_attr body
          when String.includes ~affix:"coverage" body
               && String.includes ~affix:"off" body ->
            Some
              {
                file;
                line = t.lt_line;
                col = t.lt_col;
                rule = "no-coverage-suppression";
                message = "Forbidden [@" ^ "coverage off] attribute";
              }
        | L_attr body
          when String.includes ~affix:"warning" body
               && String.includes ~affix:"-" body ->
            Some
              {
                file;
                line = t.lt_line;
                col = t.lt_col;
                rule = "no-warning-suppression";
                message = "Forbidden warning-suppression attribute";
              }
        | L_str s when String.equal s ("%" ^ "identity") ->
            Some
              {
                file;
                line = t.lt_line;
                col = t.lt_col;
                rule = "no-obj-magic";
                message = "Forbidden '%identity' unsafe external cast";
              }
        | _ -> None)
      all_toks
  in
  let code_toks =
    List.filter
      (fun t -> match t.kind with L_comment _ -> false | _ -> true)
      all_toks
  in
  let rec scan_code ts acc =
    match ts with
    | { kind = L_ident "Obj"; lt_line; lt_col }
      :: { kind = L_punct "."; _ }
      :: { kind = L_ident _fn; _ }
      :: rest ->
        scan_code rest
          ({
             file;
             line = lt_line;
             col = lt_col;
             rule = "no-obj-magic";
             message = "Forbidden unsafe Obj.* operation";
           }
          :: acc)
    | { kind = L_ident "Option"; lt_line; lt_col }
      :: { kind = L_punct "."; _ }
      :: { kind = L_ident "get"; _ }
      :: rest ->
        scan_code rest
          ({
             file;
             line = lt_line;
             col = lt_col;
             rule = "no-unwrap";
             message = "Forbidden partial Option.get (unwrap)";
           }
          :: acc)
    | { kind = L_ident "Result"; lt_line; lt_col }
      :: { kind = L_punct "."; _ }
      :: { kind = L_ident (("get_ok" | "get_error") as fn); _ }
      :: rest ->
        scan_code rest
          ({
             file;
             line = lt_line;
             col = lt_col;
             rule = "no-unwrap";
             message = Printf.sprintf "Forbidden partial Result.%s (unwrap)" fn;
           }
          :: acc)
    | { kind = L_ident "List"; lt_line; lt_col }
      :: { kind = L_punct "."; _ }
      :: { kind = L_ident (("hd" | "tl" | "nth" | "assoc") as fn); _ }
      :: rest ->
        scan_code rest
          ({
             file;
             line = lt_line;
             col = lt_col;
             rule = "no-unwrap";
             message = Printf.sprintf "Forbidden partial List.%s" fn;
           }
          :: acc)
    | { kind = L_ident ("Array" | "Bytes" | "String" as m); lt_line; lt_col }
      :: { kind = L_punct "."; _ }
      :: { kind = L_ident (("unsafe_get" | "unsafe_set") as fn); _ }
      :: rest ->
        scan_code rest
          ({
             file;
             line = lt_line;
             col = lt_col;
             rule = "no-unsafe-access";
             message = Printf.sprintf "Forbidden %s.%s" m fn;
           }
          :: acc)
    | { kind = L_ident "Error"; _ }
      :: { kind = L_punct "."; _ }
      :: { kind = L_ident "Invalid_argument"; _ }
      :: rest ->
        scan_code rest acc
    | {
        kind =
          L_ident
            (("failwith" | "invalid_arg" | "assert" | "raise" | "raise_notrace"
            | "exit" | "Not_found" | "Failure" | "Invalid_argument") as kw);
        lt_line;
        lt_col;
      }
      :: rest
      when strict_lib_rules && (not is_mli)
           && not
                (String.equal
                   (Filename.basename (normalize_slashes file))
                   "error.ml"
                && String.equal kw "Invalid_argument") ->
        scan_code rest
          ({
             file;
             line = lt_line;
             col = lt_col;
             rule = "no-panic";
             message =
               Printf.sprintf
                 "Forbidden panic/exception primitive '%s' in library code" kw;
           }
          :: acc)
    | _ :: rest -> scan_code rest acc
    | [] -> List.rev acc
  in
  let res_errs =
    if strict_lib_rules && is_mli then check_unified_result_type ~file code_toks
    else []
  in
  pragma_errs @ scan_code code_toks [] @ res_errs

(** Determines whether a path belongs to `lib/` or `lib_ctypes/` requiring strict library rules.
    @param path Relative or absolute file path.
    @return [true] if [path] resides under `lib/` or `lib_ctypes/`. *)
let is_library_path path =
  let norm = normalize_slashes path in
  String.starts_with ~prefix:"lib/" norm
  || String.starts_with ~prefix:"lib_ctypes/" norm
  || String.includes ~affix:"/lib/" norm
  || String.includes ~affix:"/lib_ctypes/" norm

(** Recursively collects `.ml` and `.mli` files under [root].
    @param root File or directory root.
    @return Sorted list of auditable paths. *)
let rec collect_files root =
  if not (Sys.file_exists root) then []
  else if Sys.is_directory root then
    let base = Filename.basename root in
    if String.equal base "_build" || (String.length base > 0 && base.[0] = '.')
    then []
    else
      let entries =
        Sys.readdir root |> Array.to_list |> List.sort String.compare
      in
      List.concat_map (fun e -> collect_files (Filename.concat root e)) entries
  else if
    Filename.check_suffix root ".ml" || Filename.check_suffix root ".mli"
  then [ root ]
  else []

(** Reads a file safely into a string.
    @param path File path to read.
    @return [Ok content] or [Error detail]. *)
let read_file_safe path =
  try
    let ic = open_in_bin path in
    let n = in_channel_length ic in
    let s = really_input_string ic n in
    close_in ic;
    Ok s
  with Sys_error msg -> Error msg

(** Audits a list of file or directory roots and returns a process exit code.
    @param paths File or directory roots to scan recursively.
    @return Exit code ([0] when zero violations are found, [1] on lint failures, [2] on IO/path error). *)
let run paths =
  let roots =
    if paths = [] then [ "lib"; "lib_ctypes"; "tools"; "test" ] else paths
  in
  let missing = List.filter (fun r -> not (Sys.file_exists r)) roots in
  match missing with
  | m :: _ ->
      Printf.eprintf "[LINT ERROR] Path does not exist: %s\x0a%!" m;
      2
  | [] ->
      let files = List.concat_map collect_files roots in
      let rec loop fs acc =
        match fs with
        | [] -> Ok (List.rev acc)
        | f :: rest -> (
            match read_file_safe f with
            | Error msg -> Error (f ^ ": " ^ msg)
            | Ok content ->
                let vs =
                  check_ocaml_source ~strict_lib_rules:(is_library_path f)
                    ~is_mli:(Filename.check_suffix f ".mli")
                    ~file:f content
                in
                loop rest (List.rev_append vs acc))
      in
      (match loop files [] with
      | Error e ->
          Printf.eprintf "[LINT IO ERROR] %s\x0a%!" e;
          2
      | Ok vs ->
          if vs <> [] then (
            List.iter
              (fun v ->
                Printf.eprintf "%s:%d:%d: [%s] %s\x0a%!" v.file v.line v.col
                  v.rule v.message)
              vs;
            Printf.eprintf "[LINT FAILED] %d violation(s) across %d file(s).\x0a%!"
              (List.length vs) (List.length files);
            1)
          else (
            Printf.printf
              "[LINT PASS] Strong typing, zero-unwrap, and Error.t rules verified across %d file(s).\x0a%!"
              (List.length files);
            0))
