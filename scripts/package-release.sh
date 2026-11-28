#!/bin/sh
# Assemble, smoke-test, and package OS + architecture release binaries and SDK
# archives for ocaml-abstract-http (`release.yml`).
set -eu

if [ "$#" -lt 4 ]; then
  echo "Usage: $0 <version-tag> <os-label> <arch-label> <output-dir>" >&2
  exit 2
fi

RAW_TAG="$1"
OS_LABEL="$2"
ARCH_LABEL="$3"
OUT_DIR="$4"

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)"

case "$OS_LABEL" in
  windows*)
    EXE_EXT=".exe"
    ARCHIVE_KIND="zip"
    ;;
  *)
    EXE_EXT=""
    ARCHIVE_KIND="tar.gz"
    ;;
esac

BUNDLE_NAME="ocaml-abstract-http-${RAW_TAG}-${OS_LABEL}-${ARCH_LABEL}"
STAGE_ROOT="${OUT_DIR}/_stage"
PKG_DIR="${STAGE_ROOT}/${BUNDLE_NAME}"

rm -rf "${PKG_DIR}"
mkdir -p \
  "${OUT_DIR}" \
  "${PKG_DIR}/bin" \
  "${PKG_DIR}/lib" \
  "${PKG_DIR}/include/ocaml_abstract_http/generated" \
  "${PKG_DIR}/share/doc/ocaml-abstract-http"

# 1. Copy compiled native CLI binaries from _build/default/tools/
copy_tool_bin() {
  src_stem="$1"
  dst_name="$2"
  src_path="${REPO_ROOT}/_build/default/tools/${src_stem}.exe"
  dst_path="${PKG_DIR}/bin/${dst_name}${EXE_EXT}"
  if [ ! -f "$src_path" ]; then
    echo "[package-release] Missing expected binary: $src_path" >&2
    exit 1
  fi
  cp "$src_path" "$dst_path"
  chmod +x "$dst_path"
  # Also emit standalone OS+arch binary asset for direct single-binary download
  standalone_path="${OUT_DIR}/${dst_name}-${RAW_TAG}-${OS_LABEL}-${ARCH_LABEL}${EXE_EXT}"
  cp "$dst_path" "$standalone_path"
  chmod +x "$standalone_path"
}

copy_tool_bin "check_doc_coverage_main" "ocah-check-doc-coverage"
copy_tool_bin "check_lint_main" "ocah-check-lint"
copy_tool_bin "check_coverage_main" "ocah-check-coverage"
copy_tool_bin "update_shields_main" "ocah-update-shields"

# 2. Smoke-test packaged native CLI binaries before archiving
"${PKG_DIR}/bin/ocah-check-doc-coverage${EXE_EXT}" \
  "${REPO_ROOT}/lib" "${REPO_ROOT}/lib_ctypes" "${REPO_ROOT}/tools" >/dev/null
"${PKG_DIR}/bin/ocah-check-lint${EXE_EXT}" \
  "${REPO_ROOT}/lib" "${REPO_ROOT}/lib_ctypes" "${REPO_ROOT}/tools" >/dev/null

# 3. Copy compiled native/bytecode OCaml 5.5 SDK install tree + C89 foreign archives
if [ -d "${REPO_ROOT}/_build/install/default/lib" ]; then
  cp -R "${REPO_ROOT}/_build/install/default/lib/." "${PKG_DIR}/lib/"
fi

for c_art in \
  "${REPO_ROOT}/build-dune-c/src/libc_abstract_http_bundle.a" \
  "${REPO_ROOT}/build-dune-c/src/libc_abstract_http_bundle.lib" \
  "${REPO_ROOT}/build-dune-c/src/dllc_abstract_http_bundle.so" \
  "${REPO_ROOT}/build-dune-c/src/dllc_abstract_http_bundle.dll" \
  "${REPO_ROOT}/build-dune-c/src/libc_abstract_http_bundle.dylib" \
  "${REPO_ROOT}/build-dune-c/src/libc_abstract_http_bundle.so" \
  "${REPO_ROOT}/build-dune-c/src/libc_abstract_http_bundle.dll" \
  "${REPO_ROOT}/build-dune-c/c_library_flags.sexp"
do
  if [ -f "$c_art" ]; then
    cp "$c_art" "${PKG_DIR}/lib/"
  fi
done

# 4. Copy public ISO C89 FFI bridge headers & documentation/licenses
cp "${REPO_ROOT}"/src/ffi/*.h "${PKG_DIR}/include/ocaml_abstract_http/"
cp "${REPO_ROOT}"/src/ffi/generated/*.h "${PKG_DIR}/include/ocaml_abstract_http/generated/"

for doc_file in README.md ARCHITECTURE.md USAGE.md LICENSE-APACHE LICENSE-MIT ocaml-abstract-http.opam ocaml-abstract-http-ctypes.opam; do
  if [ -f "${REPO_ROOT}/${doc_file}" ]; then
    cp "${REPO_ROOT}/${doc_file}" "${PKG_DIR}/${doc_file}"
    cp "${REPO_ROOT}/${doc_file}" "${PKG_DIR}/share/doc/ocaml-abstract-http/${doc_file}"
  fi
done

# 5. Create compressed OS+arch archive + SHA-256 sidecar checksums via Python (portable across macOS/Linux/Windows)
PYTHON_BIN="python3"
if ! "$PYTHON_BIN" -c "import sys" >/dev/null 2>&1; then
  PYTHON_BIN="python"
fi
if command -v cygpath >/dev/null 2>&1; then
  PY_STAGE_ROOT="$(cygpath -m "${STAGE_ROOT}")"
  PY_OUT_DIR="$(cygpath -m "${OUT_DIR}")"
else
  PY_STAGE_ROOT="${STAGE_ROOT}"
  PY_OUT_DIR="${OUT_DIR}"
fi
"$PYTHON_BIN" - "${PY_STAGE_ROOT}" "${BUNDLE_NAME}" "${PY_OUT_DIR}" "${ARCHIVE_KIND}" <<'PY'
import hashlib
import pathlib
import sys
import tarfile
import zipfile

stage_root = pathlib.Path(sys.argv[1]).resolve()
bundle_name = sys.argv[2]
out_dir = pathlib.Path(sys.argv[3]).resolve()
archive_kind = sys.argv[4]

bundle_dir = stage_root / bundle_name
if archive_kind == "zip":
    archive_path = out_dir / f"{bundle_name}.zip"
    with zipfile.ZipFile(archive_path, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for path in sorted(bundle_dir.rglob("*")):
            if path.is_file():
                zf.write(path, path.relative_to(stage_root).as_posix())
else:
    archive_path = out_dir / f"{bundle_name}.tar.gz"
    with tarfile.open(archive_path, "w:gz") as tf:
        tf.add(bundle_dir, arcname=bundle_name)

for asset in sorted(out_dir.iterdir()):
    if asset.is_file() and not asset.name.endswith(".sha256"):
        digest = hashlib.sha256(asset.read_bytes()).hexdigest()
        sidecar = out_dir / f"{asset.name}.sha256"
        sidecar.write_text(f"{digest}  {asset.name}\n", encoding="utf-8")
        print(f"[package-release] {digest}  {asset.name}")
PY

rm -rf "${STAGE_ROOT}"
