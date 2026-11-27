"""Module entrypoint (`python -m ocah_precommit <subcommand>`)."""

from __future__ import annotations

import sys

from ocah_precommit.runner import main_cli


def run_module_main() -> int:
    """Invoke `main_cli` for `python -m ocah_precommit` execution.

    Returns:
        Exit status integer returned by `main_cli`.
    """
    return main_cli()


if __name__ == "__main__":
    sys.exit(run_module_main())
