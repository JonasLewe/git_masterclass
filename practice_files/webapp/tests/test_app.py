"""Tests for the TaskFlow application."""

import pytest

import sys
import os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))

from webapp.app import create_app


@pytest.fixture
def client():
    """Create a test client."""
    app = create_app("testing")
    with app.test_client() as client:
        yield client


def test_health_check(client):
    """Test the health check endpoint."""
    response = client.get("/health")
    assert response.status_code == 200
    data = response.get_json()
    assert data["status"] == "healthy"


def test_list_tasks_empty(client):
    """Test listing tasks when none exist."""
    response = client.get("/api/tasks")
    assert response.status_code == 200
    data = response.get_json()
    assert data["tasks"] == []
    assert data["count"] == 0


def test_create_task(client):
    """Test creating a new task."""
    response = client.post(
        "/api/tasks",
        json={"title": "Test task", "priority": "high"},
    )
    assert response.status_code == 201


def test_create_task_without_title(client):
    """Test that creating a task without title fails."""
    response = client.post("/api/tasks", json={"priority": "high"})
    assert response.status_code == 400
