(** Format-string-safe debug logging bridge over `c_abstract_http_log_debug`
    (`log.h`). *)

(** Emits [msg] safely through `c_abstract_http_log_debug("%s", msg)` so `%`
    characters in [msg] are never interpreted as C `printf` directives.
    @param msg Diagnostic log string (truncated safely at first `\x00` if any).
    @return [()]. *)
val debug : string -> unit

(** Formats a typed OCaml `Printf` format string and forwards the resulting
    message to {!debug}.
    @param fmt OCaml format4 specification.
    @return Variadic formatting continuation returning [()]. *)
val debugf : ('a, unit, string, unit) format4 -> 'a
