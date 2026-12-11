"""Self-contained file, YAML, TOML, symlink, key, and clang-format hygiene hooks."""

from __future__ import annotations

import importlib
import os
import pathlib
import stat
from collections.abc import Callable, Mapping, Sequence
from typing import Any

from ocah_precommit.errors import Err, HookError, HookErrorKind, Ok, Result

HYGIENE_HOOKS = (
    "trailing-whitespace",
    "end-of-file-fixer",
    "mixed-line-ending",
    "check-yaml",
    "check-toml",
    "check-added-large-files",
    "check-case-conflict",
    "check-merge-conflict",
    "check-executables-have-shebangs",
    "check-shebang-scripts-are-executable",
    "check-symlinks",
    "destroyed-symlinks",
    "detect-private-key",
    "clang-format",
)


def is_regular_non_symlink(path: pathlib.Path) -> bool:
    """Check whether `path` is an existing regular file and not a symbolic link.

    Args:
        path: Candidate filesystem path.

    Returns:
        `True` when `path` is a non-symlink regular file, else `False`.
    """
    return path.is_file() and not path.is_symlink()


def is_binary_bytes(raw: bytes) -> bool:
    """Heuristically detect binary blobs by checking for NUL bytes in the first 8 KiB.

    Args:
        raw: Raw file byte buffer.

    Returns:
        `True` when `\x00` appears in the initial 8192 bytes, else `False`.
    """
    return b"\x00" in raw[:8192]


def read_bytes_safe(path: pathlib.Path, operation: str) -> Result[bytes]:
    """Read raw bytes from `path`, returning `Err(HookError)` on OS failure.

    Args:
        path: Target filesystem path to read.
        operation: Hook operation name for diagnostics.

    Returns:
        `Ok(raw_bytes)` on success or `Err(HookError)` on `OSError`.
    """
    try:
        return Ok(path.read_bytes())
    except OSError as exc:
        return Err(
            HookError(
                kind=HookErrorKind.IO_FAILURE,
                operation=operation,
                detail=f"{path}: {exc}",
                exit_code=2,
            )
        )


def check_trailing_whitespace(paths: Sequence[pathlib.Path]) -> Result[None]:
    """Verify that text files contain zero trailing spaces or tabs.

    Args:
        paths: Sequence of candidate file paths.

    Returns:
        `Ok(None)` when clean, else `Err(HookError)` listing offending files/lines.
    """
    bad: list[str] = []
    for path in filter(is_regular_non_symlink, paths):
        res = read_bytes_safe(path, "trailing-whitespace")
        if isinstance(res, Err):
            return res
        if not is_binary_bytes(res.value):
            text = res.value.decode("utf-8", errors="replace")
            for line_no, line in enumerate(text.splitlines(), start=1):
                if line.endswith((" ", "\t")):
                    bad.append(f"{path}:{line_no}")
                    break
    if bad:
        return Err(
            HookError(
                kind=HookErrorKind.HYGIENE_FAILURE,
                operation="trailing-whitespace",
                detail="Trailing whitespace in " + ", ".join(bad),
            )
        )
    return Ok(None)


def check_end_of_file(paths: Sequence[pathlib.Path]) -> Result[None]:
    """Verify that non-empty text files end with a single newline (`\\n`).

    Args:
        paths: Sequence of candidate file paths.

    Returns:
        `Ok(None)` when compliant, else `Err(HookError)`.
    """
    bad: list[str] = []
    for path in filter(is_regular_non_symlink, paths):
        res = read_bytes_safe(path, "end-of-file-fixer")
        if isinstance(res, Err):
            return res
        raw = res.value
        if (
            len(raw) > 0
            and not is_binary_bytes(raw)
            and (not raw.endswith(b"\n") or raw.endswith(b"\n\n"))
        ):
            bad.append(str(path))
    if bad:
        return Err(
            HookError(
                kind=HookErrorKind.HYGIENE_FAILURE,
                operation="end-of-file-fixer",
                detail="Missing or duplicate final newline in " + ", ".join(bad),
            )
        )
    return Ok(None)


def check_mixed_line_endings(paths: Sequence[pathlib.Path]) -> Result[None]:
    """Verify that text files use strictly LF (`\\n`) line endings with zero CR (`\\r`).

    Args:
        paths: Sequence of candidate file paths.

    Returns:
        `Ok(None)` when all text files use LF, else `Err(HookError)`.
    """
    bad: list[str] = []
    for path in filter(is_regular_non_symlink, paths):
        res = read_bytes_safe(path, "mixed-line-ending")
        if isinstance(res, Err):
            return res
        if not is_binary_bytes(res.value) and b"\r" in res.value:
            bad.append(str(path))
    if bad:
        return Err(
            HookError(
                kind=HookErrorKind.HYGIENE_FAILURE,
                operation="mixed-line-ending",
                detail="CR/CRLF line endings found in " + ", ".join(bad),
            )
        )
    return Ok(None)


def load_yaml_module(
    importer: Callable[[str], Any] = importlib.import_module,
) -> Any | None:
    """Attempt to import `yaml` (`PyYAML`) dynamically without hard runtime dependency.

    Args:
        importer: Module import function (injectable for unit testing).

    Returns:
        Imported `yaml` module object or `None` if unavailable.
    """
    try:
        return importer("yaml")
    except ImportError:
        return None


def check_yaml_files(
    paths: Sequence[pathlib.Path],
    max_line_length: int = 140,
    importer: Callable[[str], Any] = importlib.import_module,
) -> Result[None]:
    """Validate YAML syntax, tab-free indentation, and maximum line length (`<= 140`).

    Args:
        paths: Sequence of `.yml` / `.yaml` file paths.
        max_line_length: Maximum allowed characters per line.
        importer: Module import callback for `PyYAML` lookup.

    Returns:
        `Ok(None)` when all YAML files are valid, else `Err(HookError)`.
    """
    yaml_mod = load_yaml_module(importer)
    for path in paths:
        if not path.is_file() or path.suffix.lower() not in (".yml", ".yaml"):
            continue
        res = read_bytes_safe(path, "check-yaml")
        if isinstance(res, Err):
            return res
        text = res.value.decode("utf-8", errors="replace")
        for line_no, line in enumerate(text.splitlines(), start=1):
            if line.startswith("\t"):
                return Err(
                    HookError(
                        kind=HookErrorKind.HYGIENE_FAILURE,
                        operation="check-yaml",
                        detail=f"{path}:{line_no}: tab character in YAML indentation",
                    )
                )
            if (
                len(line) > max_line_length
                and "http://" not in line
                and "https://" not in line
            ):
                return Err(
                    HookError(
                        kind=HookErrorKind.HYGIENE_FAILURE,
                        operation="check-yaml",
                        detail=f"{path}:{line_no}: line length {len(line)} exceeds {max_line_length}",
                    )
                )
        if yaml_mod is not None:
            yaml_err: type[BaseException] = getattr(yaml_mod, "YAMLError", ValueError)
            try:
                list(yaml_mod.safe_load_all(text))
            except (yaml_err, ValueError) as exc:
                return Err(
                    HookError(
                        kind=HookErrorKind.HYGIENE_FAILURE,
                        operation="check-yaml",
                        detail=f"{path}: invalid YAML syntax: {exc}",
                    )
                )
    return Ok(None)


def load_toml_parser(
    importer: Callable[[str], Any] = importlib.import_module,
) -> Callable[[str], Any] | None:
    """Locate `tomllib.loads` (Python 3.11+) or `tomli.loads` (Python 3.9+).

    Args:
        importer: Module import function (injectable for unit testing).

    Returns:
        Callable `loads(str)` parser or `None` if neither module is installed.
    """
    for mod_name in ("tomllib", "tomli"):
        try:
            mod = importer(mod_name)
            loads_fn: Callable[[str], Any] = mod.loads
            return loads_fn
        except ImportError:
            continue
    return None


def check_toml_files(
    paths: Sequence[pathlib.Path],
    importer: Callable[[str], Any] = importlib.import_module,
) -> Result[None]:
    """Validate TOML syntax across `.toml` files.

    Args:
        paths: Sequence of candidate file paths.
        importer: Module import callback for `tomllib` / `tomli`.

    Returns:
        `Ok(None)` when all `.toml` files parse cleanly, else `Err(HookError)`.
    """
    loads_fn = load_toml_parser(importer)
    for path in paths:
        if not path.is_file() or path.suffix.lower() != ".toml":
            continue
        res = read_bytes_safe(path, "check-toml")
        if isinstance(res, Err):
            return res
        text = res.value.decode("utf-8", errors="replace")
        if loads_fn is not None:
            try:
                loads_fn(text)
            except ValueError as exc:
                return Err(
                    HookError(
                        kind=HookErrorKind.HYGIENE_FAILURE,
                        operation="check-toml",
                        detail=f"{path}: invalid TOML syntax: {exc}",
                    )
                )
        else:
            for line_no, raw_line in enumerate(text.splitlines(), start=1):
                s = raw_line.strip()
                if s.startswith("[") and not s.endswith("]"):
                    return Err(
                        HookError(
                            kind=HookErrorKind.HYGIENE_FAILURE,
                            operation="check-toml",
                            detail=f"{path}:{line_no}: unclosed TOML section header",
                        )
                    )
    return Ok(None)


def check_large_files(
    paths: Sequence[pathlib.Path], max_kb: int = 2048
) -> Result[None]:
    """Reject files exceeding `max_kb` KiB (`2048` KiB default).

    Args:
        paths: Sequence of candidate file paths.
        max_kb: Maximum permitted file size in KiB.

    Returns:
        `Ok(None)` when all files fit within `max_kb`, else `Err(HookError)`.
    """
    limit_bytes = max_kb * 1024
    oversized: list[str] = []
    for path in paths:
        try:
            if path.is_symlink():
                continue
            st = path.stat()
        except FileNotFoundError:
            continue
        except OSError as exc:
            return Err(
                HookError(
                    kind=HookErrorKind.IO_FAILURE,
                    operation="check-added-large-files",
                    detail=f"{path}: {exc}",
                    exit_code=2,
                )
            )
        if not stat.S_ISREG(st.st_mode):
            continue
        sz = st.st_size
        if sz > limit_bytes:
            oversized.append(f"{path} ({sz // 1024} KiB > {max_kb} KiB)")
    if oversized:
        return Err(
            HookError(
                kind=HookErrorKind.HYGIENE_FAILURE,
                operation="check-added-large-files",
                detail="Oversized file(s): " + ", ".join(oversized),
            )
        )
    return Ok(None)


def check_case_conflicts(paths: Sequence[pathlib.Path]) -> Result[None]:
    """Detect case-insensitive path collisions that break macOS APFS and Windows NTFS.

    Args:
        paths: Sequence of candidate file paths.

    Returns:
        `Ok(None)` when all normalized lowercase paths are distinct, else `Err(HookError)`.
    """
    seen: dict[str, str] = {}
    conflicts: list[str] = []
    for path in paths:
        norm = path.as_posix()
        lower = norm.lower()
        prev = seen.get(lower)
        if prev is not None and prev != norm:
            conflicts.append(f"{prev} <-> {norm}")
        else:
            seen[lower] = norm
    if conflicts:
        return Err(
            HookError(
                kind=HookErrorKind.HYGIENE_FAILURE,
                operation="check-case-conflict",
                detail="Case-insensitive filename collision(s): "
                + ", ".join(conflicts),
            )
        )
    return Ok(None)


def check_merge_conflicts(paths: Sequence[pathlib.Path]) -> Result[None]:
    """Scan text files for unresolved Git merge conflict markers.

    Args:
        paths: Sequence of candidate file paths.

    Returns:
        `Ok(None)` when zero conflict markers exist, else `Err(HookError)`.
    """
    markers = (b"<<<<<<< ", b"=======", b">>>>>>> ")
    bad: list[str] = []
    for path in filter(is_regular_non_symlink, paths):
        res = read_bytes_safe(path, "check-merge-conflict")
        if isinstance(res, Err):
            return res
        if not is_binary_bytes(res.value):
            for line_no, raw_line in enumerate(res.value.splitlines(), start=1):
                if (
                    raw_line.startswith((markers[0], markers[2]))
                    or raw_line == markers[1]
                ):
                    bad.append(f"{path}:{line_no}")
                    break
    if bad:
        return Err(
            HookError(
                kind=HookErrorKind.HYGIENE_FAILURE,
                operation="check-merge-conflict",
                detail="Unresolved merge conflict marker in " + ", ".join(bad),
            )
        )
    return Ok(None)


def check_executables_have_shebangs(paths: Sequence[pathlib.Path]) -> Result[None]:
    """Ensure non-binary files marked `+x` begin with a `#!` shebang interpreter line.

    Args:
        paths: Sequence of candidate file paths.

    Returns:
        `Ok(None)` when compliant, else `Err(HookError)`.
    """
    bad: list[str] = []
    for path in filter(is_regular_non_symlink, paths):
        if os.access(path, os.X_OK):
            res = read_bytes_safe(path, "check-executables-have-shebangs")
            if isinstance(res, Err):
                return res
            raw = res.value
            if len(raw) > 0 and not is_binary_bytes(raw) and not raw.startswith(b"#!"):
                bad.append(str(path))
    if bad:
        return Err(
            HookError(
                kind=HookErrorKind.HYGIENE_FAILURE,
                operation="check-executables-have-shebangs",
                detail="Executable text file(s) missing #! shebang: " + ", ".join(bad),
            )
        )
    return Ok(None)


def check_shebang_scripts_executable(paths: Sequence[pathlib.Path]) -> Result[None]:
    """Ensure text scripts starting with `#!` have their executable permission bit set.

    Args:
        paths: Sequence of candidate file paths.

    Returns:
        `Ok(None)` when all `#!` scripts are executable, else `Err(HookError)`.
    """
    bad: list[str] = []
    for path in filter(is_regular_non_symlink, paths):
        res = read_bytes_safe(path, "check-shebang-scripts-are-executable")
        if isinstance(res, Err):
            return res
        if res.value.startswith(b"#!") and not os.access(path, os.X_OK):
            bad.append(str(path))
    if bad:
        return Err(
            HookError(
                kind=HookErrorKind.HYGIENE_FAILURE,
                operation="check-shebang-scripts-are-executable",
                detail="Script(s) with #! missing +x permission: " + ", ".join(bad),
            )
        )
    return Ok(None)


def check_symlinks(paths: Sequence[pathlib.Path]) -> Result[None]:
    """Verify that any symbolic links point to existing targets.

    Args:
        paths: Sequence of candidate file paths.

    Returns:
        `Ok(None)` when no broken symlinks exist, else `Err(HookError)`.
    """
    broken: list[str] = []
    for path in paths:
        if path.is_symlink() and not path.exists():
            broken.append(str(path))
    if broken:
        return Err(
            HookError(
                kind=HookErrorKind.HYGIENE_FAILURE,
                operation="check-symlinks",
                detail="Broken symlink(s): " + ", ".join(broken),
            )
        )
    return Ok(None)


def detect_private_keys(paths: Sequence[pathlib.Path]) -> Result[None]:
    """Scan files for accidentally committed PEM, OpenSSH, or PGP private key blocks.

    Args:
        paths: Sequence of candidate file paths.

    Returns:
        `Ok(None)` when zero private keys are detected, else `Err(HookError)`.
    """
    key_markers = (
        b"BEGIN " + b"RSA PRIVATE KEY",
        b"BEGIN " + b"DSA PRIVATE KEY",
        b"BEGIN " + b"EC PRIVATE KEY",
        b"BEGIN " + b"OPENSSH PRIVATE KEY",
        b"BEGIN " + b"PRIVATE KEY",
        b"BEGIN " + b"PGP PRIVATE KEY BLOCK",
    )
    leaked: list[str] = []
    for path in filter(is_regular_non_symlink, paths):
        res = read_bytes_safe(path, "detect-private-key")
        if isinstance(res, Err):
            return res
        if any(marker in res.value for marker in key_markers):
            leaked.append(str(path))
    if leaked:
        return Err(
            HookError(
                kind=HookErrorKind.HYGIENE_FAILURE,
                operation="detect-private-key",
                detail="Private key material detected in " + ", ".join(leaked),
            )
        )
    return Ok(None)


def check_clang_format_files(
    paths: Sequence[pathlib.Path],
    cwd: pathlib.Path,
    env: Mapping[str, str],
    runner: Callable[[Sequence[str], pathlib.Path, Mapping[str, str]], int],
    which_fn: Callable[[str, str | None], str | None],
) -> Result[None]:
    """Run `clang-format --dry-run --Werror --style=LLVM` on C/C++ header and source files.

    Args:
        paths: Candidate `.c` / `.h` file paths.
        cwd: Repository working directory.
        env: Process environment mapping.
        runner: Subprocess execution callback.
        which_fn: Executable lookup callback.

    Returns:
        `Ok(None)` when C89 formatting matches LLVM style, else `Err(HookError)`.
    """
    c_targets = [str(p) for p in paths if p.is_file() and p.suffix in (".c", ".h")]
    if not c_targets:
        return Ok(None)
    cf_bin = which_fn("clang-format", env.get("PATH"))
    if cf_bin is None:
        return Err(
            HookError(
                kind=HookErrorKind.TOOLCHAIN_MISSING,
                operation="clang-format",
                detail="clang-format executable not found on PATH",
                exit_code=2,
            )
        )
    rc = runner([cf_bin, "--dry-run", "--Werror", "--style=LLVM", *c_targets], cwd, env)
    if rc != 0:
        return Err(
            HookError(
                kind=HookErrorKind.FORMAT_DRIFT,
                operation="clang-format",
                detail="clang-format --dry-run --Werror detected C formatting drift",
            )
        )
    return Ok(None)


def run_hygiene_hook(
    hook_id: str,
    paths: Sequence[pathlib.Path],
    cwd: pathlib.Path,
    env: Mapping[str, str],
    runner: Callable[[Sequence[str], pathlib.Path, Mapping[str, str]], int],
    which_fn: Callable[[str, str | None], str | None],
) -> Result[None]:
    """Dispatch one of the 14 static hygiene hook IDs across `paths`.

    Args:
        hook_id: Hygiene hook identifier (e.g. `trailing-whitespace`, `check-yaml`).
        paths: Target file paths supplied by `pre-commit` or `git ls-files`.
        cwd: Working directory for subprocess tools.
        env: Environment variable mapping.
        runner: Subprocess execution callback.
        which_fn: Executable lookup callback.

    Returns:
        `Ok(None)` on compliance, or `Err(HookError)` on violation/unknown hook.
    """
    dispatch: dict[str, Callable[[Sequence[pathlib.Path]], Result[None]]] = {
        "trailing-whitespace": check_trailing_whitespace,
        "end-of-file-fixer": check_end_of_file,
        "mixed-line-ending": check_mixed_line_endings,
        "check-yaml": check_yaml_files,
        "check-toml": check_toml_files,
        "check-added-large-files": check_large_files,
        "check-case-conflict": check_case_conflicts,
        "check-merge-conflict": check_merge_conflicts,
        "check-executables-have-shebangs": check_executables_have_shebangs,
        "check-shebang-scripts-are-executable": check_shebang_scripts_executable,
        "check-symlinks": check_symlinks,
        "destroyed-symlinks": check_symlinks,
        "detect-private-key": detect_private_keys,
    }
    handler = dispatch.get(hook_id)
    if handler is not None:
        return handler(paths)
    if hook_id == "clang-format":
        return check_clang_format_files(
            paths, cwd=cwd, env=env, runner=runner, which_fn=which_fn
        )
    return Err(
        HookError(
            kind=HookErrorKind.INVALID_ARGUMENT,
            operation="run_hygiene_hook",
            detail=f"Unknown hygiene hook '{hook_id}'",
            exit_code=2,
        )
    )
