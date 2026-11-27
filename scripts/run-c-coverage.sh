#!/bin/sh
# Build standalone ISO C89 FFI & OOM fault-injection tests with `--coverage`
# and enforce 100.0% function, line, and branch coverage across `src/ffi/`.
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)"
BUILD_DIR="${REPO_ROOT}/build-c-cov"
export PATH="${PATH}:/opt/homebrew/bin:/usr/local/bin:/Library/Frameworks/Python.framework/Versions/3.9/bin"

OCAML_WHERE=""
if [ -x "${REPO_ROOT}/_opam/opam-root/default/bin/ocamlc" ]; then
  OCAML_WHERE="$("${REPO_ROOT}/_opam/opam-root/default/bin/ocamlc" -where)"
elif command -v ocamlc >/dev/null 2>&1; then
  OCAML_WHERE="$(ocamlc -where)"
fi

if [ ! -f "$BUILD_DIR/CMakeCache.txt" ]; then
  cmake -S "$REPO_ROOT" -B "$BUILD_DIR" \
    -DCMAKE_BUILD_TYPE=Debug \
    -DOCAH_BUILD_C_TESTS=ON \
    -DOCAH_ENABLE_C_COVERAGE=ON \
    ${OCAML_WHERE:+-DOCAML_WHERE_DIR="$OCAML_WHERE"}
fi

find "$BUILD_DIR" -name '*.gcda' -exec rm -f {} +
cmake --build "$BUILD_DIR" --target test_abi_parity test_cah_ocaml_bridge -j4
ctest --test-dir "$BUILD_DIR/tests/c" --output-on-failure

gcovr \
  --root "$REPO_ROOT" \
  --object-directory "$BUILD_DIR/tests/c" \
  --filter 'src/ffi/' \
  --exclude-unreachable-branches \
  --exclude-throw-branches \
  --json-summary "$REPO_ROOT/c_coverage.json" \
  --txt "$REPO_ROOT/c_coverage.txt" \
  --print-summary

cat "$REPO_ROOT/c_coverage.txt"

python3 - "$REPO_ROOT/c_coverage.json" <<'PY'
import json, sys
data = json.load(open(sys.argv[1]))
line_pct = float(data.get("line_percent", 0.0))
func_pct = float(data.get("function_percent", 0.0))
branch_pct = float(data.get("branch_percent", 0.0))
print(f"[C-COV] functions={func_pct:.2f}% lines={line_pct:.2f}% branches={branch_pct:.2f}%")
if func_pct < 100.0 or line_pct < 100.0 or branch_pct < 100.0:
    for f in data.get("files", []):
        if (f.get("line_percent", 100.0) < 100.0 or
            f.get("function_percent", 100.0) < 100.0 or
            f.get("branch_percent", 100.0) < 100.0):
            print("  INCOMPLETE:", f.get("filename"),
                  f"fn={f.get('function_percent')}% ln={f.get('line_percent')}% br={f.get('branch_percent')}%")
    sys.exit(1)
print("[C-COV PASS] 100.00% C89 function, line, and branch coverage verified across src/ffi/.")
PY
