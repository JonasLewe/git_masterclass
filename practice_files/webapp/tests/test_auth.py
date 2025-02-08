"""Tests for authentication module."""

import sys
import os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))

from webapp.auth import hash_password, verify_password, register_user, login_user


def test_hash_and_verify():
    hashed = hash_password("secret123")
    assert verify_password("secret123", hashed)
    assert not verify_password("wrong", hashed)


def test_register_user():
    # Clear users
    from webapp import auth
    auth._users.clear()

    user = register_user("testuser", "password123")
    assert user["username"] == "testuser"


def test_login_user():
    from webapp import auth
    auth._users.clear()
    auth._sessions.clear()

    register_user("alice", "pass123")
    token = login_user("alice", "pass123")
    assert token is not None

    bad_token = login_user("alice", "wrong")
    assert bad_token is None
