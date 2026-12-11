"""Exhaustive 100%-coverage unit and docstring verification tests for ocah_precommit."""

from __future__ import annotations

import ast
import io
import pathlib
import runpy
import sys
import tempfile
import unittest
from collections.abc import Mapping, Sequence
from contextlib import redirect_stderr, redirect_stdout
from unittest import mock

import ocah_precommit
from ocah_precommit.__main__ import run_module_main
from ocah_precommit.errors import Err, HookError, HookErrorKind, Ok
from ocah_precommit.hygiene import (
    check_case_conflicts,
    check_clang_format_files,
    check_end_of_file,
    check_executables_have_shebangs,
    check_large_files,
    check_merge_conflicts,
    check_mixed_line_endings,
    check_shebang_scripts_executable,
    check_symlinks,
    check_toml_files,
    check_trailing_whitespace,
    check_yaml_files,
    detect_private_keys,
    load_toml_parser,
    load_yaml_module,
    read_bytes_safe,
    run_hygiene_hook,
)
from ocah_precommit.runner import (
    Toolchain,
    check_build,
    check_format,
    check_lint,
    check_test,
    collect_c_sources,
    default_command_runner,
    default_which,
    emit_and_exit,
    main_build,
    main_cli,
    main_format,
    main_hygiene,
    main_lint,
    main_test,
    resolve_repo_root,
    resolve_toolchain,
    run_subcommand,
)


def make_fixture_repo(base: pathlib.Path, with_git: bool = True) -> pathlib.Path:
    """Create a synthetic hybrid Dune + CMake repository tree inside `base`.

    Args:
        base: Temporary root directory.
        with_git: Whether to create `.git`, `Doxyfile`, and `README.md` markers.

    Returns:
        Constructed `base` directory path.
    """
    (base / "dune-project").write_text("(lang dune 3.17)\n", encoding="utf-8")
    (base / "CMakeLists.txt").write_text(
        "cmake_minimum_required(VERSION 3.15)\n", encoding="utf-8"
    )
    (base / "Makefile").write_text(
        "# comment mentioning git push policy\nall:\n\t@true\n", encoding="utf-8"
    )
    (base / "src" / "ffi" / "generated").mkdir(parents=True, exist_ok=True)
    (base / "tests" / "c").mkdir(parents=True, exist_ok=True)
    (base / "scripts").mkdir(parents=True, exist_ok=True)
    (base / ".github" / "workflows").mkdir(parents=True, exist_ok=True)
    (base / "src" / "ffi" / "a.c").write_text(
        "int x(void) { return 0; }\n", encoding="utf-8"
    )
    (base / "src" / "ffi" / "a.h").write_text("#define X 1\n", encoding="utf-8")
    (base / "src" / "ffi" / "note.txt").write_text("ignore\n", encoding="utf-8")
    (base / "src" / "ffi" / "generated" / "g.c").write_text(
        "int g(void) { return 0; }\n", encoding="utf-8"
    )
    (base / "tests" / "c" / "t.c").write_text(
        "int main(void) { return 0; }\n", encoding="utf-8"
    )
    (base / "scripts" / "ok.sh").write_text("#!/bin/sh\necho ok\n", encoding="utf-8")
    (base / ".github" / "workflows" / "ci.yml").write_text(
        "name: ci\n", encoding="utf-8"
    )
    if with_git:
        (base / ".git").mkdir(exist_ok=True)
        (base / "Doxyfile").write_text("PROJECT_NAME = test\n", encoding="utf-8")
        (base / "README.md").write_text("# Test\n", encoding="utf-8")
    return base


class TestDocstringCoverage(unittest.TestCase):
    """Verify 100% module, class, function, method, and argument docstrings."""

    def test_hundred_percent_python_doc_coverage(self) -> None:
        """Parse all `.py` files under `pypi_hooks/` and assert complete docstrings."""
        pkg_root = pathlib.Path(__file__).resolve().parents[1]
        py_files = sorted((pkg_root / "src").rglob("*.py")) + sorted(
            (pkg_root / "tests").rglob("*.py")
        )
        self.assertGreaterEqual(len(py_files), 5)
        for py_file in py_files:
            tree = ast.parse(py_file.read_text(encoding="utf-8"), filename=str(py_file))
            self.assertIsNotNone(
                ast.get_docstring(tree), f"Missing module docstring in {py_file}"
            )
            for node in ast.walk(tree):
                if isinstance(
                    node, (ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)
                ):
                    doc = ast.get_docstring(node)
                    self.assertIsNotNone(
                        doc, f"Missing docstring on {node.name} in {py_file}"
                    )
                    if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
                        params = [
                            a.arg
                            for a in (
                                *node.args.posonlyargs,
                                *node.args.args,
                                *node.args.kwonlyargs,
                            )
                            if a.arg not in ("self", "cls")
                        ]
                        for param in params:
                            assert doc is not None
                            self.assertIn(
                                f"{param}:",
                                doc,
                                f"Undocumented parameter '{param}' in {node.name} ({py_file})",
                            )


class TestRunnerAndHooks(unittest.TestCase):
    """Exercise every function, error path, and branch of `ocah_precommit`."""

    def test_package_metadata_which_and_error_formatting(self) -> None:
        """Verify `__version__`, `default_which`, and `HookError.format_diagnostic`."""
        self.assertEqual(ocah_precommit.__version__, "0.1.0")
        self.assertIsNotNone(default_which("python3"))
        self.assertIsNone(default_which("ocah_nonexistent_binary_xyz_999", ""))
        err = HookError(kind=HookErrorKind.FORMAT_DRIFT, operation="op", detail="bad")
        self.assertEqual(
            err.format_diagnostic(), "[ocah-precommit:format-drift] op: bad"
        )

    def test_default_command_runner_success_and_oserror(self) -> None:
        """Verify `default_command_runner` handles both valid commands and missing binaries."""
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            rc_ok = default_command_runner(
                ["python3", "-c", "raise SystemExit(0)"], root, {}
            )
            self.assertEqual(rc_ok, 0)
            rc_missing = default_command_runner(
                ["/nonexistent/binary/ocah_missing_xyz"], root, {}
            )
            self.assertEqual(rc_missing, 127)

    def test_resolve_repo_root_nested_and_missing(self) -> None:
        """Verify `resolve_repo_root` walks parents and reports missing markers."""
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            err_res = resolve_repo_root(root)
            self.assertIsInstance(err_res, Err)

            make_fixture_repo(root)
            nested = root / "src" / "ffi"
            ok_res = resolve_repo_root(nested)
            self.assertIsInstance(ok_res, Ok)
            assert isinstance(ok_res, Ok)
            self.assertEqual(ok_res.value, root.resolve())

    def test_resolve_toolchain_branches(self) -> None:
        """Verify `resolve_toolchain` handles missing cmake, PATH dune, local opam dune, and missing dune."""
        with tempfile.TemporaryDirectory() as tmp:
            root = make_fixture_repo(pathlib.Path(tmp))

            res_no_cmake = resolve_toolchain(
                root,
                base_env={"PATH": "/opt/homebrew/bin"},
                which_fn=lambda _name, _path: None,
            )
            self.assertIsInstance(res_no_cmake, Err)

            def which_direct(name: str, _path: str | None = None) -> str | None:
                """Mock lookup returning cmake and dune directly.

                Args:
                    name: Candidate executable name.
                    _path: Ignored search path.

                Returns:
                    Mock binary path if known, else `None`.
                """
                mapping = {"cmake": "/usr/bin/cmake", "dune": "/usr/bin/dune"}
                return mapping.get(name)

            res_direct = resolve_toolchain(
                root,
                base_env={
                    "PATH": "/usr/bin",
                    "DYLD_LIBRARY_PATH": "/a",
                    "LD_LIBRARY_PATH": "/b",
                },
                which_fn=which_direct,
            )
            self.assertIsInstance(res_direct, Ok)
            assert isinstance(res_direct, Ok)
            self.assertEqual(res_direct.value.dune_prefix, ["/usr/bin/dune"])
            self.assertTrue(res_direct.value.env["DYLD_LIBRARY_PATH"].endswith(":/a"))
            self.assertTrue(res_direct.value.env["LD_LIBRARY_PATH"].endswith(":/b"))

            local_bin = root / "_opam" / "opam-root" / "default" / "bin"
            local_bin.mkdir(parents=True, exist_ok=True)
            (local_bin / "dune").write_text("", encoding="utf-8")

            def which_opam_only(name: str, _path: str | None = None) -> str | None:
                """Mock lookup returning cmake and opam without global dune.

                Args:
                    name: Candidate executable name.
                    _path: Ignored search path.

                Returns:
                    Mock binary path for cmake/opam, else `None`.
                """
                mapping = {"cmake": "/usr/bin/cmake", "opam": "/usr/bin/opam"}
                return mapping.get(name)

            res_local = resolve_toolchain(root, base_env={}, which_fn=which_opam_only)
            self.assertIsInstance(res_local, Ok)
            assert isinstance(res_local, Ok)
            self.assertEqual(res_local.value.dune_prefix[0], "/usr/bin/opam")

            (local_bin / "dune").unlink()
            res_missing = resolve_toolchain(root, base_env={}, which_fn=which_opam_only)
            self.assertIsInstance(res_missing, Err)

    def test_collect_c_sources_missing_dirs(self) -> None:
        """Verify `collect_c_sources` handles absent C directories cleanly."""
        with tempfile.TemporaryDirectory() as tmp:
            self.assertEqual(collect_c_sources(pathlib.Path(tmp)), [])

    def test_check_format_all_branches(self) -> None:
        """Verify `check_format` success and every failure branch."""
        with tempfile.TemporaryDirectory() as tmp:
            root = make_fixture_repo(pathlib.Path(tmp))
            tc = Toolchain(
                repo_root=root, dune_prefix=["dune"], env={"PATH": "/usr/bin"}
            )

            def all_which(name: str, _path: str | None = None) -> str | None:
                """Return mock paths for git and clang-format.

                Args:
                    name: Executable name.
                    _path: Ignored search path.

                Returns:
                    Mock `/usr/bin/<name>` string.
                """
                return f"/usr/bin/{name}"

            self.assertIsInstance(
                check_format(tc, runner=lambda _c, _d, _e: 0, which_fn=all_which), Ok
            )

            with tempfile.TemporaryDirectory() as minimal_tmp:
                min_root = pathlib.Path(minimal_tmp)
                (min_root / "dune-project").write_text("", encoding="utf-8")
                (min_root / "CMakeLists.txt").write_text("", encoding="utf-8")
                min_tc = Toolchain(repo_root=min_root, dune_prefix=["dune"], env={})
                self.assertIsInstance(
                    check_format(
                        min_tc,
                        runner=lambda _c, _d, _e: 0,
                        which_fn=lambda _n, _p: None,
                    ),
                    Ok,
                )

            for fail_step in (1, 2, 3, 4):
                calls = {"n": 0}

                def step_runner(
                    _cmd: Sequence[str],
                    _cwd: pathlib.Path,
                    _env: Mapping[str, str],
                    target: int = fail_step,
                    state: dict[str, int] = calls,
                ) -> int:
                    """Fail on the `target`-th command invocation.

                    Args:
                        _cmd: Ignored command list.
                        _cwd: Ignored working directory.
                        _env: Ignored environment map.
                        target: 1-based call index that should fail.
                        state: Mutable call counter dictionary.

                    Returns:
                        `1` when call index equals `target`, else `0`.
                    """
                    state["n"] += 1
                    return 1 if state["n"] == target else 0

                res = check_format(tc, runner=step_runner, which_fn=all_which)
                self.assertIsInstance(res, Err)

            res_no_cf = check_format(
                tc,
                runner=lambda _c, _d, _e: 0,
                which_fn=lambda name, _p: "/usr/bin/git" if name == "git" else None,
            )
            self.assertIsInstance(res_no_cf, Err)
            assert isinstance(res_no_cf, Err)
            self.assertEqual(res_no_cf.error.kind, HookErrorKind.TOOLCHAIN_MISSING)

    def test_check_lint_all_branches(self) -> None:
        """Verify `check_lint` success, optional doxygen/README, and every failure branch."""
        with tempfile.TemporaryDirectory() as tmp:
            root = make_fixture_repo(pathlib.Path(tmp), with_git=True)
            tc = Toolchain(
                repo_root=root, dune_prefix=["dune"], env={"PATH": "/usr/bin"}
            )

            self.assertIsInstance(
                check_lint(
                    tc,
                    runner=lambda _c, _d, _e: 0,
                    which_fn=lambda name, _p: f"/usr/bin/{name}",
                ),
                Ok,
            )

            for fail_step in (1, 2, 3, 4, 5):
                calls = {"n": 0}

                def step_runner(
                    _cmd: Sequence[str],
                    _cwd: pathlib.Path,
                    _env: Mapping[str, str],
                    target: int = fail_step,
                    state: dict[str, int] = calls,
                ) -> int:
                    """Fail on the `target`-th lint command invocation.

                    Args:
                        _cmd: Ignored command list.
                        _cwd: Ignored working directory.
                        _env: Ignored environment map.
                        target: 1-based call index that should fail.
                        state: Mutable call counter dictionary.

                    Returns:
                        `1` when call index equals `target`, else `0`.
                    """
                    state["n"] += 1
                    return 1 if state["n"] == target else 0

                res = check_lint(
                    tc,
                    runner=step_runner,
                    which_fn=lambda name, _p: f"/usr/bin/{name}",
                )
                self.assertIsInstance(res, Err)

            dox_sig_state = {"dox_calls": 0}

            def transient_sigbus_runner(
                cmd: Sequence[str],
                _cwd: pathlib.Path,
                _env: Mapping[str, str],
            ) -> int:
                """Simulate transient macOS Doxygen 1.18 ASLR `SIGBUS` (`-10`) on first call.

                Args:
                    cmd: Executed command vector.
                    _cwd: Ignored working directory.
                    _env: Ignored environment map.

                Returns:
                    `-10` on first Doxygen invocation, then `0`.
                """
                if cmd and cmd[0].endswith("doxygen"):
                    dox_sig_state["dox_calls"] += 1
                    return -10 if dox_sig_state["dox_calls"] == 1 else 0
                return 0

            self.assertIsInstance(
                check_lint(
                    tc,
                    runner=transient_sigbus_runner,
                    which_fn=lambda name, _p: f"/usr/bin/{name}",
                ),
                Ok,
            )
            self.assertEqual(dox_sig_state["dox_calls"], 2)

            def persistent_sigbus_runner(
                cmd: Sequence[str],
                _cwd: pathlib.Path,
                _env: Mapping[str, str],
            ) -> int:
                """Simulate persistent signal crash (`-10`) across all Doxygen retries.

                Args:
                    cmd: Executed command vector.
                    _cwd: Ignored working directory.
                    _env: Ignored environment map.

                Returns:
                    `-10` for Doxygen invocations, else `0`.
                """
                return -10 if (cmd and cmd[0].endswith("doxygen")) else 0

            self.assertIsInstance(
                check_lint(
                    tc,
                    runner=persistent_sigbus_runner,
                    which_fn=lambda name, _p: f"/usr/bin/{name}",
                ),
                Err,
            )

            with tempfile.TemporaryDirectory() as tmp2:
                root2 = make_fixture_repo(pathlib.Path(tmp2), with_git=False)
                tc2 = Toolchain(repo_root=root2, dune_prefix=["dune"], env={})
                self.assertIsInstance(
                    check_lint(
                        tc2,
                        runner=lambda _c, _d, _e: 0,
                        which_fn=lambda _n, _p: None,
                    ),
                    Ok,
                )

    def test_check_build_and_check_test_branches(self) -> None:
        """Verify `check_build` and `check_test` success and failure branches."""
        with tempfile.TemporaryDirectory() as tmp:
            root = make_fixture_repo(pathlib.Path(tmp))
            tc = Toolchain(
                repo_root=root, dune_prefix=["dune"], env={"PATH": "/usr/bin"}
            )

            self.assertIsInstance(check_build(tc, runner=lambda _c, _d, _e: 0), Ok)
            self.assertIsInstance(check_build(tc, runner=lambda _c, _d, _e: 1), Err)

            def both_cmake(name: str, _p: str | None = None) -> str | None:
                """Return mock paths for cmake and ctest.

                Args:
                    name: Candidate binary name.
                    _p: Ignored search path.

                Returns:
                    Mock path if `cmake` or `ctest`, else `None`.
                """
                return f"/usr/bin/{name}" if name in ("cmake", "ctest") else None

            self.assertIsInstance(
                check_test(tc, runner=lambda _c, _d, _e: 0, which_fn=both_cmake), Ok
            )
            self.assertIsInstance(
                check_test(
                    tc,
                    runner=lambda _c, _d, _e: 0,
                    which_fn=both_cmake,
                    include_c_tests=True,
                ),
                Ok,
            )
            self.assertIsInstance(
                check_test(
                    tc,
                    runner=lambda _c, _d, _e: 0,
                    which_fn=lambda _n, _p: None,
                    include_c_tests=True,
                ),
                Err,
            )

            for fail_step in (1, 2, 3, 4):
                calls = {"n": 0}

                def step_runner(
                    _cmd: Sequence[str],
                    _cwd: pathlib.Path,
                    _env: Mapping[str, str],
                    target: int = fail_step,
                    state: dict[str, int] = calls,
                ) -> int:
                    """Fail on the `target`-th test command invocation.

                    Args:
                        _cmd: Ignored command list.
                        _cwd: Ignored working directory.
                        _env: Ignored environment map.
                        target: 1-based call index that should fail.
                        state: Mutable call counter dictionary.

                    Returns:
                        `1` when call index equals `target`, else `0`.
                    """
                    state["n"] += 1
                    return 1 if state["n"] == target else 0

                self.assertIsInstance(
                    check_test(
                        tc,
                        runner=step_runner,
                        which_fn=both_cmake,
                        include_c_tests=True,
                    ),
                    Err,
                )

    def test_run_subcommand_and_entrypoints(self) -> None:
        """Verify `run_subcommand`, `emit_and_exit`, `__main__`, and all CLI entrypoints."""
        self.assertIsInstance(run_subcommand("unknown"), Err)

        with tempfile.TemporaryDirectory() as tmp:
            empty = pathlib.Path(tmp)
            self.assertIsInstance(run_subcommand("format", repo_root=empty), Err)

            root = make_fixture_repo(empty)
            self.assertIsInstance(
                run_subcommand("format", repo_root=root, which_fn=lambda _n, _p: None),
                Err,
            )

            def full_which(name: str, _p: str | None = None) -> str | None:
                """Provide mock paths for all tools.

                Args:
                    name: Executable name.
                    _p: Ignored search path.

                Returns:
                    Mock `/usr/bin/<name>` string.
                """
                return f"/usr/bin/{name}"

            for sub in ("format", "lint", "build", "test", "all"):
                res = run_subcommand(
                    sub,
                    repo_root=root,
                    runner=lambda _c, _d, _e: 0,
                    which_fn=full_which,
                )
                self.assertIsInstance(res, Ok)

            res_all_fail = run_subcommand(
                "all",
                repo_root=root,
                runner=lambda cmd, _d, _e: 1 if "@install" in cmd else 0,
                which_fn=full_which,
            )
            self.assertIsInstance(res_all_fail, Err)

        out_buf = io.StringIO()
        err_buf = io.StringIO()
        with redirect_stdout(out_buf), redirect_stderr(err_buf):
            self.assertEqual(emit_and_exit(Ok(None), "unit"), 0)
            self.assertEqual(
                emit_and_exit(
                    Err(HookError(HookErrorKind.BUILD_FAILURE, "op", "err")), "unit"
                ),
                1,
            )
            self.assertEqual(main_cli([]), 2)

        with (
            mock.patch("ocah_precommit.runner.run_subcommand", return_value=Ok(None)),
            redirect_stdout(io.StringIO()),
        ):
            self.assertEqual(main_format([]), 0)
            self.assertEqual(main_lint([]), 0)
            self.assertEqual(main_build([]), 0)
            self.assertEqual(main_test([]), 0)
            self.assertEqual(main_cli(["all"]), 0)
            with mock.patch("sys.argv", ["ocah-precommit", "all"]):
                self.assertEqual(run_module_main(), 0)
        with (
            redirect_stderr(io.StringIO()),
            mock.patch("sys.argv", ["ocah-precommit"]),
        ):
            sys.modules.pop("ocah_precommit.__main__", None)
            with self.assertRaises(SystemExit) as ctx:
                runpy.run_module("ocah_precommit", run_name="__main__", alter_sys=True)
            self.assertEqual(ctx.exception.code, 2)


class TestHygieneHooks(unittest.TestCase):
    """Verify 100% of branches across `ocah_precommit.hygiene` and `main_hygiene`."""

    def test_whitespace_eof_and_line_endings(self) -> None:
        """Exercise trailing-whitespace, end-of-file-fixer, and mixed-line-ending hooks."""
        with tempfile.TemporaryDirectory() as tmp:
            base = pathlib.Path(tmp)
            missing = base / "nonexistent.txt"
            empty_f = base / "empty.txt"
            empty_f.write_bytes(b"")
            bin_f = base / "blob.bin"
            bin_f.write_bytes(b"\x00\x01trailing   \r\n")
            clean_f = base / "clean.txt"
            clean_f.write_bytes(b"hello\nworld\n")

            self.assertIsInstance(
                check_trailing_whitespace([missing, empty_f, bin_f, clean_f]), Ok
            )
            self.assertIsInstance(
                check_end_of_file([missing, empty_f, bin_f, clean_f]), Ok
            )
            self.assertIsInstance(
                check_mixed_line_endings([missing, empty_f, bin_f, clean_f]), Ok
            )

            bad_ws = base / "ws.txt"
            bad_ws.write_bytes(b"trailing \n")
            self.assertIsInstance(check_trailing_whitespace([bad_ws]), Err)

            bad_eof = base / "no_nl.txt"
            bad_eof.write_bytes(b"no newline")
            self.assertIsInstance(check_end_of_file([bad_eof]), Err)

            dup_eof = base / "dup_nl.txt"
            dup_eof.write_bytes(b"two\n\n")
            self.assertIsInstance(check_end_of_file([dup_eof]), Err)

            bad_crlf = base / "crlf.txt"
            bad_crlf.write_bytes(b"line1\r\nline2\n")
            self.assertIsInstance(check_mixed_line_endings([bad_crlf]), Err)

            # Exercise IO error propagation across hygiene readers
            with mock.patch.object(
                pathlib.Path, "read_bytes", side_effect=OSError("io")
            ):
                self.assertIsInstance(read_bytes_safe(clean_f, "op"), Err)
                self.assertIsInstance(check_trailing_whitespace([clean_f]), Err)
                self.assertIsInstance(check_end_of_file([clean_f]), Err)
                self.assertIsInstance(check_mixed_line_endings([clean_f]), Err)
                self.assertIsInstance(check_merge_conflicts([clean_f]), Err)
                self.assertIsInstance(check_shebang_scripts_executable([clean_f]), Err)
                self.assertIsInstance(detect_private_keys([clean_f]), Err)

    def test_yaml_and_toml_hooks(self) -> None:
        """Exercise YAML and TOML validators with real and fallback importers."""
        with tempfile.TemporaryDirectory() as tmp:
            base = pathlib.Path(tmp)
            other = base / "skip.txt"
            other.write_text("ignored\n", encoding="utf-8")

            good_yml = base / "ok.yml"
            good_yml.write_text(
                "key: value\nurl: https://" + ("a" * 150) + "\n", encoding="utf-8"
            )
            self.assertIsInstance(check_yaml_files([other, good_yml]), Ok)

            # Without PyYAML installed
            def fail_import(_name: str) -> object:
                """Simulate missing optional module.

                Args:
                    _name: Module name.

                Returns:
                    Never returns; raises `ImportError`.
                """
                raise ImportError("missing")

            self.assertIsNone(load_yaml_module(fail_import))
            self.assertIsNone(load_toml_parser(fail_import))
            self.assertIsInstance(
                check_yaml_files([good_yml], importer=fail_import), Ok
            )

            tab_yml = base / "tab.yaml"
            tab_yml.write_text("\tbad: 1\n", encoding="utf-8")
            self.assertIsInstance(check_yaml_files([tab_yml]), Err)

            long_yml = base / "long.yml"
            long_yml.write_text("k: " + ("x" * 150) + "\n", encoding="utf-8")
            self.assertIsInstance(check_yaml_files([long_yml]), Err)

            class FakeYamlError(Exception):
                """Synthetic `yaml.YAMLError` subclass for deterministic testing."""

            class FakeYamlMod:
                """Synthetic `yaml` module stub exercising `safe_load_all`."""

                YAMLError = FakeYamlError

                @staticmethod
                def safe_load_all(text: str) -> list[object]:
                    """Validate test YAML input and reject unclosed brackets.

                    Args:
                        text: Raw YAML document text.

                    Returns:
                        Single-element parsed document list.
                    """
                    if "[unclosed" in text:
                        raise FakeYamlError("unclosed flow sequence")
                    return [text]

            def fake_yaml_import(name: str) -> object:
                """Return `FakeYamlMod` for `yaml` imports.

                Args:
                    name: Module name requested by `load_yaml_module`.

                Returns:
                    `FakeYamlMod` instance when `name == 'yaml'`.
                """
                if name == "yaml":
                    return FakeYamlMod()
                raise ImportError(name)

            class FakeTomlMod:
                """Synthetic `tomli` module stub exercising `loads`."""

                @staticmethod
                def loads(text: str) -> dict[str, object]:
                    """Validate test TOML input and reject unclosed headers.

                    Args:
                        text: Raw TOML document text.

                    Returns:
                        Empty parsed table dictionary.
                    """
                    if "[unclosed" in text:
                        raise ValueError("unclosed section header")
                    return {}

            def fake_toml_import(name: str) -> object:
                """Simulate Python <3.11 where `tomllib` is absent and `tomli` is used.

                Args:
                    name: Module name requested by `load_toml_parser`.

                Returns:
                    `FakeTomlMod` instance when `name == 'tomli'`.
                """
                if name == "tomli":
                    return FakeTomlMod()
                raise ImportError(name)

            invalid_yml = base / "invalid.yml"
            invalid_yml.write_text("a: [unclosed\n", encoding="utf-8")
            self.assertIsInstance(
                check_yaml_files([other, good_yml], importer=fake_yaml_import), Ok
            )
            self.assertIsInstance(
                check_yaml_files([invalid_yml], importer=fake_yaml_import), Err
            )
            if load_yaml_module() is not None:
                self.assertIsInstance(check_yaml_files([invalid_yml]), Err)

            good_toml = base / "pyproject.toml"
            good_toml.write_text('[project]\nname = "demo"\n', encoding="utf-8")
            self.assertIsInstance(check_toml_files([other, good_toml]), Ok)
            self.assertIsInstance(
                check_toml_files([other, good_toml], importer=fake_toml_import), Ok
            )
            self.assertIsInstance(
                check_toml_files([good_toml], importer=fail_import), Ok
            )

            bad_toml = base / "bad.toml"
            bad_toml.write_text("[unclosed\n", encoding="utf-8")
            self.assertIsInstance(check_toml_files([bad_toml]), Err)
            self.assertIsInstance(
                check_toml_files([bad_toml], importer=fake_toml_import), Err
            )
            self.assertIsInstance(
                check_toml_files([bad_toml], importer=fail_import), Err
            )

            with mock.patch.object(
                pathlib.Path, "read_bytes", side_effect=OSError("io")
            ):
                self.assertIsInstance(check_yaml_files([good_yml]), Err)
                self.assertIsInstance(check_toml_files([good_toml]), Err)

    def test_large_case_merge_shebang_symlink_key_and_clang(self) -> None:
        """Exercise remaining file hygiene checks, clang-format, and CLI dispatch."""
        with tempfile.TemporaryDirectory() as tmp:
            base = pathlib.Path(tmp)
            small = base / "small.txt"
            small.write_bytes(b"ok\n")
            big = base / "big.bin"
            big.write_bytes(b"x" * (3 * 1024))
            missing = base / "gone.txt"

            self.assertIsInstance(
                check_large_files([missing, base, small], max_kb=2), Ok
            )
            sym_skip = base / "sym_skip"
            sym_skip.symlink_to(small)
            self.assertIsInstance(check_large_files([sym_skip], max_kb=2), Ok)
            self.assertIsInstance(check_large_files([big], max_kb=2), Err)
            with mock.patch.object(pathlib.Path, "stat", side_effect=OSError("stat")):
                self.assertIsInstance(check_large_files([small]), Err)

            self.assertIsInstance(
                check_case_conflicts([pathlib.Path("a/b.ml"), pathlib.Path("a/b.mli")]),
                Ok,
            )
            self.assertIsInstance(
                check_case_conflicts(
                    [pathlib.Path("dir/File.ml"), pathlib.Path("dir/file.ml")]
                ),
                Err,
            )

            bin_f = base / "b.bin"
            bin_f.write_bytes(b"\x00<<<<<<< HEAD\n")
            self.assertIsInstance(check_merge_conflicts([missing, bin_f, small]), Ok)
            conflict = base / "conflict.ml"
            conflict.write_bytes(b"<<<<<<< HEAD\n=======\n>>>>>>> br\n")
            self.assertIsInstance(check_merge_conflicts([conflict]), Err)

            # Shebang & executable checks
            script = base / "run.sh"
            script.write_bytes(b"#!/bin/sh\necho hi\n")
            script.chmod(0o644)
            self.assertIsInstance(
                check_shebang_scripts_executable([missing, script]), Err
            )
            script.chmod(0o755)
            bin_f.chmod(0o755)
            self.assertIsInstance(check_shebang_scripts_executable([script]), Ok)
            self.assertIsInstance(
                check_executables_have_shebangs([missing, small, bin_f, script]), Ok
            )

            exec_txt = base / "plain_exec.txt"
            exec_txt.write_bytes(b"not a script\n")
            exec_txt.chmod(0o755)
            self.assertIsInstance(check_executables_have_shebangs([exec_txt]), Err)
            with mock.patch.object(
                pathlib.Path, "read_bytes", side_effect=OSError("io")
            ):
                self.assertIsInstance(check_executables_have_shebangs([exec_txt]), Err)

            empty_exec = base / "empty_exec.txt"
            empty_exec.write_bytes(b"")
            empty_exec.chmod(0o755)
            self.assertIsInstance(check_executables_have_shebangs([empty_exec]), Ok)

            # Symlinks
            good_link = base / "good_link"
            good_link.symlink_to(small)
            bad_link = base / "bad_link"
            bad_link.symlink_to(base / "missing_target")
            self.assertIsInstance(check_symlinks([good_link]), Ok)
            self.assertIsInstance(check_symlinks([bad_link]), Err)

            # Private key detection
            self.assertIsInstance(detect_private_keys([missing, small]), Ok)
            key_file = base / "id_test"
            key_file.write_bytes(b"-----BEGIN " + b"OPENSSH PRIVATE KEY-----\n")
            self.assertIsInstance(detect_private_keys([key_file]), Err)

            # clang-format hook
            c_file = base / "sample.c"
            c_file.write_text("int f(void) { return 0; }\n", encoding="utf-8")
            self.assertIsInstance(
                check_clang_format_files(
                    [small],
                    cwd=base,
                    env={},
                    runner=lambda _c, _d, _e: 0,
                    which_fn=lambda _n, _p: None,
                ),
                Ok,
            )
            self.assertIsInstance(
                check_clang_format_files(
                    [c_file],
                    cwd=base,
                    env={},
                    runner=lambda _c, _d, _e: 0,
                    which_fn=lambda _n, _p: None,
                ),
                Err,
            )
            self.assertIsInstance(
                check_clang_format_files(
                    [c_file],
                    cwd=base,
                    env={"PATH": "/usr/bin"},
                    runner=lambda _c, _d, _e: 0,
                    which_fn=lambda _n, _p: "/usr/bin/clang-format",
                ),
                Ok,
            )
            self.assertIsInstance(
                check_clang_format_files(
                    [c_file],
                    cwd=base,
                    env={"PATH": "/usr/bin"},
                    runner=lambda _c, _d, _e: 1,
                    which_fn=lambda _n, _p: "/usr/bin/clang-format",
                ),
                Err,
            )

            # run_hygiene_hook & main_hygiene / main_cli dispatch
            self.assertIsInstance(
                run_hygiene_hook(
                    "trailing-whitespace",
                    [small],
                    cwd=base,
                    env={},
                    runner=lambda _c, _d, _e: 0,
                    which_fn=lambda _n, _p: None,
                ),
                Ok,
            )
            self.assertIsInstance(
                run_hygiene_hook(
                    "clang-format",
                    [small],
                    cwd=base,
                    env={},
                    runner=lambda _c, _d, _e: 0,
                    which_fn=lambda _n, _p: None,
                ),
                Ok,
            )
            self.assertIsInstance(
                run_hygiene_hook(
                    "no-such-hook",
                    [small],
                    cwd=base,
                    env={},
                    runner=lambda _c, _d, _e: 0,
                    which_fn=lambda _n, _p: None,
                ),
                Err,
            )

            with redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()):
                self.assertEqual(main_hygiene([]), 2)
                self.assertEqual(
                    main_cli(["hygiene", "trailing-whitespace", str(small)]), 0
                )
                self.assertEqual(main_cli(["trailing-whitespace", str(small)]), 0)
