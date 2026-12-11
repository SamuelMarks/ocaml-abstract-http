.PHONY: all bootstrap regen-ffi regen-ffi-check build test doc doc-check coverage c-coverage lint fmt fmt-check doc-shield test-shield shields clean help

export PATH := $(PATH):/opt/homebrew/bin:/usr/local/bin:$(HOME)/.local/bin

OPAM_ROOT := $(CURDIR)/_opam/opam-root
DUNE_BIN := $(OPAM_ROOT)/default/bin/dune
BISECT_BIN := $(OPAM_ROOT)/default/bin/bisect-ppx-report

ifdef OPAM_SWITCH_PREFIX
  ifneq ($(wildcard $(OPAM_SWITCH_PREFIX)/bin/dune),)
    DUNE := dune
    BISECT_REPORT := bisect-ppx-report
    ENSURE_TOOLCHAIN := @:
  endif
endif

ifndef DUNE
  DUNE := opam exec --root=$(OPAM_ROOT) --switch=default -- dune
  BISECT_REPORT := opam exec --root=$(OPAM_ROOT) --switch=default -- bisect-ppx-report
  ENSURE_TOOLCHAIN = @sh -c 'set -e; \
    if [ ! -x "$(DUNE_BIN)" ]; then \
      echo "[SETUP] Bootstrapping repo-local OPAM switch in _opam/opam-root..." >&2; \
      mkdir -p _opam; \
      if [ ! -f "$(OPAM_ROOT)/config" ]; then \
        opam init --root="$(OPAM_ROOT)" --bare --no-setup --disable-sandboxing -y; \
      fi; \
      if ! opam switch list --root="$(OPAM_ROOT)" --short 2>/dev/null | grep -qx default; then \
        opam switch create default ocaml-system --root="$(OPAM_ROOT)" --no-install -y; \
      fi; \
      opam install --root="$(OPAM_ROOT)" --switch=default dune "ocamlformat=0.30.0" odoc bisect_ppx_ng ctypes ctypes-foreign -y; \
    fi'
endif

CLEAN_COVERAGE_CMD = find . \( -path ./_opam -o -path ./.git -o -path ./build-dune-c -o -path ./build-c-cov \) -prune -o -type f -name '*.coverage' -exec rm -f {} + && rm -f coverage.xml coverage.summary

all: lint regen-ffi-check c-coverage coverage

bootstrap:
	$(ENSURE_TOOLCHAIN)

regen-ffi:
	./scripts/regen-ffi.sh

regen-ffi-check:
	@set -e; \
	TMP_SNAP="$$(mktemp -d "$${TMPDIR:-/tmp}/ocah_ffi_check.XXXXXX")"; \
	trap 'rm -rf "$$TMP_SNAP"' EXIT INT TERM; \
	cp -R lib/raw "$$TMP_SNAP/raw"; \
	cp -R lib_ctypes "$$TMP_SNAP/lib_ctypes"; \
	cp -R src/ffi/generated "$$TMP_SNAP/generated"; \
	./scripts/regen-ffi.sh; \
	diff -ru "$$TMP_SNAP/raw" lib/raw; \
	diff -ru "$$TMP_SNAP/lib_ctypes" lib_ctypes; \
	diff -ru "$$TMP_SNAP/generated" src/ffi/generated

build:
	$(ENSURE_TOOLCHAIN)
	$(DUNE) build @all

test:
	$(ENSURE_TOOLCHAIN)
	DYLD_LIBRARY_PATH="$(CURDIR)/build-dune-c/src:$${DYLD_LIBRARY_PATH:-}" LD_LIBRARY_PATH="$(CURDIR)/build-dune-c/src:$${LD_LIBRARY_PATH:-}" $(DUNE) runtest

doc:
	$(ENSURE_TOOLCHAIN)
	$(DUNE) build @doc
	@attempt=0; while :; do \
	  attempt=$$((attempt + 1)); \
	  rm -rf docs/doxygen && mkdir -p docs/doxygen; \
	  rc=0; doxygen Doxyfile || rc=$$?; \
	  if [ "$$rc" -eq 0 ]; then break; fi; \
	  if [ "$$rc" -lt 128 ] || [ "$$attempt" -ge 5 ]; then exit "$$rc"; fi; \
	done

doc-check: doc
	$(ENSURE_TOOLCHAIN)
	$(DUNE) exec tools/check_doc_coverage_main.exe -- lib lib_ctypes tools test

coverage:
	$(ENSURE_TOOLCHAIN)
	$(CLEAN_COVERAGE_CMD)
	DYLD_LIBRARY_PATH="$(CURDIR)/build-dune-c/src:$${DYLD_LIBRARY_PATH:-}" LD_LIBRARY_PATH="$(CURDIR)/build-dune-c/src:$${LD_LIBRARY_PATH:-}" $(DUNE) runtest --instrument-with bisect_ppx_ng --force
	$(BISECT_REPORT) summary --per-file --coverage-path _build/default | tee coverage.summary
	$(BISECT_REPORT) cobertura coverage.xml --coverage-path _build/default
	$(DUNE) exec tools/check_coverage_main.exe -- coverage.xml --summary coverage.summary --dirs lib,lib_ctypes,tools

c-coverage:
	./scripts/run-c-coverage.sh

lint: build doc-check fmt-check
	$(DUNE) exec tools/check_lint_main.exe -- lib lib_ctypes tools test
	clang-format --dry-run --Werror src/ffi/*.h src/ffi/*.c src/ffi/generated/*.h src/ffi/generated/*.c tests/c/*.h tests/c/*.c

fmt:
	$(ENSURE_TOOLCHAIN)
	$(DUNE) build @fmt --auto-promote
	$(DUNE) build ocaml-abstract-http.opam ocaml-abstract-http-ctypes.opam
	clang-format -i --style=LLVM src/ffi/*.h src/ffi/*.c src/ffi/generated/*.h src/ffi/generated/*.c tests/c/*.h tests/c/*.c

fmt-check:
	$(ENSURE_TOOLCHAIN)
	$(DUNE) build @fmt
	$(DUNE) build ocaml-abstract-http.opam ocaml-abstract-http-ctypes.opam

shields:
	$(ENSURE_TOOLCHAIN)
	$(DUNE) exec tools/update_shields_main.exe -- --readme README.md --doc-dirs lib,lib_ctypes,tools --coverage-xml coverage.xml --coverage-summary coverage.summary --c-coverage c_coverage.json

clean:
	rm -rf _build build-dune-c build-c-cov docs/doxygen c_coverage.json c_coverage.txt
	$(CLEAN_COVERAGE_CMD)

help:
	@echo "Targets: all bootstrap regen-ffi regen-ffi-check build test doc doc-check coverage c-coverage lint fmt fmt-check shields clean"
