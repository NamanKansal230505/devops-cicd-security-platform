import pytest
from app import add, divide, greet


def test_add():
    assert add(2, 3) == 5
    assert add(-1, 1) == 0


def test_divide():
    assert divide(10, 2) == 5
    with pytest.raises(ValueError):
        divide(1, 0)


def test_greet():
    assert greet("Naman") == "Hello, Naman!"
    assert greet("") == "Hello, guest!"
