#!/bin/sh
# Build the CMake foreign archive bundle consumed by Dune (`lib/raw/dune`).
set -eu

ABS_ROOT="$(cd "$1" && pwd)"
REPO_ROOT="${ABS_ROOT%%/_build/*}"
OUT_DIR="$2"
EXT_LIB="${3:-.a}"
EXT_DLL="${4:-.so}"

BUILD_DIR="${REPO_ROOT}/build-dune-c"
mkdir -p "$BUILD_DIR" "$OUT_DIR"

to_cmake_path() {
  if command -v cygpath >/dev/null 2>&1; then
    cygpath -m "$1"
  else
    printf '%s\n' "$1"
  fi
}

to_cmake_exe_path() {
  if command -v cygpath >/dev/null 2>&1; then
    case "$1" in
      *.exe|*.EXE) _exe_path="$1" ;;
      *)
        if [ -f "${1}.exe" ]; then
          _exe_path="${1}.exe"
        else
          _exe_path="$1"
        fi
        ;;
    esac
    cygpath -m "$_exe_path"
  else
    printf '%s\n' "$1"
  fi
}

CMAKE_REPO_ROOT="$(to_cmake_path "$REPO_ROOT")"
CMAKE_BUILD_DIR="$(to_cmake_path "$BUILD_DIR")"

OCAML_WHERE=""
if command -v ocamlc >/dev/null 2>&1; then
  RAW_WHERE="$(ocamlc -where | tr -d '\r')"
  OCAML_WHERE="$(to_cmake_path "$RAW_WHERE")"
fi

set -- -S "$CMAKE_REPO_ROOT" -B "$CMAKE_BUILD_DIR" -DCMAKE_BUILD_TYPE=Release
if [ -n "$OCAML_WHERE" ]; then
  set -- "$@" "-DOCAML_WHERE_DIR=${OCAML_WHERE}"
fi

# On Windows with MinGW-w64 OCaml (`EXT_LIB=.a`, `EXT_DLL=.dll`), ensure CMake
# compiles with the active MinGW GCC toolchain rather than defaulting to MSVC,
# and preserve `.exe` suffixes for Win32 `CreateProcessW` compatibility.
if [ "$EXT_DLL" = ".dll" ] && [ "$EXT_LIB" = ".a" ] && [ ! -f "$BUILD_DIR/CMakeCache.txt" ]; then
  MINGW_CC=""
  MINGW_AR=""
  MINGW_RANLIB=""
  OCAML_CFG_CC=""
  if command -v ocamlc >/dev/null 2>&1; then
    OCAML_CFG_CC="$(ocamlc -config-var bytecomp_c_compiler 2>/dev/null | tr -d '\r' | awk '{print $1}')"
  fi
  for cand in $OCAML_CFG_CC x86_64-w64-mingw32-gcc i686-w64-mingw32-gcc gcc; do
    if [ -n "$cand" ] && command -v "$cand" >/dev/null 2>&1; then
      RAW_CC="$(command -v "$cand")"
      CC_DIR="$(cd "$(dirname "$RAW_CC")" && pwd)"
      export PATH="${CC_DIR}:${PATH}"
      MINGW_CC="$(to_cmake_exe_path "$RAW_CC")"
      AR_NAME="${cand%-gcc}-ar"
      RANLIB_NAME="${cand%-gcc}-ranlib"
      if [ "$cand" = "gcc" ]; then
        AR_NAME="ar"
        RANLIB_NAME="ranlib"
      fi
      if command -v "$AR_NAME" >/dev/null 2>&1; then
        MINGW_AR="$(to_cmake_exe_path "$(command -v "$AR_NAME")")"
      elif command -v ar >/dev/null 2>&1; then
        MINGW_AR="$(to_cmake_exe_path "$(command -v ar)")"
      fi
      if command -v "$RANLIB_NAME" >/dev/null 2>&1; then
        MINGW_RANLIB="$(to_cmake_exe_path "$(command -v "$RANLIB_NAME")")"
      elif command -v ranlib >/dev/null 2>&1; then
        MINGW_RANLIB="$(to_cmake_exe_path "$(command -v ranlib)")"
      fi
      break
    fi
  done
  if [ -n "$MINGW_CC" ]; then
    if command -v ninja >/dev/null 2>&1; then
      NINJA_BIN="$(to_cmake_exe_path "$(command -v ninja)")"
      set -- "$@" -G Ninja "-DCMAKE_MAKE_PROGRAM=${NINJA_BIN}"
    else
      set -- "$@" -G "Unix Makefiles"
    fi
    set -- "$@" "-DCMAKE_C_COMPILER=${MINGW_CC}"
    if [ -n "$MINGW_AR" ]; then
      set -- "$@" "-DCMAKE_AR=${MINGW_AR}"
    fi
    if [ -n "$MINGW_RANLIB" ]; then
      set -- "$@" "-DCMAKE_RANLIB=${MINGW_RANLIB}"
    fi
  fi
fi

LOG_FILE="${BUILD_DIR}/cmake-bundle.log"
if ! cmake "$@" >"$LOG_FILE" 2>&1; then
  cat "$LOG_FILE" >&2
  exit 1
fi
if ! cmake --build "$CMAKE_BUILD_DIR" --config Release --target c_abstract_http_bundle_all --parallel >"$LOG_FILE" 2>&1; then
  cat "$LOG_FILE" >&2
  exit 1
fi

if [ -f "$BUILD_DIR/src/libc_abstract_http_bundle${EXT_LIB}" ]; then
  cp "$BUILD_DIR/src/libc_abstract_http_bundle${EXT_LIB}" "$OUT_DIR/libc_abstract_http_bundle${EXT_LIB}"
else
  cp "$BUILD_DIR/src/libc_abstract_http_bundle.a" "$OUT_DIR/libc_abstract_http_bundle${EXT_LIB}"
fi

if [ -f "$BUILD_DIR/src/dllc_abstract_http_bundle${EXT_DLL}" ]; then
  cp "$BUILD_DIR/src/dllc_abstract_http_bundle${EXT_DLL}" "$OUT_DIR/dllc_abstract_http_bundle${EXT_DLL}"
elif [ -f "$BUILD_DIR/src/dllc_abstract_http_bundle.so" ]; then
  cp "$BUILD_DIR/src/dllc_abstract_http_bundle.so" "$OUT_DIR/dllc_abstract_http_bundle${EXT_DLL}"
fi

# Keep `libc_abstract_http_bundle.{dylib,so,dll}` in `$BUILD_DIR/src` for
# `Ctypes.Foreign` (`Dl.dlopen`) instead of copying it into `$OUT_DIR`, so
# `ocamlopt` statically links `libc_abstract_http_bundle.a` rather than
# dynamically linking against `@rpath/dllc_abstract_http_bundle.so`.
cp "$BUILD_DIR/c_library_flags.sexp" "$OUT_DIR/c_library_flags.sexp"
