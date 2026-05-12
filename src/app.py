"""Minimal sample application used to demonstrate CI/CD scanning."""
from __future__ import annotations


def add(a: int, b: int) -> int:
    return a + b


def divide(a: float, b: float) -> float:
    if b == 0:
        raise ValueError("division by zero")
    return a / b


def greet(name: str) -> str:
    name = (name or "guest").strip()
    return f"Hello, {name}!"


if __name__ == "__main__":
    print(greet("DevOps"))
    print("2 + 3 =", add(2, 3))
