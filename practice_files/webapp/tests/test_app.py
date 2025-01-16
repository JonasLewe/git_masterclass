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


@pytest.fixture
def sample_task(client):
    """Create and return a sample task."""
    response = client.post(
        "/api/tasks",
        json={"title": "Sample task", "priority": "high"},
    )
    return response.get_json()["task"]


class TestHealthCheck:
    def test_health_check(self, client):
        response = client.get("/health")
        assert response.status_code == 200
        data = response.get_json()
        assert data["status"] == "healthy"


class TestListTasks:
    def test_list_tasks_empty(self, client):
        response = client.get("/api/tasks")
        assert response.status_code == 200
        data = response.get_json()
        assert data["tasks"] == []
        assert data["count"] == 0

    def test_list_tasks_with_filter(self, client, sample_task):
        response = client.get("/api/tasks?priority=high")
        assert response.status_code == 200
        data = response.get_json()
        assert data["count"] == 1


class TestCreateTask:
    def test_create_task(self, client):
        response = client.post(
            "/api/tasks",
            json={"title": "Test task", "priority": "high"},
        )
        assert response.status_code == 201

    def test_create_task_without_title(self, client):
        response = client.post("/api/tasks", json={"priority": "high"})
        assert response.status_code == 400

    def test_create_task_invalid_priority(self, client):
        response = client.post(
            "/api/tasks",
            json={"title": "Test", "priority": "urgent"},
        )
        assert response.status_code == 400


class TestGetTask:
    def test_get_task(self, client, sample_task):
        response = client.get(f"/api/tasks/{sample_task['id']}")
        assert response.status_code == 200

    def test_get_task_not_found(self, client):
        response = client.get("/api/tasks/999")
        assert response.status_code == 404


class TestUpdateTask:
    def test_update_task(self, client, sample_task):
        response = client.put(
            f"/api/tasks/{sample_task['id']}",
            json={"title": "Updated title"},
        )
        assert response.status_code == 200
        data = response.get_json()
        assert data["task"]["title"] == "Updated title"

    def test_complete_task(self, client, sample_task):
        response = client.put(
            f"/api/tasks/{sample_task['id']}",
            json={"completed": True},
        )
        assert response.status_code == 200
        data = response.get_json()
        assert data["task"]["completed"] is True


class TestDeleteTask:
    def test_delete_task(self, client, sample_task):
        response = client.delete(f"/api/tasks/{sample_task['id']}")
        assert response.status_code == 200

    def test_delete_task_not_found(self, client):
        response = client.delete("/api/tasks/999")
        assert response.status_code == 404
