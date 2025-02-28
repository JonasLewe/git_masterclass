"""Health check module for TaskFlow."""

import platform


def get_health_info():
    """Get detailed health information."""
    return {
        "status": "healthy",
        "python_version": platform.python_version(),
        "platform": platform.system(),
    }
