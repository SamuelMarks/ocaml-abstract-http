"""PyPI pre-commit hooks for OCaml 5.5 + ISO C89 (Dune + CMake) repositories."""

from ocah_precommit.errors import Err, HookError, HookErrorKind, Ok, Result
from ocah_precommit.hygiene import HYGIENE_HOOKS, run_hygiene_hook
from ocah_precommit.runner import (
    Toolchain,
    main_build,
    main_cli,
    main_format,
    main_hygiene,
    main_lint,
    main_test,
    run_subcommand,
)

__version__ = "0.1.0"

__all__ = [
    "HYGIENE_HOOKS",
    "Err",
    "HookError",
    "HookErrorKind",
    "Ok",
    "Result",
    "Toolchain",
    "__version__",
    "main_build",
    "main_cli",
    "main_format",
    "main_hygiene",
    "main_lint",
    "main_test",
    "run_hygiene_hook",
    "run_subcommand",
]
