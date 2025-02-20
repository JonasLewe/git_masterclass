"""Simple in-memory caching for TaskFlow."""

import time

_cache = {}
_ttls = {}
DEFAULT_TTL = 300  # 5 minutes


def get_cached(key):
    """Get a value from cache if not expired."""
    if key not in _cache:
        return None
    if key in _ttls and time.time() > _ttls[key]:
        del _cache[key]
        del _ttls[key]
        return None
    return _cache[key]


def set_cached(key, value, ttl=DEFAULT_TTL):
    """Set a value in cache with optional TTL."""
    _cache[key] = value
    if ttl:
        _ttls[key] = time.time() + ttl


def clear_cache():
    """Clear all cached values."""
    _cache.clear()
    _ttls.clear()
