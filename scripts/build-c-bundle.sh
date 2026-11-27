#!/bin/sh
# Build the CMake foreign archive bundle consumed by Dune (`lib/raw/dune`).
set -eu

ABS_ROOT="$(cd "$1" && pwd)"
REPO_ROOT="${ABS_ROOT%%/_build/*}"
OUT_DIR="$2"

BUILD_DIR="${REPO_ROOT}/build-dune-c"
mkdir -p "$BUILD_DIR" "$OUT_DIR"

cmake -S "$REPO_ROOT" -B "$BUILD_DIR" -DCMAKE_BUILD_TYPE=Release >/dev/null
cmake --build "$BUILD_DIR" --config Release --target c_abstract_http_bundle_all --parallel >/dev/null

cp "$BUILD_DIR/src/libc_abstract_http_bundle.a" "$OUT_DIR/libc_abstract_http_bundle.a"
cp "$BUILD_DIR/src/dllc_abstract_http_bundle.so" "$OUT_DIR/dllc_abstract_http_bundle.so"
if [ -f "$BUILD_DIR/src/libc_abstract_http_bundle.dylib" ]; then
  cp "$BUILD_DIR/src/libc_abstract_http_bundle.dylib" "$OUT_DIR/libc_abstract_http_bundle.dylib"
elif [ -f "$BUILD_DIR/src/libc_abstract_http_bundle.so" ]; then
  cp "$BUILD_DIR/src/libc_abstract_http_bundle.so" "$OUT_DIR/libc_abstract_http_bundle.so"
elif [ -f "$BUILD_DIR/src/libc_abstract_http_bundle.dll" ]; then
  cp "$BUILD_DIR/src/libc_abstract_http_bundle.dll" "$OUT_DIR/libc_abstract_http_bundle.dll"
fi
cp "$BUILD_DIR/c_library_flags.sexp" "$OUT_DIR/c_library_flags.sexp"
