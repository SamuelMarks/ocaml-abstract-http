"""Pre-commit hook execution engine for formatting, lint, build, and test gates."""

from __future__ import annotations

import os
import pathlib
import shutil
import subprocess
import sys
from collections.abc import Callable, Mapping, Sequence
from dataclasses import dataclass

from ocah_precommit.errors import Err, HookError, HookErrorKind, Ok, Result
from ocah_precommit.hygiene import HYGIENE_HOOKS, run_hygiene_hook


@dataclass(frozen=True)
class Toolchain:
    """Resolved Dune, OPAM, CMake, and C tooling commands for a repository."""

    repo_root: pathlib.Path
    dune_prefix: list[str]
    env: dict[str, str]


def default_which(cmd: str, search_path: str | None = None) -> str | None:
    """Locate `cmd` on `search_path` using `shutil.which` keyword `path=`.

    Args:
        cmd: Executable name to search for.
        search_path: Optional `os.pathsep`-delimited PATH override.

    Returns:
        Resolved executable path string, or `None` if not found.
    """
    return shutil.which(cmd, path=search_path)


def default_command_runner(
    cmd: Sequence[str],
    cwd: pathlib.Path,
    env: Mapping[str, str],
) -> int:
    """Execute a subprocess command without shell interpolation and return its exit code.

    Args:
        cmd: Argument vector to execute.
        cwd: Working directory for the child process.
        env: Environment variable mapping for the child process.

    Returns:
        Integer exit status code (`0` on success, non-zero on failure or OS error).
    """
    try:
        completed = subprocess.run(
            list(cmd),
            cwd=str(cwd),
            env=dict(env),
            check=False,
        )
        return int(completed.returncode)
    except OSError:
        return 127


def resolve_repo_root(
    explicit_root: pathlib.Path | None = None,
) -> Result[pathlib.Path]:
    """Locate the repository root containing `dune-project` and `CMakeLists.txt`.

    Args:
        explicit_root: Optional explicit candidate root path; defaults to `Path.cwd()`.

    Returns:
        `Ok(repo_root)` when valid, or `Err(HookError)` when markers are missing.
    """
    start = (
        explicit_root if explicit_root is not None else pathlib.Path.cwd()
    ).resolve()
    candidates = [start, *start.parents]
    for candidate in candidates:
        if (candidate / "dune-project").is_file() and (
            candidate / "CMakeLists.txt"
        ).is_file():
            return Ok(candidate)
    return Err(
        HookError(
            kind=HookErrorKind.IO_FAILURE,
            operation="resolve_repo_root",
            detail=f"Could not locate dune-project and CMakeLists.txt from {start}",
            exit_code=2,
        )
    )


def build_augmented_env(base_env: Mapping[str, str] | None = None) -> dict[str, str]:
    """Augment `PATH` with standard Homebrew and user-local binary directories.

    Args:
        base_env: Optional base environment mapping; defaults to `os.environ`.

    Returns:
        Copied environment dictionary with augmented `PATH`.
    """
    env: dict[str, str] = dict(os.environ if base_env is None else base_env)
    extra_paths = [
        "/opt/homebrew/bin",
        "/usr/local/bin",
        str(pathlib.Path.home() / ".local" / "bin"),
    ]
    existing_path = env.get("PATH", "")
    path_parts = [p for p in existing_path.split(os.pathsep) if p]
    for extra in extra_paths:
        if extra not in path_parts:
            path_parts.append(extra)
    env["PATH"] = os.pathsep.join(path_parts)
    return env


def resolve_toolchain(
    repo_root: pathlib.Path,
    base_env: Mapping[str, str] | None = None,
    which_fn: Callable[[str, str | None], str | None] = default_which,
) -> Result[Toolchain]:
    """Resolve `dune` via active PATH/OPAM switch or repo-local `_opam/opam-root`.

    Args:
        repo_root: Repository root directory.
        base_env: Optional base environment dictionary; defaults to `os.environ`.
        which_fn: Injectable executable lookup function.

    Returns:
        `Ok(Toolchain)` when `dune` and `cmake` are found, else `Err(HookError)`.
    """
    env = build_augmented_env(base_env)
    merged_path = env["PATH"]

    c_bundle_dir = str(repo_root / "build-dune-c" / "src")
    dyld_prev = env.get("DYLD_LIBRARY_PATH", "")
    ld_prev = env.get("LD_LIBRARY_PATH", "")
    env["DYLD_LIBRARY_PATH"] = (
        f"{c_bundle_dir}:{dyld_prev}" if dyld_prev else c_bundle_dir
    )
    env["LD_LIBRARY_PATH"] = f"{c_bundle_dir}:{ld_prev}" if ld_prev else c_bundle_dir

    if which_fn("cmake", merged_path) is None:
        return Err(
            HookError(
                kind=HookErrorKind.TOOLCHAIN_MISSING,
                operation="resolve_toolchain",
                detail="Required executable 'cmake' was not found on PATH",
                exit_code=2,
            )
        )

    local_opam_root = repo_root / "_opam" / "opam-root"
    local_dune = local_opam_root / "default" / "bin" / "dune"
    opam_bin = which_fn("opam", merged_path)
    dune_bin = which_fn("dune", merged_path)

    if dune_bin is not None:
        return Ok(Toolchain(repo_root=repo_root, dune_prefix=[dune_bin], env=env))
    if local_dune.is_file() and opam_bin is not None:
        return Ok(
            Toolchain(
                repo_root=repo_root,
                dune_prefix=[
                    opam_bin,
                    "exec",
                    f"--root={local_opam_root}",
                    "--switch=default",
                    "--",
                    "dune",
                ],
                env=env,
            )
        )
    return Err(
        HookError(
            kind=HookErrorKind.TOOLCHAIN_MISSING,
            operation="resolve_toolchain",
            detail="Could not find 'dune' on PATH or in _opam/opam-root/default/bin",
            exit_code=2,
        )
    )


def collect_c_sources(repo_root: pathlib.Path) -> list[str]:
    """Collect handwritten and generated ISO C89 `.c` and `.h` files for formatting checks.

    Args:
        repo_root: Repository root directory.

    Returns:
        Sorted list of relative POSIX file paths to check with `clang-format`.
    """
    rel_dirs = [
        pathlib.Path("src/ffi"),
        pathlib.Path("src/ffi/generated"),
        pathlib.Path("tests/c"),
    ]
    collected: list[str] = []
    for rel_dir in rel_dirs:
        abs_dir = repo_root / rel_dir
        if abs_dir.is_dir():
            for entry in sorted(abs_dir.iterdir()):
                if entry.is_file() and entry.suffix in (".c", ".h"):
                    collected.append(entry.relative_to(repo_root).as_posix())
    return collected


def check_format(
    tc: Toolchain,
    runner: Callable[[Sequence[str], pathlib.Path, Mapping[str, str]], int] = (
        default_command_runner
    ),
    which_fn: Callable[[str, str | None], str | None] = default_which,
) -> Result[None]:
    """Check OCaml, Dune, OPAM manifest, and ISO C89 formatting without mutating files.

    Args:
        tc: Resolved repository toolchain.
        runner: Injectable subprocess execution callback.
        which_fn: Injectable executable lookup callback.

    Returns:
        `Ok(None)` when formatting is clean, else `Err(HookError)`.
    """
    rc_fmt = runner([*tc.dune_prefix, "build", "@fmt"], tc.repo_root, tc.env)
    if rc_fmt != 0:
        return Err(
            HookError(
                kind=HookErrorKind.FORMAT_DRIFT,
                operation="check_format",
                detail="dune build @fmt detected OCaml or Dune formatting drift",
            )
        )

    rc_opam = runner(
        [
            *tc.dune_prefix,
            "build",
            "ocaml-abstract-http.opam",
            "ocaml-abstract-http-ctypes.opam",
        ],
        tc.repo_root,
        tc.env,
    )
    if rc_opam != 0:
        return Err(
            HookError(
                kind=HookErrorKind.FORMAT_DRIFT,
                operation="check_format",
                detail="Failed to build OPAM manifests from dune-project",
            )
        )

    git_bin = which_fn("git", tc.env.get("PATH"))
    if git_bin is not None and (tc.repo_root / ".git").exists():
        rc_diff = runner(
            [
                git_bin,
                "diff",
                "--exit-code",
                "--",
                "ocaml-abstract-http.opam",
                "ocaml-abstract-http-ctypes.opam",
            ],
            tc.repo_root,
            tc.env,
        )
        if rc_diff != 0:
            return Err(
                HookError(
                    kind=HookErrorKind.FORMAT_DRIFT,
                    operation="check_format",
                    detail="Generated .opam files are out of sync with dune-project",
                )
            )

    c_files = collect_c_sources(tc.repo_root)
    clang_fmt = which_fn("clang-format", tc.env.get("PATH"))
    if c_files:
        if clang_fmt is None:
            return Err(
                HookError(
                    kind=HookErrorKind.TOOLCHAIN_MISSING,
                    operation="check_format",
                    detail="clang-format is required to verify ISO C89 formatting",
                    exit_code=2,
                )
            )
        rc_cf = runner(
            [clang_fmt, "--dry-run", "--Werror", "--style=LLVM", *c_files],
            tc.repo_root,
            tc.env,
        )
        if rc_cf != 0:
            return Err(
                HookError(
                    kind=HookErrorKind.FORMAT_DRIFT,
                    operation="check_format",
                    detail="clang-format --dry-run --Werror detected C89 formatting drift",
                )
            )
    return Ok(None)


def check_lint(
    tc: Toolchain,
    runner: Callable[[Sequence[str], pathlib.Path, Mapping[str, str]], int] = (
        default_command_runner
    ),
    which_fn: Callable[[str, str | None], str | None] = default_which,
) -> Result[None]:
    """Run static strong-typing lint, 100% doc coverage, and shield drift checks.

    Args:
        tc: Resolved repository toolchain.
        runner: Injectable subprocess execution callback.
        which_fn: Injectable executable lookup callback.

    Returns:
        `Ok(None)` when all lint and documentation gates pass, else `Err(HookError)`.
    """
    rc_odoc = runner([*tc.dune_prefix, "build", "@doc"], tc.repo_root, tc.env)
    if rc_odoc != 0:
        return Err(
            HookError(
                kind=HookErrorKind.LINT_FAILURE,
                operation="check_lint",
                detail="dune build @doc (odoc fatal warnings) failed",
            )
        )

    doxygen_bin = which_fn("doxygen", tc.env.get("PATH"))
    if doxygen_bin is not None and (tc.repo_root / "Doxyfile").is_file():
        rc_dox = 1
        for _attempt in range(5):
            shutil.rmtree(tc.repo_root / "docs" / "doxygen", ignore_errors=True)
            (tc.repo_root / "docs" / "doxygen").mkdir(parents=True, exist_ok=True)
            rc_dox = runner([doxygen_bin, "Doxyfile"], tc.repo_root, tc.env)
            if rc_dox == 0 or (0 < rc_dox < 128):
                break
        if rc_dox != 0:
            return Err(
                HookError(
                    kind=HookErrorKind.LINT_FAILURE,
                    operation="check_lint",
                    detail="doxygen Doxyfile reported undocumented C89 items",
                )
            )

    rc_doc_cov = runner(
        [
            *tc.dune_prefix,
            "exec",
            "tools/check_doc_coverage_main.exe",
            "--",
            "lib",
            "lib_ctypes",
            "tools",
            "test",
        ],
        tc.repo_root,
        tc.env,
    )
    if rc_doc_cov != 0:
        return Err(
            HookError(
                kind=HookErrorKind.LINT_FAILURE,
                operation="check_lint",
                detail="OCaml documentation coverage fell below 100.00%",
            )
        )

    rc_ast_lint = runner(
        [
            *tc.dune_prefix,
            "exec",
            "tools/check_lint_main.exe",
            "--",
            "lib",
            "lib_ctypes",
            "tools",
            "test",
        ],
        tc.repo_root,
        tc.env,
    )
    if rc_ast_lint != 0:
        return Err(
            HookError(
                kind=HookErrorKind.LINT_FAILURE,
                operation="check_lint",
                detail="check_lint_main.exe reported strong-typing or unwrap violations",
            )
        )

    if (tc.repo_root / "README.md").is_file():
        rc_shields = runner(
            [
                *tc.dune_prefix,
                "exec",
                "tools/update_shields_main.exe",
                "--",
                "--readme",
                "README.md",
                "--doc-dirs",
                "lib,lib_ctypes,tools",
                "--check",
            ],
            tc.repo_root,
            tc.env,
        )
        if rc_shields != 0:
            return Err(
                HookError(
                    kind=HookErrorKind.LINT_FAILURE,
                    operation="check_lint",
                    detail="README.md coverage shields are out of date",
                )
            )

    return Ok(None)


def check_build(
    tc: Toolchain,
    runner: Callable[[Sequence[str], pathlib.Path, Mapping[str, str]], int] = (
        default_command_runner
    ),
) -> Result[None]:
    """Build CMake C89 foreign archives and all OCaml 5.5 libraries and install targets.

    Args:
        tc: Resolved repository toolchain.
        runner: Injectable subprocess execution callback.

    Returns:
        `Ok(None)` when `@all` and `@install` build cleanly, else `Err(HookError)`.
    """
    rc_build = runner(
        [*tc.dune_prefix, "build", "@all", "@install"], tc.repo_root, tc.env
    )
    if rc_build != 0:
        return Err(
            HookError(
                kind=HookErrorKind.BUILD_FAILURE,
                operation="check_build",
                detail="dune build @all @install failed",
            )
        )
    return Ok(None)


def check_test(
    tc: Toolchain,
    runner: Callable[[Sequence[str], pathlib.Path, Mapping[str, str]], int] = (
        default_command_runner
    ),
    which_fn: Callable[[str, str | None], str | None] = default_which,
    include_c_tests: bool = False,
) -> Result[None]:
    """Execute Dune OCaml 5.5 tests and optional standalone ISO C89 CTest targets.

    Args:
        tc: Resolved repository toolchain.
        runner: Injectable subprocess execution callback.
        which_fn: Injectable executable lookup callback.
        include_c_tests: When `True`, also configure, build, and run CMake CTest targets.

    Returns:
        `Ok(None)` when requested test suites pass, else `Err(HookError)`.
    """
    rc_dune_test = runner([*tc.dune_prefix, "runtest"], tc.repo_root, tc.env)
    if rc_dune_test != 0:
        return Err(
            HookError(
                kind=HookErrorKind.TEST_FAILURE,
                operation="check_test",
                detail="dune runtest failed",
            )
        )

    if not include_c_tests:
        return Ok(None)

    cmake_bin = which_fn("cmake", tc.env.get("PATH"))
    ctest_bin = which_fn("ctest", tc.env.get("PATH"))
    if cmake_bin is None or ctest_bin is None:
        return Err(
            HookError(
                kind=HookErrorKind.TOOLCHAIN_MISSING,
                operation="check_test",
                detail="Both 'cmake' and 'ctest' are required for ISO C89 test execution",
                exit_code=2,
            )
        )

    c_test_build = tc.repo_root / "build-c-precommit"
    rc_cfg = runner(
        [
            cmake_bin,
            "-S",
            str(tc.repo_root),
            "-B",
            str(c_test_build),
            "-DCMAKE_BUILD_TYPE=Debug",
            "-DOCAH_BUILD_C_TESTS=ON",
        ],
        tc.repo_root,
        tc.env,
    )
    if rc_cfg != 0:
        return Err(
            HookError(
                kind=HookErrorKind.TEST_FAILURE,
                operation="check_test",
                detail="CMake configuration for OCAH_BUILD_C_TESTS=ON failed",
            )
        )

    rc_c_build = runner(
        [
            cmake_bin,
            "--build",
            str(c_test_build),
            "--config",
            "Debug",
            "--target",
            "test_abi_parity",
            "test_cah_ocaml_bridge",
            "--parallel",
        ],
        tc.repo_root,
        tc.env,
    )
    if rc_c_build != 0:
        return Err(
            HookError(
                kind=HookErrorKind.TEST_FAILURE,
                operation="check_test",
                detail="Failed to compile test_abi_parity or test_cah_ocaml_bridge",
            )
        )

    rc_ctest = runner(
        [
            ctest_bin,
            "--test-dir",
            str(c_test_build / "tests" / "c"),
            "-C",
            "Debug",
            "--output-on-failure",
        ],
        tc.repo_root,
        tc.env,
    )
    if rc_ctest != 0:
        return Err(
            HookError(
                kind=HookErrorKind.TEST_FAILURE,
                operation="check_test",
                detail="Standalone ISO C89 CTest suite failed",
            )
        )

    return Ok(None)


def run_subcommand(
    subcommand: str,
    repo_root: pathlib.Path | None = None,
    runner: Callable[[Sequence[str], pathlib.Path, Mapping[str, str]], int] = (
        default_command_runner
    ),
    which_fn: Callable[[str, str | None], str | None] = default_which,
    include_c_tests: bool = False,
) -> Result[None]:
    """Dispatch one of `format`, `lint`, `build`, `test`, or `all`.

    Args:
        subcommand: Subcommand identifier to execute.
        repo_root: Optional explicit repository root override.
        runner: Injectable subprocess execution callback.
        which_fn: Injectable executable lookup callback.
        include_c_tests: Whether `test` / `all` should also run standalone CMake CTest.

    Returns:
        `Ok(None)` when the requested subcommand succeeds, else `Err(HookError)`.
    """
    if subcommand not in ("format", "lint", "build", "test", "all"):
        return Err(
            HookError(
                kind=HookErrorKind.INVALID_ARGUMENT,
                operation="run_subcommand",
                detail=f"Unknown subcommand '{subcommand}'; expected format|lint|build|test|all",
                exit_code=2,
            )
        )

    root_res = resolve_repo_root(repo_root)
    if isinstance(root_res, Err):
        return root_res

    tc_res = resolve_toolchain(root_res.value, which_fn=which_fn)
    if isinstance(tc_res, Err):
        return tc_res
    tc = tc_res.value

    if subcommand == "format":
        return check_format(tc, runner=runner, which_fn=which_fn)
    if subcommand == "lint":
        return check_lint(tc, runner=runner, which_fn=which_fn)
    if subcommand == "build":
        return check_build(tc, runner=runner)
    if subcommand == "test":
        return check_test(
            tc, runner=runner, which_fn=which_fn, include_c_tests=include_c_tests
        )

    steps: tuple[Callable[[], Result[None]], ...] = (
        lambda: check_format(tc, runner=runner, which_fn=which_fn),
        lambda: check_build(tc, runner=runner),
        lambda: check_lint(tc, runner=runner, which_fn=which_fn),
        lambda: check_test(
            tc, runner=runner, which_fn=which_fn, include_c_tests=include_c_tests
        ),
    )
    for step_fn in steps:
        res = step_fn()
        if isinstance(res, Err):
            return res
    return Ok(None)


def emit_and_exit(result: Result[None], label: str) -> int:
    """Print structured status output to stdout/stderr and convert `Result` to an exit code.

    Args:
        result: Typed `Ok(None)` or `Err(HookError)` outcome.
        label: Human-readable hook phase label.

    Returns:
        Process exit code (`0` on `Ok`, `error.exit_code` on `Err`).
    """
    if isinstance(result, Ok):
        print(f"[ocah-precommit] PASS: {label}", flush=True)
        return 0
    print(result.error.format_diagnostic(), file=sys.stderr, flush=True)
    return result.error.exit_code


def main_format(argv: Sequence[str] | None = None) -> int:
    """CLI entrypoint for `ocah-precommit-format` (ignores filename positional args).

    Args:
        argv: Optional CLI argument list; pre-commit filename args are ignored.

    Returns:
        Process exit code (`0` on clean formatting).
    """
    _ = argv
    return emit_and_exit(run_subcommand("format"), "format")


def main_lint(argv: Sequence[str] | None = None) -> int:
    """CLI entrypoint for `ocah-precommit-lint`.

    Args:
        argv: Optional CLI argument list.

    Returns:
        Process exit code (`0` on passing lint and 100% doc coverage).
    """
    _ = argv
    return emit_and_exit(run_subcommand("lint"), "lint")


def main_build(argv: Sequence[str] | None = None) -> int:
    """CLI entrypoint for `ocah-precommit-build`.

    Args:
        argv: Optional CLI argument list.

    Returns:
        Process exit code (`0` on passing CMake + Dune build).
    """
    _ = argv
    return emit_and_exit(run_subcommand("build"), "build")


def main_test(argv: Sequence[str] | None = None) -> int:
    """CLI entrypoint for `ocah-precommit-test`.

    Args:
        argv: Optional CLI argument list; supports `--with-c-tests`.

    Returns:
        Process exit code (`0` on passing tests).
    """
    args = list(sys.argv[1:] if argv is None else argv)
    with_c = "--with-c-tests" in args
    return emit_and_exit(run_subcommand("test", include_c_tests=with_c), "test")


def main_hygiene(argv: Sequence[str] | None = None) -> int:
    """CLI entrypoint for `ocah-precommit-hygiene <hook-id> [files...]`.

    Args:
        argv: Optional CLI argument list (`[hook_id, *filenames]`).

    Returns:
        Process exit code (`0` when clean, non-zero on violation).
    """
    args = list(sys.argv[1:] if argv is None else argv)
    if not args:
        err = HookError(
            kind=HookErrorKind.INVALID_ARGUMENT,
            operation="main_hygiene",
            detail="Missing hygiene hook ID",
            exit_code=2,
        )
        return emit_and_exit(Err(err), "hygiene")
    hook_id = args[0]
    file_paths = [pathlib.Path(p) for p in args[1:] if not p.startswith("--")]
    env = build_augmented_env()
    res = run_hygiene_hook(
        hook_id,
        file_paths,
        cwd=pathlib.Path.cwd(),
        env=env,
        runner=default_command_runner,
        which_fn=default_which,
    )
    return emit_and_exit(res, hook_id)


def main_cli(argv: Sequence[str] | None = None) -> int:
    """Unified CLI dispatcher (`ocah-precommit <subcommand|hygiene-hook> [args...]`).

    Args:
        argv: Optional argument list excluding program name; defaults to `sys.argv[1:]`.

    Returns:
        Process exit code (`0` on success, non-zero on error).
    """
    args = list(sys.argv[1:] if argv is None else argv)
    if not args:
        err = HookError(
            kind=HookErrorKind.INVALID_ARGUMENT,
            operation="main_cli",
            detail="Missing subcommand; expected format|lint|build|test|all|<hygiene-hook>",
            exit_code=2,
        )
        return emit_and_exit(Err(err), "cli")
    sub = args[0]
    if sub == "hygiene":
        return main_hygiene(args[1:])
    if sub in HYGIENE_HOOKS:
        return main_hygiene(args)
    with_c = "--with-c-tests" in args[1:]
    return emit_and_exit(run_subcommand(sub, include_c_tests=with_c), sub)


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main_cli())  # pragma: no cover
