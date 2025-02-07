"""Authentication module for TaskFlow."""

import hashlib
import secrets
from functools import wraps
from flask import request, jsonify


# In-memory user storage (for learning purposes)
_users = {}
_sessions = {}


def hash_password(password):
    """Hash a password using SHA-256 with salt."""
    salt = secrets.token_hex(16)
    hashed = hashlib.sha256(f"{salt}{password}".encode()).hexdigest()
    return f"{salt}:{hashed}"


def verify_password(password, stored_hash):
    """Verify a password against its stored hash."""
    salt, expected_hash = stored_hash.split(":")
    actual_hash = hashlib.sha256(f"{salt}{password}".encode()).hexdigest()
    return actual_hash == expected_hash


def register_user(username, password):
    """Register a new user."""
    if username in _users:
        raise ValueError("Username already exists")
    _users[username] = {
        "username": username,
        "password_hash": hash_password(password),
    }
    return _users[username]


def login_user(username, password):
    """Authenticate a user and create a session."""
    user = _users.get(username)
    if not user or not verify_password(password, user["password_hash"]):
        return None
    token = secrets.token_urlsafe(32)
    _sessions[token] = username
    return token


def require_auth(f):
    """Decorator to require authentication."""
    @wraps(f)
    def decorated(*args, **kwargs):
        token = request.headers.get("Authorization", "").replace("Bearer ", "")
        if not token or token not in _sessions:
            return jsonify({"error": "Authentication required"}), 401
        request.current_user = _sessions[token]
        return f(*args, **kwargs)
    return decorated
