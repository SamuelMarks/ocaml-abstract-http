(** CLI executable wrapper for [Cah_tools.Check_doc_coverage]. *)

(** Invokes [Cah_tools.Check_doc_coverage.run] with process arguments. *)
let () =
  let argv = Array.to_list Sys.argv in
  let args = match argv with _ :: rest -> rest | [] -> [] in
  Stdlib.exit (Cah_tools.Check_doc_coverage.run args)
