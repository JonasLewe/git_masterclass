"""Shared test configuration and fixtures."""

import pytest

import sys
import os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))

from webapp.app import create_app


@pytest.fixture
def app():
    """Create application for testing."""
    app = create_app("testing")
    return app


@pytest.fixture
def client(app):
    """Create a test client."""
    return app.test_client()


@pytest.fixture
def sample_tasks(client):
    """Create a set of sample tasks."""
    tasks = [
        {"title": "Buy groceries", "priority": "low"},
        {"title": "Write report", "priority": "high"},
        {"title": "Fix login bug", "priority": "critical"},
        {"title": "Update docs", "priority": "medium"},
    ]
    created = []
    for task_data in tasks:
        response = client.post("/api/tasks", json=task_data)
        created.append(response.get_json()["task"])
    return created
