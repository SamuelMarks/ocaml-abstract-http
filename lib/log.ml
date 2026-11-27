(** Implementation of format-string-safe [Log] over `c_abstract_http_log_debug`. *)

(** Emits [msg] safely through `c_abstract_http_log_debug("%s", msg)`.
    @param msg Diagnostic log string.
    @return [()]. *)
let debug msg = Ffi_bridge.log_debug_safe msg

(** Formats a typed OCaml `Printf` format string and forwards it to {!debug}.
    @param fmt OCaml format4 specification.
    @return Variadic formatting continuation returning [()]. *)
let debugf fmt = Printf.ksprintf debug fmt
