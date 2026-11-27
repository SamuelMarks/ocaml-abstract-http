# `ocaml-abstract-http-precommit`

PyPI-packaged `pre-commit` hooks providing deterministic **code formatting**, **static lint & 100% documentation coverage**, **hybrid Dune + CMake building**, and **OCaml 5.5 + ISO C89 test execution** where upstream PyPI pre-commit hooks do not exist for OCaml 5.5 + CMake FFI workspaces.

## Provided Console Entrypoints & Hook IDs

| Hook ID (`.pre-commit-hooks.yaml`) | Console Script | Purpose |
| :--- | :--- | :--- |
| `ocah-hygiene` | `ocah-precommit-hygiene` | Self-contained whitespace, EOF, LF, YAML, TOML, large-file, conflict, shebang, symlink, key, and `clang-format` checks. |
| `ocah-check-format` | `ocah-precommit-format` | Verifies `ocamlformat` (`dune build @fmt`), `.opam` manifest sync, and ISO C89 `clang-format --dry-run --Werror`. |
| `ocah-check-lint` | `ocah-precommit-lint` | Runs `check_lint_main.exe`, `100%` OCaml `odoc`/`check_doc_coverage_main.exe`, `doxygen`, shield drift check, and git-policy check. |
| `ocah-check-build` | `ocah-precommit-build` | Builds the CMake C89 foreign archive bundle and `dune build @all @install`. |
| `ocah-check-test` | `ocah-precommit-test` | Executes `dune runtest`, standalone ISO C89 `ctest` (`test_abi_parity` & `test_cah_ocaml_bridge`), and Python hook self-tests. |

## Local Verification

```sh
PYTHONPATH=pypi_hooks/src python3 -m unittest discover -s pypi_hooks/tests -v
```
