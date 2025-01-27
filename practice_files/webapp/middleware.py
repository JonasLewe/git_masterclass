"""Middleware for the TaskFlow API."""

from functools import wraps
from flask import request, jsonify
import time


# Simple in-memory rate limiter (for learning purposes)
_request_counts = {}


def rate_limit(max_requests=60, window_seconds=60):
    """Rate limiting decorator.

    Args:
        max_requests: Maximum number of requests per window.
        window_seconds: Time window in seconds.
    """
    def decorator(f):
        @wraps(f)
        def decorated_function(*args, **kwargs):
            client_ip = request.remote_addr
            now = time.time()

            if client_ip not in _request_counts:
                _request_counts[client_ip] = []

            # Remove old entries
            _request_counts[client_ip] = [
                t for t in _request_counts[client_ip]
                if now - t < window_seconds
            ]

            if len(_request_counts[client_ip]) >= max_requests:
                return jsonify({
                    "error": "Rate limit exceeded",
                    "retry_after": window_seconds,
                }), 429

            _request_counts[client_ip].append(now)
            return f(*args, **kwargs)

        return decorated_function
    return decorator


def request_logger(app):
    """Log all incoming requests."""
    @app.before_request
    def log_request():
        app.logger.debug(
            "%s %s from %s",
            request.method,
            request.path,
            request.remote_addr,
        )

    @app.after_request
    def log_response(response):
        app.logger.debug(
            "%s %s -> %s",
            request.method,
            request.path,
            response.status_code,
        )
        return response
