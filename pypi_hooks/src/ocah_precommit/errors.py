"""Unified closed error enum and typed Result algebra for ocah_precommit."""

from __future__ import annotations

from dataclasses import dataclass
from enum import Enum
from typing import Generic, TypeVar, Union

T = TypeVar("T")


class HookErrorKind(Enum):
    """Closed enumeration of every failure condition in ocah_precommit."""

    INVALID_ARGUMENT = "invalid-argument"
    TOOLCHAIN_MISSING = "toolchain-missing"
    HYGIENE_FAILURE = "hygiene-failure"
    FORMAT_DRIFT = "format-drift"
    LINT_FAILURE = "lint-failure"
    BUILD_FAILURE = "build-failure"
    TEST_FAILURE = "test-failure"
    IO_FAILURE = "io-failure"


@dataclass(frozen=True)
class HookError:
    """Structured error carrying discriminant, operation label, and detail."""

    kind: HookErrorKind
    operation: str
    detail: str
    exit_code: int = 1

    def format_diagnostic(self) -> str:
        """Format this HookError into a single human-readable diagnostic line.

        Returns:
            Formatted diagnostic string prefixed with `[ocah-precommit:<kind>]`.
        """
        return f"[ocah-precommit:{self.kind.value}] {self.operation}: {self.detail}"


@dataclass(frozen=True)
class Ok(Generic[T]):
    """Successful result wrapper carrying a typed value."""

    value: T


@dataclass(frozen=True)
class Err:
    """Failed result wrapper carrying a structured HookError."""

    error: HookError


Result = Union[Ok[T], Err]
