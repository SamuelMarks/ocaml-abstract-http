(** Static strong-typing, zero-unwrap, unified-error, and safety linter for OCaml 5.5 sources. *)

(** Single static-analysis lint violation reported for a source file. *)
type violation = {
  file : string;  (** Path to the offending file. *)
  line : int;  (** 1-based line number of the offending token. *)
  col : int;  (** 1-based column number of the offending token. *)
  rule : string;  (** Short rule code (e.g., ["no-obj-magic"], ["no-unwrap"]). *)
  message : string;  (** Detailed explanation of the violation. *)
}

(** Audits a single OCaml source or interface buffer for strong-typing and safety rules.
    @param strict_lib_rules Enforce library-level bans on exceptions, [exit], and unified [Error.t] results.
    @param is_mli Whether [content] represents an [.mli] signature file.
    @param file Logical file path for diagnostics and [Error.t] rule scoping.
    @param content Full UTF-8 source text.
    @return Ordered list of [violation] records (empty when clean). *)
val check_ocaml_source :
  strict_lib_rules:bool ->
  is_mli:bool ->
  file:string ->
  string ->
  violation list

(** Audits a list of file or directory roots and returns a process exit code.
    @param paths File or directory roots to scan recursively.
    @return Exit code ([0] when zero violations are found, [1] on lint failures, [2] on IO/path error). *)
val run : string list -> int
