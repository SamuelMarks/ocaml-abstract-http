(** CLI executable wrapper for [Cah_tools.Update_shields]. *)

(** Invokes [Cah_tools.Update_shields.run] with process arguments. *)
let () =
  let argv = Array.to_list Sys.argv in
  let args = match argv with _ :: rest -> rest | [] -> [] in
  Stdlib.exit (Cah_tools.Update_shields.run args)
