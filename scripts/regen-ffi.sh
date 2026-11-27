#!/bin/sh
# Deterministically regenerate Layer 1A (`lib/raw/`, `src/ffi/generated/`) and
# Layer 1B (`lib_ctypes/`) FFI bindings from `../c-abstract-http` using `../cdd-c`.
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)"
CDD_C_BIN="${CDD_C_BIN:-${REPO_ROOT}/../cdd-c/bin/cdd-c}"
CAH_UMBRELLA="${CAH_UMBRELLA:-${REPO_ROOT}/../c-abstract-http/include/c_abstract_http/c_abstract_http.h}"

if [ ! -x "$CDD_C_BIN" ]; then
  echo "[regen-ffi] Missing executable cdd-c binary at $CDD_C_BIN" >&2
  exit 1
fi
if [ ! -f "$CAH_UMBRELLA" ]; then
  echo "[regen-ffi] Missing c-abstract-http umbrella header at $CAH_UMBRELLA" >&2
  exit 1
fi

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/ocah_regen.XXXXXX")"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT INT TERM

mkdir -p "$TMP_DIR/oc5" "$TMP_DIR/oc_ctypes"
mkdir -p "$REPO_ROOT/lib/raw" "$REPO_ROOT/lib_ctypes" "$REPO_ROOT/src/ffi/generated"

# 1. Generate Layer 1A: Zero-dependency OCaml 5.5 static `external` bindings (`ocaml5`)
"$CDD_C_BIN" bind \
  -i "$CAH_UMBRELLA" \
  -r \
  -o "$TMP_DIR/oc5" \
  -l ocaml5 \
  -n cah

cp "$TMP_DIR/oc5/cah_raw.mli" "$REPO_ROOT/lib/raw/cah_raw.mli"
cp "$TMP_DIR/oc5/cah_raw.ml" "$REPO_ROOT/lib/raw/cah_raw.ml"

sed \
  -e 's/@file cah_native_stubs\.h/@file cah_raw_stubs.h/' \
  -e 's/CDD_OCAML_CAH_NATIVE_STUBS_H/CDD_OCAML_CAH_RAW_STUBS_H/g' \
  -e 's/#if !defined(CDD_OCAML_STUB_STANDALONE)/#if defined(CDD_OCAML_STUB_STANDALONE)\
#include "mock_ocaml_runtime.h"\
#else/' \
  "$TMP_DIR/oc5/cah_native_stubs.h" > "$REPO_ROOT/src/ffi/generated/cah_raw_stubs.h"

awk '
  /^#if !defined\(CDD_OCAML_STUB_STANDALONE\)$/ {
    in_guard = 1
    depth = 0
    print
    next
  }
  in_guard && !skip && /^#if/ {
    depth++
    print
    next
  }
  in_guard && !skip && /^#endif/ && depth > 0 {
    depth--
    print
    next
  }
  in_guard && !skip && /^#else$/ && depth == 0 {
    print "#else"
    print "#include \"mock_ocaml_runtime.h\""
    skip = 1
    next
  }
  skip && /^#if/ {
    depth++
    next
  }
  skip && /^#endif/ {
    if (depth == 0) {
      skip = 0
      in_guard = 0
      print "#endif"
    } else {
      depth--
    }
    next
  }
  !skip { print }
' "$TMP_DIR/oc5/cah_native_stubs.c" | awk '
  /^#if !defined\(CDD_OCAML_HAS_STUBS_HEADER\)$/ {
    in_hdr_guard = 1
    print
    next
  }
  in_hdr_guard == 1 && /^#endif$/ {
    in_hdr_guard = 2
    next
  }
  in_hdr_guard == 2 {
    print
    if ($0 ~ /\*\//) {
      print "#endif"
      in_hdr_guard = 0
    }
    next
  }
  { print }
' | sed \
  -e 's/@file cah_native_stubs\.c/@file cah_raw_stubs.c/' \
  -e 's/#include "c_abstract_http\.h"/#include "cah_ocaml_alloc.h"\
#include "c_abstract_http.h"\
#include "cah_raw_stubs.h"/' \
  > "$REPO_ROOT/src/ffi/generated/cah_raw_stubs.c"

# 2. Generate Layer 1B: Optional Ctypes + Ctypes.Foreign subpackage (`ocaml`)
"$CDD_C_BIN" bind \
  -i "$CAH_UMBRELLA" \
  -r \
  -o "$TMP_DIR/oc_ctypes" \
  -l ocaml \
  -n c_abstract_http_bundle

# Strip trailing companion `Stubs` ping module (symbols already linked via `ocaml-abstract-http.raw`)
# and append unified `check_rc` helper returning `(unit, Ocaml_abstract_http.Error.t) result`.
awk '
  /^\(\*\* Companion C-stub ABI verification primitives\. \*\)/ { exit }
  { print }
' "$TMP_DIR/oc_ctypes/c_abstract_http_bundle.mli" > "$REPO_ROOT/lib_ctypes/ocaml_abstract_http_ctypes.mli"

cat >> "$REPO_ROOT/lib_ctypes/ocaml_abstract_http_ctypes.mli" <<'EOF'
(** Lifts a Ctypes [c_abstract_http_error_t] status value into the unified
    [Ocaml_abstract_http.Error.t] result algebra.
    @param detail Optional diagnostic context string.
    @param operation Name of the C function returning [rc].
    @param rc Decoded Ctypes [c_abstract_http_error_t] status variant.
    @return [Ok ()] when [`C_abstract_http_success], or [Error err] mapped to host OS `errno`. *)
val check_rc :
  ?detail:string ->
  operation:string ->
  c_abstract_http_error_t ->
  (unit, Ocaml_abstract_http.Error.t) result
EOF

awk '
  /^\(\*\* Companion C-stub ABI verification primitives\. \*\)/ { exit }
  { print }
' "$TMP_DIR/oc_ctypes/c_abstract_http_bundle.ml" > "$REPO_ROOT/lib_ctypes/ocaml_abstract_http_ctypes.ml"

cat >> "$REPO_ROOT/lib_ctypes/ocaml_abstract_http_ctypes.ml" <<'EOF'
(** Lifts a Ctypes [c_abstract_http_error_t] status value into the unified
    [Ocaml_abstract_http.Error.t] result algebra.
    @param detail Optional diagnostic context string.
    @param operation Name of the C function returning [rc].
    @param rc Decoded Ctypes [c_abstract_http_error_t] status variant.
    @return [Ok ()] when [`C_abstract_http_success], or [Error err] mapped to host OS `errno`. *)
let check_rc ?detail ~operation rc =
  Ocaml_abstract_http.Error.check_c_rc ?detail ~operation
    (C_abstract_http_error.to_int rc)
EOF

# 3. Deterministic C89 formatting via clang-format when available
if command -v clang-format >/dev/null 2>&1; then
  clang-format --style=LLVM -i \
    "$REPO_ROOT/src/ffi/generated/cah_raw_stubs.h" \
    "$REPO_ROOT/src/ffi/generated/cah_raw_stubs.c"
fi

echo "[regen-ffi] Successfully generated Layer 1A (lib/raw, src/ffi/generated) and Layer 1B (lib_ctypes)."
