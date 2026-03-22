#!/usr/bin/env bash
#
# build_repo.sh — Constructs the entire git_masterclass repository history.
#
# This script creates ~40 commits on main telling the story of building a
# Flask webapp, then creates all feature/exercise/bugfix branches with
# appropriate content, and finally sets up tags.
#
# USAGE: Run from the repo root with a clean git state.
#   cd /path/to/git_masterclass
#   bash scripts/build_repo.sh
#
set -euo pipefail

# --- Safety guard ---
if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  echo "Usage: bash scripts/build_repo.sh [--force]"
  echo ""
  echo "Rebuilds the entire git_masterclass repository history from scratch."
  echo "WARNING: This destroys ALL existing commits, branches, and tags."
  echo ""
  echo "Options:"
  echo "  --force    Skip confirmation prompt"
  echo "  --help     Show this help message"
  exit 0
fi

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_ROOT"

if [[ "${1:-}" != "--force" ]]; then
  echo "⚠  WARNING: This will destroy all existing Git history in:"
  echo "   $REPO_ROOT"
  echo ""
  read -p "Are you sure? Type 'yes' to continue: " confirm
  if [[ "$confirm" != "yes" ]]; then
    echo "Aborted."
    exit 1
  fi
fi

# Helper: commit with a specific date offset (days from epoch base)
DAY=0
commit_with_date() {
    local msg="$1"
    DAY=$((DAY + 1))
    local date="2025-01-$((DAY < 10 ? DAY : DAY))T10:00:00"
    if [ "$DAY" -lt 10 ]; then
        date="2025-01-0${DAY}T10:00:00"
    elif [ "$DAY" -lt 32 ]; then
        date="2025-01-${DAY}T10:00:00"
    elif [ "$DAY" -lt 60 ]; then
        local d=$((DAY - 31))
        if [ "$d" -lt 10 ]; then
            date="2025-02-0${d}T10:00:00"
        else
            date="2025-02-${d}T10:00:00"
        fi
    else
        local d=$((DAY - 59))
        if [ "$d" -lt 10 ]; then
            date="2025-03-0${d}T10:00:00"
        else
            date="2025-03-${d}T10:00:00"
        fi
    fi
    GIT_AUTHOR_DATE="$date" GIT_COMMITTER_DATE="$date" \
        git commit "$@" -m "$msg" --allow-empty-message 2>/dev/null || \
    GIT_AUTHOR_DATE="$date" GIT_COMMITTER_DATE="$date" \
        git commit -m "$msg"
}

echo "=== Phase 1: Building main branch commit history ==="

# --- Commit 1: Initial project structure ---
mkdir -p practice_files/webapp/tests
mkdir -p practice_files/infrastructure

cat > practice_files/webapp/__init__.py << 'PYEOF'
PYEOF

cat > practice_files/webapp/tests/__init__.py << 'PYEOF'
PYEOF

cat > README.md << 'EOF'
# TaskFlow

A lightweight task management API built with Flask.
EOF

git add README.md practice_files/webapp/__init__.py practice_files/webapp/tests/__init__.py
commit_with_date "Initial project structure"

# --- Commit 2: Add requirements.txt ---
cat > practice_files/webapp/requirements.txt << 'EOF'
flask==3.0.0
flask-sqlalchemy==3.1.1
pytest==7.4.3
EOF

git add practice_files/webapp/requirements.txt
commit_with_date "Add Python dependencies"

# --- Commit 3: Add Flask app skeleton ---
cat > practice_files/webapp/app.py << 'PYEOF'
"""TaskFlow - A lightweight task management API."""

from flask import Flask, jsonify


def create_app(config_name="development"):
    """Application factory pattern."""
    app = Flask(__name__)

    @app.route("/health")
    def health_check():
        return jsonify({"status": "healthy"})

    return app


if __name__ == "__main__":
    app = create_app()
    app.run(debug=True)
PYEOF

git add practice_files/webapp/app.py
commit_with_date "Add Flask application skeleton"

# --- Commit 4: Add configuration module ---
cat > practice_files/webapp/config.py << 'PYEOF'
"""Application configuration."""

import os


class Config:
    """Base configuration."""
    SECRET_KEY = os.environ.get("SECRET_KEY", "dev-secret-key")
    SQLALCHEMY_TRACK_MODIFICATIONS = False


class DevelopmentConfig(Config):
    """Development configuration."""
    DEBUG = True
    SQLALCHEMY_DATABASE_URI = "sqlite:///dev.db"


class TestingConfig(Config):
    """Testing configuration."""
    TESTING = True
    SQLALCHEMY_DATABASE_URI = "sqlite:///:memory:"


class ProductionConfig(Config):
    """Production configuration."""
    DEBUG = False
    SQLALCHEMY_DATABASE_URI = os.environ.get("DATABASE_URL")


config = {
    "development": DevelopmentConfig,
    "testing": TestingConfig,
    "production": ProductionConfig,
}
PYEOF

git add practice_files/webapp/config.py
commit_with_date "Add application configuration module"

# --- Commit 5: Add database models ---
cat > practice_files/webapp/models.py << 'PYEOF'
"""Database models for TaskFlow."""

from datetime import datetime


class Task:
    """Represents a task in the system."""

    def __init__(self, title, description="", priority="medium"):
        self.id = None
        self.title = title
        self.description = description
        self.priority = priority
        self.completed = False
        self.created_at = datetime.utcnow()
        self.updated_at = datetime.utcnow()

    def to_dict(self):
        """Convert task to dictionary representation."""
        return {
            "id": self.id,
            "title": self.title,
            "description": self.description,
            "priority": self.priority,
            "completed": self.completed,
            "created_at": self.created_at.isoformat(),
            "updated_at": self.updated_at.isoformat(),
        }

    def mark_complete(self):
        """Mark the task as completed."""
        self.completed = True
        self.updated_at = datetime.utcnow()

    def __repr__(self):
        status = "done" if self.completed else "pending"
        return f"<Task '{self.title}' [{status}]>"
PYEOF

git add practice_files/webapp/models.py
commit_with_date "Add Task model with serialization"

# --- Commit 6: Add utility functions ---
cat > practice_files/webapp/utils.py << 'PYEOF'
"""Utility functions for TaskFlow."""

import re
from datetime import datetime


def validate_priority(priority):
    """Validate task priority level."""
    valid_priorities = ("low", "medium", "high", "critical")
    if priority not in valid_priorities:
        raise ValueError(
            f"Invalid priority '{priority}'. "
            f"Must be one of: {', '.join(valid_priorities)}"
        )
    return priority


def slugify(text):
    """Convert text to URL-friendly slug."""
    text = text.lower().strip()
    text = re.sub(r"[^\w\s-]", "", text)
    text = re.sub(r"[-\s]+", "-", text)
    return text


def format_timestamp(dt):
    """Format a datetime object for display."""
    if dt is None:
        return "N/A"
    return dt.strftime("%Y-%m-%d %H:%M:%S")


def parse_date(date_string):
    """Parse a date string into a datetime object."""
    formats = [
        "%Y-%m-%d",
        "%Y-%m-%dT%H:%M:%S",
        "%d/%m/%Y",
    ]
    for fmt in formats:
        try:
            return datetime.strptime(date_string, fmt)
        except ValueError:
            continue
    raise ValueError(f"Unable to parse date: {date_string}")


def truncate(text, length=50):
    """Truncate text to a given length with ellipsis."""
    if len(text) <= length:
        return text
    return text[: length - 3] + "..."
PYEOF

git add practice_files/webapp/utils.py
commit_with_date "Add utility functions (validation, slugify, formatting)"

# --- Commit 7: Wire up config to app ---
cat > practice_files/webapp/app.py << 'PYEOF'
"""TaskFlow - A lightweight task management API."""

from flask import Flask, jsonify, request

from .config import config


def create_app(config_name="development"):
    """Application factory pattern."""
    app = Flask(__name__)
    app.config.from_object(config[config_name])

    @app.route("/health")
    def health_check():
        return jsonify({"status": "healthy", "version": "0.1.0"})

    @app.route("/api/tasks", methods=["GET"])
    def list_tasks():
        return jsonify({"tasks": [], "count": 0})

    @app.route("/api/tasks", methods=["POST"])
    def create_task():
        data = request.get_json()
        if not data or "title" not in data:
            return jsonify({"error": "Title is required"}), 400
        return jsonify({"message": "Task created", "task": data}), 201

    return app


if __name__ == "__main__":
    app = create_app()
    app.run(debug=True)
PYEOF

git add practice_files/webapp/app.py
commit_with_date "Wire configuration into Flask app factory"

# --- Commit 8: Add initial tests ---
cat > practice_files/webapp/tests/test_app.py << 'PYEOF'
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
PYEOF

git add practice_files/webapp/tests/test_app.py
commit_with_date "Add initial test suite for API endpoints"

# --- Commit 9: Add .gitignore ---
cat > .gitignore << 'EOF'
# Python
__pycache__/
*.py[cod]
*$py.class
*.egg-info/
dist/
build/
*.egg
.eggs/

# Virtual environments
venv/
.venv/
env/

# IDE
.vscode/
.idea/
*.swp
*.swo
*~

# OS
.DS_Store
Thumbs.db

# Database
*.db
*.sqlite3

# Environment
.env
.env.local

# Coverage
htmlcov/
.coverage
.coverage.*
coverage.xml

# pytest
.pytest_cache/
EOF

git add .gitignore
commit_with_date "Add .gitignore for Python project"

# --- Commit 10: Add Dockerfile ---
cat > practice_files/infrastructure/Dockerfile << 'DOCKERFILE'
FROM python:3.12-slim

WORKDIR /app

# Install dependencies first for better layer caching
COPY practice_files/webapp/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY practice_files/webapp/ ./webapp/

EXPOSE 5000

ENV FLASK_APP=webapp.app
ENV FLASK_ENV=production

CMD ["flask", "run", "--host=0.0.0.0"]
DOCKERFILE

git add practice_files/infrastructure/Dockerfile
commit_with_date "Add Dockerfile for containerized deployment"

# --- Commit 11: Add docker-compose ---
cat > practice_files/infrastructure/docker-compose.yml << 'EOF'
version: "3.8"

services:
  web:
    build:
      context: ../..
      dockerfile: practice_files/infrastructure/Dockerfile
    ports:
      - "5000:5000"
    environment:
      - FLASK_ENV=development
      - SECRET_KEY=change-me-in-production
      - DATABASE_URL=sqlite:///app.db
    volumes:
      - ../webapp:/app/webapp
    restart: unless-stopped

  test:
    build:
      context: ../..
      dockerfile: practice_files/infrastructure/Dockerfile
    command: pytest practice_files/webapp/tests/ -v
    environment:
      - FLASK_ENV=testing
EOF

git add practice_files/infrastructure/docker-compose.yml
commit_with_date "Add docker-compose for local development"

# --- Commit 12: Add CI pipeline ---
mkdir -p practice_files/infrastructure/.github/workflows

cat > practice_files/infrastructure/.github/workflows/ci.yml << 'EOF'
name: CI Pipeline

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        python-version: ["3.11", "3.12"]

    steps:
      - uses: actions/checkout@v4

      - name: Set up Python ${{ matrix.python-version }}
        uses: actions/setup-python@v5
        with:
          python-version: ${{ matrix.python-version }}

      - name: Install dependencies
        run: |
          python -m pip install --upgrade pip
          pip install -r practice_files/webapp/requirements.txt

      - name: Run tests
        run: |
          cd practice_files
          python -m pytest webapp/tests/ -v --tb=short

      - name: Check code style
        run: |
          pip install flake8
          flake8 practice_files/webapp/ --max-line-length=100
EOF

git add practice_files/infrastructure/.github/workflows/ci.yml
commit_with_date "Add GitHub Actions CI pipeline"

# --- Commit 13: Add Kubernetes deployment manifest ---
cat > practice_files/infrastructure/deploy.yaml << 'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: taskflow-api
  labels:
    app: taskflow
    tier: backend
spec:
  replicas: 2
  selector:
    matchLabels:
      app: taskflow
  template:
    metadata:
      labels:
        app: taskflow
        tier: backend
    spec:
      containers:
        - name: taskflow
          image: taskflow:latest
          ports:
            - containerPort: 5000
          env:
            - name: FLASK_ENV
              value: "production"
            - name: SECRET_KEY
              valueFrom:
                secretKeyRef:
                  name: taskflow-secrets
                  key: secret-key
          resources:
            requests:
              memory: "128Mi"
              cpu: "100m"
            limits:
              memory: "256Mi"
              cpu: "500m"
          readinessProbe:
            httpGet:
              path: /health
              port: 5000
            initialDelaySeconds: 5
            periodSeconds: 10
---
apiVersion: v1
kind: Service
metadata:
  name: taskflow-service
spec:
  selector:
    app: taskflow
  ports:
    - protocol: TCP
      port: 80
      targetPort: 5000
  type: ClusterIP
EOF

git add practice_files/infrastructure/deploy.yaml
commit_with_date "Add Kubernetes deployment manifest"

# --- Commit 14: Tag v0.1.0 ---
git tag -a v0.1.0 -m "v0.1.0 - Initial API with health check and task endpoints"

# --- Commit 15: Add task filtering to list endpoint ---
cat > practice_files/webapp/app.py << 'PYEOF'
"""TaskFlow - A lightweight task management API."""

from flask import Flask, jsonify, request

from .config import config
from .utils import validate_priority


def create_app(config_name="development"):
    """Application factory pattern."""
    app = Flask(__name__)
    app.config.from_object(config[config_name])

    # In-memory task storage (for learning purposes)
    tasks = []
    next_id = 1

    @app.route("/health")
    def health_check():
        return jsonify({"status": "healthy", "version": "0.2.0"})

    @app.route("/api/tasks", methods=["GET"])
    def list_tasks():
        result = tasks
        # Filter by completion status
        status = request.args.get("status")
        if status == "completed":
            result = [t for t in result if t["completed"]]
        elif status == "pending":
            result = [t for t in result if not t["completed"]]
        # Filter by priority
        priority = request.args.get("priority")
        if priority:
            result = [t for t in result if t["priority"] == priority]
        return jsonify({"tasks": result, "count": len(result)})

    @app.route("/api/tasks", methods=["POST"])
    def create_task():
        nonlocal next_id
        data = request.get_json()
        if not data or "title" not in data:
            return jsonify({"error": "Title is required"}), 400
        priority = data.get("priority", "medium")
        try:
            validate_priority(priority)
        except ValueError as e:
            return jsonify({"error": str(e)}), 400
        task = {
            "id": next_id,
            "title": data["title"],
            "description": data.get("description", ""),
            "priority": priority,
            "completed": False,
        }
        tasks.append(task)
        next_id += 1
        return jsonify({"message": "Task created", "task": task}), 201

    @app.route("/api/tasks/<int:task_id>", methods=["GET"])
    def get_task(task_id):
        task = next((t for t in tasks if t["id"] == task_id), None)
        if task is None:
            return jsonify({"error": "Task not found"}), 404
        return jsonify({"task": task})

    return app


if __name__ == "__main__":
    app = create_app()
    app.run(debug=True)
PYEOF

git add practice_files/webapp/app.py
commit_with_date "Add task filtering and in-memory storage"

# --- Commit 16: Add task update endpoint ---
cat > practice_files/webapp/app.py << 'PYEOF'
"""TaskFlow - A lightweight task management API."""

from flask import Flask, jsonify, request

from .config import config
from .utils import validate_priority


def create_app(config_name="development"):
    """Application factory pattern."""
    app = Flask(__name__)
    app.config.from_object(config[config_name])

    # In-memory task storage (for learning purposes)
    tasks = []
    next_id = 1

    @app.route("/health")
    def health_check():
        return jsonify({"status": "healthy", "version": "0.2.0"})

    @app.route("/api/tasks", methods=["GET"])
    def list_tasks():
        result = tasks
        # Filter by completion status
        status = request.args.get("status")
        if status == "completed":
            result = [t for t in result if t["completed"]]
        elif status == "pending":
            result = [t for t in result if not t["completed"]]
        # Filter by priority
        priority = request.args.get("priority")
        if priority:
            result = [t for t in result if t["priority"] == priority]
        return jsonify({"tasks": result, "count": len(result)})

    @app.route("/api/tasks", methods=["POST"])
    def create_task():
        nonlocal next_id
        data = request.get_json()
        if not data or "title" not in data:
            return jsonify({"error": "Title is required"}), 400
        priority = data.get("priority", "medium")
        try:
            validate_priority(priority)
        except ValueError as e:
            return jsonify({"error": str(e)}), 400
        task = {
            "id": next_id,
            "title": data["title"],
            "description": data.get("description", ""),
            "priority": priority,
            "completed": False,
        }
        tasks.append(task)
        next_id += 1
        return jsonify({"message": "Task created", "task": task}), 201

    @app.route("/api/tasks/<int:task_id>", methods=["GET"])
    def get_task(task_id):
        task = next((t for t in tasks if t["id"] == task_id), None)
        if task is None:
            return jsonify({"error": "Task not found"}), 404
        return jsonify({"task": task})

    @app.route("/api/tasks/<int:task_id>", methods=["PUT"])
    def update_task(task_id):
        task = next((t for t in tasks if t["id"] == task_id), None)
        if task is None:
            return jsonify({"error": "Task not found"}), 404
        data = request.get_json()
        if "title" in data:
            task["title"] = data["title"]
        if "description" in data:
            task["description"] = data["description"]
        if "priority" in data:
            try:
                validate_priority(data["priority"])
                task["priority"] = data["priority"]
            except ValueError as e:
                return jsonify({"error": str(e)}), 400
        if "completed" in data:
            task["completed"] = bool(data["completed"])
        return jsonify({"message": "Task updated", "task": task})

    @app.route("/api/tasks/<int:task_id>", methods=["DELETE"])
    def delete_task(task_id):
        nonlocal tasks
        task = next((t for t in tasks if t["id"] == task_id), None)
        if task is None:
            return jsonify({"error": "Task not found"}), 404
        tasks = [t for t in tasks if t["id"] != task_id]
        return jsonify({"message": "Task deleted"})

    return app


if __name__ == "__main__":
    app = create_app()
    app.run(debug=True)
PYEOF

git add practice_files/webapp/app.py
commit_with_date "Add update and delete task endpoints"

# --- Commit 17: Expand test suite ---
cat > practice_files/webapp/tests/test_app.py << 'PYEOF'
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
PYEOF

git add practice_files/webapp/tests/test_app.py
commit_with_date "Expand test suite with fixtures and test classes"

# --- Commit 18: Add test for utils ---
cat > practice_files/webapp/tests/test_utils.py << 'PYEOF'
"""Tests for utility functions."""

import pytest
from datetime import datetime

import sys
import os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))

from webapp.utils import validate_priority, slugify, format_timestamp, truncate, parse_date


class TestValidatePriority:
    def test_valid_priorities(self):
        for p in ("low", "medium", "high", "critical"):
            assert validate_priority(p) == p

    def test_invalid_priority(self):
        with pytest.raises(ValueError):
            validate_priority("urgent")


class TestSlugify:
    def test_basic_slug(self):
        assert slugify("Hello World") == "hello-world"

    def test_special_characters(self):
        assert slugify("Hello, World!") == "hello-world"

    def test_multiple_spaces(self):
        assert slugify("hello   world") == "hello-world"


class TestFormatTimestamp:
    def test_format_none(self):
        assert format_timestamp(None) == "N/A"

    def test_format_datetime(self):
        dt = datetime(2025, 1, 15, 10, 30, 0)
        assert format_timestamp(dt) == "2025-01-15 10:30:00"


class TestTruncate:
    def test_short_text(self):
        assert truncate("hello", 50) == "hello"

    def test_long_text(self):
        result = truncate("a" * 100, 50)
        assert len(result) == 50
        assert result.endswith("...")


class TestParseDate:
    def test_iso_format(self):
        result = parse_date("2025-01-15")
        assert result == datetime(2025, 1, 15)

    def test_invalid_format(self):
        with pytest.raises(ValueError):
            parse_date("not-a-date")
PYEOF

git add practice_files/webapp/tests/test_utils.py
commit_with_date "Add unit tests for utility functions"

# --- Commit 19: Add error handling middleware ---
cat > practice_files/webapp/errors.py << 'PYEOF'
"""Error handlers for the TaskFlow API."""

from flask import jsonify


class TaskNotFoundError(Exception):
    """Raised when a task is not found."""
    pass


class ValidationError(Exception):
    """Raised when input validation fails."""
    pass


def register_error_handlers(app):
    """Register error handlers with the Flask app."""

    @app.errorhandler(404)
    def not_found(error):
        return jsonify({"error": "Resource not found"}), 404

    @app.errorhandler(400)
    def bad_request(error):
        return jsonify({"error": "Bad request"}), 400

    @app.errorhandler(500)
    def internal_error(error):
        return jsonify({"error": "Internal server error"}), 500

    @app.errorhandler(TaskNotFoundError)
    def handle_task_not_found(error):
        return jsonify({"error": str(error)}), 404

    @app.errorhandler(ValidationError)
    def handle_validation_error(error):
        return jsonify({"error": str(error)}), 400
PYEOF

git add practice_files/webapp/errors.py
commit_with_date "Add custom error handlers and exceptions"

# --- Commit 20: Add logging configuration ---
cat > practice_files/webapp/logging_config.py << 'PYEOF'
"""Logging configuration for TaskFlow."""

import logging
import sys


def setup_logging(app):
    """Configure logging for the application."""
    log_level = logging.DEBUG if app.debug else logging.INFO

    formatter = logging.Formatter(
        "[%(asctime)s] %(levelname)s in %(module)s: %(message)s"
    )

    handler = logging.StreamHandler(sys.stdout)
    handler.setFormatter(formatter)
    handler.setLevel(log_level)

    app.logger.addHandler(handler)
    app.logger.setLevel(log_level)

    # Suppress noisy werkzeug logs in production
    if not app.debug:
        logging.getLogger("werkzeug").setLevel(logging.WARNING)

    app.logger.info("Logging configured (level=%s)", logging.getLevelName(log_level))
PYEOF

git add practice_files/webapp/logging_config.py
commit_with_date "Add logging configuration"

# --- Commit 21: Add pagination to list endpoint ---
cat > practice_files/webapp/app.py << 'PYEOF'
"""TaskFlow - A lightweight task management API."""

from flask import Flask, jsonify, request

from .config import config
from .errors import register_error_handlers
from .logging_config import setup_logging
from .utils import validate_priority


def create_app(config_name="development"):
    """Application factory pattern."""
    app = Flask(__name__)
    app.config.from_object(config[config_name])

    register_error_handlers(app)
    setup_logging(app)

    # In-memory task storage (for learning purposes)
    tasks = []
    next_id = 1

    @app.route("/health")
    def health_check():
        return jsonify({"status": "healthy", "version": "0.3.0"})

    @app.route("/api/tasks", methods=["GET"])
    def list_tasks():
        result = tasks

        # Filter by completion status
        status = request.args.get("status")
        if status == "completed":
            result = [t for t in result if t["completed"]]
        elif status == "pending":
            result = [t for t in result if not t["completed"]]

        # Filter by priority
        priority = request.args.get("priority")
        if priority:
            result = [t for t in result if t["priority"] == priority]

        # Pagination
        page = request.args.get("page", 1, type=int)
        per_page = request.args.get("per_page", 20, type=int)
        per_page = min(per_page, 100)  # Cap at 100

        total = len(result)
        start = (page - 1) * per_page
        end = start + per_page
        paginated = result[start:end]

        return jsonify({
            "tasks": paginated,
            "count": len(paginated),
            "total": total,
            "page": page,
            "per_page": per_page,
            "pages": (total + per_page - 1) // per_page if total > 0 else 0,
        })

    @app.route("/api/tasks", methods=["POST"])
    def create_task():
        nonlocal next_id
        data = request.get_json()
        if not data or "title" not in data:
            return jsonify({"error": "Title is required"}), 400

        priority = data.get("priority", "medium")
        try:
            validate_priority(priority)
        except ValueError as e:
            return jsonify({"error": str(e)}), 400

        task = {
            "id": next_id,
            "title": data["title"],
            "description": data.get("description", ""),
            "priority": priority,
            "completed": False,
        }
        tasks.append(task)
        next_id += 1
        app.logger.info("Task created: %s (id=%d)", task["title"], task["id"])
        return jsonify({"message": "Task created", "task": task}), 201

    @app.route("/api/tasks/<int:task_id>", methods=["GET"])
    def get_task(task_id):
        task = next((t for t in tasks if t["id"] == task_id), None)
        if task is None:
            return jsonify({"error": "Task not found"}), 404
        return jsonify({"task": task})

    @app.route("/api/tasks/<int:task_id>", methods=["PUT"])
    def update_task(task_id):
        task = next((t for t in tasks if t["id"] == task_id), None)
        if task is None:
            return jsonify({"error": "Task not found"}), 404

        data = request.get_json()
        if "title" in data:
            task["title"] = data["title"]
        if "description" in data:
            task["description"] = data["description"]
        if "priority" in data:
            try:
                validate_priority(data["priority"])
                task["priority"] = data["priority"]
            except ValueError as e:
                return jsonify({"error": str(e)}), 400
        if "completed" in data:
            task["completed"] = bool(data["completed"])

        return jsonify({"message": "Task updated", "task": task})

    @app.route("/api/tasks/<int:task_id>", methods=["DELETE"])
    def delete_task(task_id):
        nonlocal tasks
        task = next((t for t in tasks if t["id"] == task_id), None)
        if task is None:
            return jsonify({"error": "Task not found"}), 404
        tasks = [t for t in tasks if t["id"] != task_id]
        app.logger.info("Task deleted: id=%d", task_id)
        return jsonify({"message": "Task deleted"})

    return app


if __name__ == "__main__":
    app = create_app()
    app.run(debug=True)
PYEOF

git add practice_files/webapp/app.py
commit_with_date "Add pagination and integrate error handlers"

# --- Commit 22: Add search functionality ---
cat > practice_files/webapp/search.py << 'PYEOF'
"""Search functionality for TaskFlow."""


def search_tasks(tasks, query):
    """Search tasks by title and description.

    Args:
        tasks: List of task dictionaries.
        query: Search query string.

    Returns:
        List of matching tasks.
    """
    if not query:
        return tasks

    query = query.lower()
    results = []

    for task in tasks:
        if query in task["title"].lower():
            results.append(task)
        elif query in task.get("description", "").lower():
            results.append(task)

    return results


def sort_tasks(tasks, sort_by="id", reverse=False):
    """Sort tasks by a given field.

    Args:
        tasks: List of task dictionaries.
        sort_by: Field name to sort by.
        reverse: Sort in descending order if True.

    Returns:
        Sorted list of tasks.
    """
    valid_fields = ("id", "title", "priority", "completed")
    if sort_by not in valid_fields:
        sort_by = "id"

    priority_order = {"critical": 0, "high": 1, "medium": 2, "low": 3}

    if sort_by == "priority":
        return sorted(tasks, key=lambda t: priority_order.get(t["priority"], 99), reverse=reverse)

    return sorted(tasks, key=lambda t: t.get(sort_by, ""), reverse=reverse)
PYEOF

git add practice_files/webapp/search.py
commit_with_date "Add task search and sorting functionality"

# --- Commit 23: Update app.py to use search ---
# (Small focused commit)
cat > practice_files/webapp/app.py << 'PYEOF'
"""TaskFlow - A lightweight task management API."""

from flask import Flask, jsonify, request

from .config import config
from .errors import register_error_handlers
from .logging_config import setup_logging
from .search import search_tasks, sort_tasks
from .utils import validate_priority


def create_app(config_name="development"):
    """Application factory pattern."""
    app = Flask(__name__)
    app.config.from_object(config[config_name])

    register_error_handlers(app)
    setup_logging(app)

    # In-memory task storage (for learning purposes)
    tasks = []
    next_id = 1

    @app.route("/health")
    def health_check():
        return jsonify({"status": "healthy", "version": "0.3.0"})

    @app.route("/api/tasks", methods=["GET"])
    def list_tasks():
        result = tasks

        # Search
        query = request.args.get("q")
        if query:
            result = search_tasks(result, query)

        # Filter by completion status
        status = request.args.get("status")
        if status == "completed":
            result = [t for t in result if t["completed"]]
        elif status == "pending":
            result = [t for t in result if not t["completed"]]

        # Filter by priority
        priority = request.args.get("priority")
        if priority:
            result = [t for t in result if t["priority"] == priority]

        # Sort
        sort_by = request.args.get("sort", "id")
        sort_order = request.args.get("order", "asc")
        result = sort_tasks(result, sort_by, reverse=(sort_order == "desc"))

        # Pagination
        page = request.args.get("page", 1, type=int)
        per_page = request.args.get("per_page", 20, type=int)
        per_page = min(per_page, 100)

        total = len(result)
        start = (page - 1) * per_page
        end = start + per_page
        paginated = result[start:end]

        return jsonify({
            "tasks": paginated,
            "count": len(paginated),
            "total": total,
            "page": page,
            "per_page": per_page,
            "pages": (total + per_page - 1) // per_page if total > 0 else 0,
        })

    @app.route("/api/tasks", methods=["POST"])
    def create_task():
        nonlocal next_id
        data = request.get_json()
        if not data or "title" not in data:
            return jsonify({"error": "Title is required"}), 400

        priority = data.get("priority", "medium")
        try:
            validate_priority(priority)
        except ValueError as e:
            return jsonify({"error": str(e)}), 400

        task = {
            "id": next_id,
            "title": data["title"],
            "description": data.get("description", ""),
            "priority": priority,
            "completed": False,
        }
        tasks.append(task)
        next_id += 1
        app.logger.info("Task created: %s (id=%d)", task["title"], task["id"])
        return jsonify({"message": "Task created", "task": task}), 201

    @app.route("/api/tasks/<int:task_id>", methods=["GET"])
    def get_task(task_id):
        task = next((t for t in tasks if t["id"] == task_id), None)
        if task is None:
            return jsonify({"error": "Task not found"}), 404
        return jsonify({"task": task})

    @app.route("/api/tasks/<int:task_id>", methods=["PUT"])
    def update_task(task_id):
        task = next((t for t in tasks if t["id"] == task_id), None)
        if task is None:
            return jsonify({"error": "Task not found"}), 404

        data = request.get_json()
        if "title" in data:
            task["title"] = data["title"]
        if "description" in data:
            task["description"] = data["description"]
        if "priority" in data:
            try:
                validate_priority(data["priority"])
                task["priority"] = data["priority"]
            except ValueError as e:
                return jsonify({"error": str(e)}), 400
        if "completed" in data:
            task["completed"] = bool(data["completed"])

        return jsonify({"message": "Task updated", "task": task})

    @app.route("/api/tasks/<int:task_id>", methods=["DELETE"])
    def delete_task(task_id):
        nonlocal tasks
        task = next((t for t in tasks if t["id"] == task_id), None)
        if task is None:
            return jsonify({"error": "Task not found"}), 404
        tasks = [t for t in tasks if t["id"] != task_id]
        app.logger.info("Task deleted: id=%d", task_id)
        return jsonify({"message": "Task deleted"})

    return app


if __name__ == "__main__":
    app = create_app()
    app.run(debug=True)
PYEOF

git add practice_files/webapp/app.py
commit_with_date "Integrate search and sort into task list endpoint"

# --- Commit 24: Add bulk operations ---
cat > practice_files/webapp/bulk.py << 'PYEOF'
"""Bulk operations for TaskFlow."""


def bulk_update_tasks(tasks, task_ids, updates):
    """Apply updates to multiple tasks at once.

    Args:
        tasks: List of all task dictionaries.
        task_ids: List of task IDs to update.
        updates: Dictionary of fields to update.

    Returns:
        Tuple of (updated_tasks, not_found_ids).
    """
    updated = []
    not_found = []

    for task_id in task_ids:
        task = next((t for t in tasks if t["id"] == task_id), None)
        if task is None:
            not_found.append(task_id)
            continue

        for key, value in updates.items():
            if key in ("title", "description", "priority", "completed"):
                task[key] = value
        updated.append(task)

    return updated, not_found


def bulk_delete_tasks(tasks, task_ids):
    """Delete multiple tasks at once.

    Args:
        tasks: List of all task dictionaries.
        task_ids: List of task IDs to delete.

    Returns:
        Tuple of (remaining_tasks, deleted_count, not_found_ids).
    """
    not_found = []
    deleted = 0

    existing_ids = {t["id"] for t in tasks}
    for task_id in task_ids:
        if task_id not in existing_ids:
            not_found.append(task_id)
        else:
            deleted += 1

    remaining = [t for t in tasks if t["id"] not in set(task_ids)]
    return remaining, deleted, not_found
PYEOF

git add practice_files/webapp/bulk.py
commit_with_date "Add bulk update and delete operations"

# --- Commit 25: Add data export functionality ---
cat > practice_files/webapp/export.py << 'PYEOF'
"""Data export functionality for TaskFlow."""

import json
import csv
import io


def export_tasks_json(tasks):
    """Export tasks as a JSON string.

    Args:
        tasks: List of task dictionaries.

    Returns:
        JSON string of tasks.
    """
    return json.dumps({"tasks": tasks, "count": len(tasks)}, indent=2)


def export_tasks_csv(tasks):
    """Export tasks as a CSV string.

    Args:
        tasks: List of task dictionaries.

    Returns:
        CSV string of tasks.
    """
    if not tasks:
        return ""

    output = io.StringIO()
    fieldnames = ["id", "title", "description", "priority", "completed"]
    writer = csv.DictWriter(output, fieldnames=fieldnames, extrasaction="ignore")
    writer.writeheader()

    for task in tasks:
        writer.writerow(task)

    return output.getvalue()


def generate_report(tasks):
    """Generate a summary report of tasks.

    Args:
        tasks: List of task dictionaries.

    Returns:
        Dictionary with report data.
    """
    total = len(tasks)
    completed = sum(1 for t in tasks if t.get("completed"))
    pending = total - completed

    priority_counts = {}
    for task in tasks:
        p = task.get("priority", "unknown")
        priority_counts[p] = priority_counts.get(p, 0) + 1

    return {
        "total_tasks": total,
        "completed": completed,
        "pending": pending,
        "completion_rate": round(completed / total * 100, 1) if total > 0 else 0,
        "by_priority": priority_counts,
    }
PYEOF

git add practice_files/webapp/export.py
commit_with_date "Add JSON/CSV export and report generation"

# --- Commit 26: Update README with API documentation ---
cat > README.md << 'EOF'
# TaskFlow

A lightweight task management API built with Flask.

## Features

- Create, read, update, and delete tasks
- Filter tasks by status and priority
- Search tasks by title and description
- Sort and paginate results
- Bulk operations
- Export to JSON/CSV

## Quick Start

```bash
pip install -r practice_files/webapp/requirements.txt
cd practice_files
flask --app webapp.app run
```

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /health | Health check |
| GET | /api/tasks | List tasks (with filtering, search, pagination) |
| POST | /api/tasks | Create a new task |
| GET | /api/tasks/:id | Get a specific task |
| PUT | /api/tasks/:id | Update a task |
| DELETE | /api/tasks/:id | Delete a task |

## Running Tests

```bash
cd practice_files
python -m pytest webapp/tests/ -v
```

## Docker

```bash
cd practice_files/infrastructure
docker-compose up
```
EOF

git add README.md
commit_with_date "Update README with API documentation"

# --- Commit 27: Add input validation module ---
cat > practice_files/webapp/validators.py << 'PYEOF'
"""Input validation for TaskFlow API."""

import re


MAX_TITLE_LENGTH = 200
MAX_DESCRIPTION_LENGTH = 2000


def validate_task_input(data):
    """Validate task creation/update input.

    Args:
        data: Dictionary of task data.

    Returns:
        Tuple of (is_valid, errors).
    """
    errors = []

    if "title" in data:
        title = data["title"]
        if not isinstance(title, str) or not title.strip():
            errors.append("Title must be a non-empty string")
        elif len(title) > MAX_TITLE_LENGTH:
            errors.append(f"Title must be {MAX_TITLE_LENGTH} characters or less")

    if "description" in data:
        desc = data["description"]
        if not isinstance(desc, str):
            errors.append("Description must be a string")
        elif len(desc) > MAX_DESCRIPTION_LENGTH:
            errors.append(f"Description must be {MAX_DESCRIPTION_LENGTH} characters or less")

    if "priority" in data:
        valid = ("low", "medium", "high", "critical")
        if data["priority"] not in valid:
            errors.append(f"Priority must be one of: {', '.join(valid)}")

    if "completed" in data:
        if not isinstance(data["completed"], bool):
            errors.append("Completed must be a boolean")

    return len(errors) == 0, errors


def sanitize_string(text):
    """Remove potentially dangerous characters from input."""
    if not isinstance(text, str):
        return ""
    # Remove control characters
    text = re.sub(r"[\x00-\x08\x0b\x0c\x0e-\x1f]", "", text)
    return text.strip()
PYEOF

git add practice_files/webapp/validators.py
commit_with_date "Add input validation module"

# --- Commit 28: Add rate limiting placeholder ---
cat > practice_files/webapp/middleware.py << 'PYEOF'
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
PYEOF

git add practice_files/webapp/middleware.py
commit_with_date "Add rate limiting and request logging middleware"

# --- Commit 29: Add Makefile ---
cat > Makefile << 'EOF'
.PHONY: help test run lint clean docker-build docker-run

help: ## Show this help message
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

test: ## Run tests
	cd practice_files && python -m pytest webapp/tests/ -v

run: ## Run the development server
	cd practice_files && flask --app webapp.app run --debug

lint: ## Run linter
	flake8 practice_files/webapp/ --max-line-length=100

clean: ## Clean up generated files
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -name "*.pyc" -delete 2>/dev/null || true

docker-build: ## Build Docker image
	docker build -f practice_files/infrastructure/Dockerfile -t taskflow .

docker-run: ## Run with Docker Compose
	cd practice_files/infrastructure && docker-compose up
EOF

git add Makefile
commit_with_date "Add Makefile with common development commands"

# --- Commit 30: Add CONTRIBUTING.md for team workflow exercise ---
cat > CONTRIBUTING.md << 'EOF'
# Contributing to TaskFlow

## Branch Naming Convention

- `feature/<name>` — New features
- `bugfix/<name>` — Bug fixes
- `experiment/<name>` — Experimental changes
- `release/v<version>` — Release branches

## Commit Messages

Follow Conventional Commits:
- `feat: add user authentication`
- `fix: correct task deletion bug`
- `docs: update API documentation`
- `refactor: simplify search logic`
- `test: add missing unit tests`

## Pull Request Process

1. Create a feature branch from `main`
2. Make your changes with clear, atomic commits
3. Write or update tests as needed
4. Update documentation if relevant
5. Open a PR against `main`
6. Wait for code review and CI to pass

## Development Setup

```bash
pip install -r practice_files/webapp/requirements.txt
make test
make run
```
EOF

git add CONTRIBUTING.md
commit_with_date "Add contributing guidelines"

# --- Commit 31: Tag v0.2.0 ---
git tag -a v0.2.0 -m "v0.2.0 - Search, sorting, pagination, and bulk operations"

# --- Commit 32: Add stats endpoint ---
cat > practice_files/webapp/stats.py << 'PYEOF'
"""Statistics module for TaskFlow."""


def calculate_stats(tasks):
    """Calculate task statistics.

    Args:
        tasks: List of task dictionaries.

    Returns:
        Dictionary with statistics.
    """
    total = len(tasks)
    if total == 0:
        return {
            "total": 0,
            "completed": 0,
            "pending": 0,
            "completion_rate": 0.0,
            "by_priority": {},
        }

    completed = sum(1 for t in tasks if t.get("completed"))
    pending = total - completed

    by_priority = {}
    for task in tasks:
        p = task.get("priority", "unknown")
        if p not in by_priority:
            by_priority[p] = {"total": 0, "completed": 0}
        by_priority[p]["total"] += 1
        if task.get("completed"):
            by_priority[p]["completed"] += 1

    return {
        "total": total,
        "completed": completed,
        "pending": pending,
        "completion_rate": round(completed / total * 100, 1),
        "by_priority": by_priority,
    }
PYEOF

git add practice_files/webapp/stats.py
commit_with_date "Add task statistics module"

# --- Commit 33: Add tags/labels to tasks ---
# Modify models.py to add Category
cat > practice_files/webapp/models.py << 'PYEOF'
"""Database models for TaskFlow."""

from datetime import datetime


class Task:
    """Represents a task in the system."""

    VALID_PRIORITIES = ("low", "medium", "high", "critical")

    def __init__(self, title, description="", priority="medium"):
        self.id = None
        self.title = title
        self.description = description
        self.priority = priority
        self.completed = False
        self.tags = []
        self.created_at = datetime.utcnow()
        self.updated_at = datetime.utcnow()

    def to_dict(self):
        """Convert task to dictionary representation."""
        return {
            "id": self.id,
            "title": self.title,
            "description": self.description,
            "priority": self.priority,
            "completed": self.completed,
            "tags": self.tags,
            "created_at": self.created_at.isoformat(),
            "updated_at": self.updated_at.isoformat(),
        }

    def mark_complete(self):
        """Mark the task as completed."""
        self.completed = True
        self.updated_at = datetime.utcnow()

    def add_tag(self, tag):
        """Add a tag to the task."""
        tag = tag.lower().strip()
        if tag and tag not in self.tags:
            self.tags.append(tag)
            self.updated_at = datetime.utcnow()

    def remove_tag(self, tag):
        """Remove a tag from the task."""
        tag = tag.lower().strip()
        if tag in self.tags:
            self.tags.remove(tag)
            self.updated_at = datetime.utcnow()

    def __repr__(self):
        status = "done" if self.completed else "pending"
        return f"<Task '{self.title}' [{status}]>"


class Category:
    """Represents a task category."""

    def __init__(self, name, color="#808080"):
        self.id = None
        self.name = name
        self.color = color

    def to_dict(self):
        return {
            "id": self.id,
            "name": self.name,
            "color": self.color,
        }

    def __repr__(self):
        return f"<Category '{self.name}'>"
PYEOF

git add practice_files/webapp/models.py
commit_with_date "Add tags to Task model and Category class"

# --- Commit 34: Update deploy.yaml with resource changes ---
cat > practice_files/infrastructure/deploy.yaml << 'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: taskflow-api
  labels:
    app: taskflow
    tier: backend
    version: v0.3.0
spec:
  replicas: 3
  selector:
    matchLabels:
      app: taskflow
  strategy:
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
    type: RollingUpdate
  template:
    metadata:
      labels:
        app: taskflow
        tier: backend
    spec:
      containers:
        - name: taskflow
          image: taskflow:0.3.0
          ports:
            - containerPort: 5000
          env:
            - name: FLASK_ENV
              value: "production"
            - name: SECRET_KEY
              valueFrom:
                secretKeyRef:
                  name: taskflow-secrets
                  key: secret-key
          resources:
            requests:
              memory: "128Mi"
              cpu: "200m"
            limits:
              memory: "512Mi"
              cpu: "1000m"
          readinessProbe:
            httpGet:
              path: /health
              port: 5000
            initialDelaySeconds: 5
            periodSeconds: 10
          livenessProbe:
            httpGet:
              path: /health
              port: 5000
            initialDelaySeconds: 15
            periodSeconds: 20
---
apiVersion: v1
kind: Service
metadata:
  name: taskflow-service
spec:
  selector:
    app: taskflow
  ports:
    - protocol: TCP
      port: 80
      targetPort: 5000
  type: ClusterIP
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: taskflow-hpa
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: taskflow-api
  minReplicas: 2
  maxReplicas: 10
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
EOF

git add practice_files/infrastructure/deploy.yaml
commit_with_date "Update K8s deployment: rolling updates, HPA, liveness probes"

# --- Commit 35: Fix typo in utils.py (intentional for blame exercise) ---
cat > practice_files/webapp/utils.py << 'PYEOF'
"""Utility functions for TaskFlow."""

import re
from datetime import datetime


def validate_priority(priority):
    """Validate task priority level."""
    valid_priorities = ("low", "medium", "high", "critical")
    if priority not in valid_priorities:
        raise ValueError(
            f"Invalid priority '{priority}'. "
            f"Must be one of: {', '.join(valid_priorities)}"
        )
    return priority


def slugify(text):
    """Convert text to URL-friendly slug."""
    text = text.lower().strip()
    text = re.sub(r"[^\w\s-]", "", text)
    text = re.sub(r"[-\s]+", "-", text)
    return text


def format_timestamp(dt):
    """Format a datetime object for display."""
    if dt is None:
        return "N/A"
    return dt.strftime("%Y-%m-%d %H:%M:%S")


def parse_date(date_string):
    """Parse a date string into a datetime object."""
    formats = [
        "%Y-%m-%d",
        "%Y-%m-%dT%H:%M:%S",
        "%Y-%m-%d %H:%M:%S",
        "%d/%m/%Y",
    ]
    for fmt in formats:
        try:
            return datetime.strptime(date_string, fmt)
        except ValueError:
            continue
    raise ValueError(f"Unable to parse date: {date_string}")


def truncate(text, length=50):
    """Truncate text to a given length with ellipsis."""
    if len(text) <= length:
        return text
    return text[: length - 3] + "..."


def count_words(text):
    """Count the number of words in a text."""
    if not text:
        return 0
    return len(text.split())
PYEOF

git add practice_files/webapp/utils.py
commit_with_date "Add date format support and word count utility"

# --- Commit 36: Update CI pipeline ---
cat > practice_files/infrastructure/.github/workflows/ci.yml << 'EOF'
name: CI Pipeline

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        python-version: ["3.11", "3.12"]

    steps:
      - uses: actions/checkout@v4

      - name: Set up Python ${{ matrix.python-version }}
        uses: actions/setup-python@v5
        with:
          python-version: ${{ matrix.python-version }}

      - name: Cache pip packages
        uses: actions/cache@v4
        with:
          path: ~/.cache/pip
          key: ${{ runner.os }}-pip-${{ hashFiles('**/requirements.txt') }}

      - name: Install dependencies
        run: |
          python -m pip install --upgrade pip
          pip install -r practice_files/webapp/requirements.txt
          pip install flake8 coverage

      - name: Run tests with coverage
        run: |
          cd practice_files
          python -m pytest webapp/tests/ -v --tb=short

      - name: Check code style
        run: |
          flake8 practice_files/webapp/ --max-line-length=100 --exclude=__pycache__

  build:
    needs: test
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'

    steps:
      - uses: actions/checkout@v4

      - name: Build Docker image
        run: |
          docker build -f practice_files/infrastructure/Dockerfile -t taskflow:${{ github.sha }} .
EOF

git add practice_files/infrastructure/.github/workflows/ci.yml
commit_with_date "Update CI: add caching, coverage, and Docker build step"

# --- Commit 37: Add conftest.py ---
cat > practice_files/webapp/tests/conftest.py << 'PYEOF'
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
PYEOF

git add practice_files/webapp/tests/conftest.py
commit_with_date "Add shared test fixtures in conftest.py"

# --- Commit 38: Minor README update ---
cat >> README.md << 'EOF'

## Project Structure

```
practice_files/
├── webapp/
│   ├── app.py           # Flask application factory
│   ├── config.py        # Configuration classes
│   ├── models.py        # Data models
│   ├── utils.py         # Helper functions
│   ├── search.py        # Search & sort
│   ├── errors.py        # Error handlers
│   ├── validators.py    # Input validation
│   ├── middleware.py     # Rate limiting
│   ├── bulk.py          # Bulk operations
│   ├── export.py        # Data export
│   ├── stats.py         # Statistics
│   └── tests/           # Test suite
└── infrastructure/
    ├── Dockerfile
    ├── docker-compose.yml
    ├── deploy.yaml      # Kubernetes manifests
    └── .github/workflows/ci.yml
```
EOF

git add README.md
commit_with_date "Add project structure to README"

# --- Commit 39: Final cleanup commit on main ---
# Add a .editorconfig for consistency
cat > .editorconfig << 'EOF'
root = true

[*]
end_of_line = lf
insert_final_newline = true
charset = utf-8

[*.py]
indent_style = space
indent_size = 4

[*.{yml,yaml}]
indent_style = space
indent_size = 2

[Makefile]
indent_style = tab

[*.md]
trim_trailing_whitespace = false
EOF

git add .editorconfig
commit_with_date "Add .editorconfig for consistent formatting"

echo ""
echo "=== Main branch complete: $(git log --oneline | wc -l) commits ==="
echo ""

# --- Tag v1.0.0 will be created on the release branch ---

echo "=== Phase 2: Creating branches ==="

# ============================================================
# BRANCH: feature/user-auth (fast-forward merge exercise)
# ============================================================
git checkout -b feature/user-auth

cat > practice_files/webapp/auth.py << 'PYEOF'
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
PYEOF

git add practice_files/webapp/auth.py
commit_with_date "feat: add user authentication module"

cat > practice_files/webapp/tests/test_auth.py << 'PYEOF'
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
PYEOF

git add practice_files/webapp/tests/test_auth.py
commit_with_date "feat: add authentication tests"

git checkout main

# ============================================================
# BRANCH: feature/api-endpoints (3-way merge exercise)
# ============================================================
git checkout -b feature/api-endpoints

# Add batch endpoint
cat > practice_files/webapp/batch.py << 'PYEOF'
"""Batch API endpoints for TaskFlow."""

from flask import Blueprint, jsonify, request

batch_bp = Blueprint("batch", __name__)


@batch_bp.route("/api/batch/tasks", methods=["POST"])
def batch_create():
    """Create multiple tasks in a single request."""
    data = request.get_json()
    if not data or "tasks" not in data:
        return jsonify({"error": "Tasks array is required"}), 400

    tasks_data = data["tasks"]
    if not isinstance(tasks_data, list):
        return jsonify({"error": "Tasks must be an array"}), 400

    if len(tasks_data) > 50:
        return jsonify({"error": "Maximum 50 tasks per batch"}), 400

    created = []
    errors = []

    for i, task_data in enumerate(tasks_data):
        if "title" not in task_data:
            errors.append({"index": i, "error": "Title is required"})
            continue
        created.append(task_data)

    return jsonify({
        "created": len(created),
        "errors": errors,
        "tasks": created,
    }), 201


@batch_bp.route("/api/batch/tasks", methods=["DELETE"])
def batch_delete():
    """Delete multiple tasks by IDs."""
    data = request.get_json()
    if not data or "ids" not in data:
        return jsonify({"error": "IDs array is required"}), 400

    ids = data["ids"]
    return jsonify({"deleted": len(ids), "ids": ids})
PYEOF

git add practice_files/webapp/batch.py
commit_with_date "feat: add batch API endpoints"

# Also modify config.py (different from main — will cause 3-way merge)
cat > practice_files/webapp/config.py << 'PYEOF'
"""Application configuration."""

import os


class Config:
    """Base configuration."""
    SECRET_KEY = os.environ.get("SECRET_KEY", "dev-secret-key")
    SQLALCHEMY_TRACK_MODIFICATIONS = False
    MAX_CONTENT_LENGTH = 16 * 1024 * 1024  # 16MB max request size
    JSON_SORT_KEYS = False


class DevelopmentConfig(Config):
    """Development configuration."""
    DEBUG = True
    SQLALCHEMY_DATABASE_URI = "sqlite:///dev.db"
    RATE_LIMIT = 100  # requests per minute


class TestingConfig(Config):
    """Testing configuration."""
    TESTING = True
    SQLALCHEMY_DATABASE_URI = "sqlite:///:memory:"
    RATE_LIMIT = 1000


class ProductionConfig(Config):
    """Production configuration."""
    DEBUG = False
    SQLALCHEMY_DATABASE_URI = os.environ.get("DATABASE_URL")
    RATE_LIMIT = 60


config = {
    "development": DevelopmentConfig,
    "testing": TestingConfig,
    "production": ProductionConfig,
}
PYEOF

git add practice_files/webapp/config.py
commit_with_date "feat: add rate limit and max content length to config"

git checkout main

# ============================================================
# BRANCH: feature/database (conflicts with feature/api-endpoints on models.py)
# ============================================================
git checkout -b feature/database

# Modify models.py in a way that will conflict
cat > practice_files/webapp/models.py << 'PYEOF'
"""Database models for TaskFlow."""

from datetime import datetime


class Task:
    """Represents a task in the system."""

    VALID_PRIORITIES = ("low", "medium", "high", "critical")
    STATUS_CHOICES = ("pending", "in_progress", "completed", "archived")

    def __init__(self, title, description="", priority="medium"):
        self.id = None
        self.title = title
        self.description = description
        self.priority = priority
        self.status = "pending"
        self.completed = False
        self.tags = []
        self.assigned_to = None
        self.due_date = None
        self.created_at = datetime.utcnow()
        self.updated_at = datetime.utcnow()

    def to_dict(self):
        """Convert task to dictionary representation."""
        return {
            "id": self.id,
            "title": self.title,
            "description": self.description,
            "priority": self.priority,
            "status": self.status,
            "completed": self.completed,
            "tags": self.tags,
            "assigned_to": self.assigned_to,
            "due_date": self.due_date.isoformat() if self.due_date else None,
            "created_at": self.created_at.isoformat(),
            "updated_at": self.updated_at.isoformat(),
        }

    def mark_complete(self):
        """Mark the task as completed."""
        self.completed = True
        self.status = "completed"
        self.updated_at = datetime.utcnow()

    def assign_to(self, username):
        """Assign the task to a user."""
        self.assigned_to = username
        self.updated_at = datetime.utcnow()

    def add_tag(self, tag):
        """Add a tag to the task."""
        tag = tag.lower().strip()
        if tag and tag not in self.tags:
            self.tags.append(tag)
            self.updated_at = datetime.utcnow()

    def remove_tag(self, tag):
        """Remove a tag from the task."""
        tag = tag.lower().strip()
        if tag in self.tags:
            self.tags.remove(tag)
            self.updated_at = datetime.utcnow()

    def __repr__(self):
        status = "done" if self.completed else "pending"
        return f"<Task '{self.title}' [{status}]>"


class Category:
    """Represents a task category."""

    def __init__(self, name, color="#808080"):
        self.id = None
        self.name = name
        self.color = color

    def to_dict(self):
        return {
            "id": self.id,
            "name": self.name,
            "color": self.color,
        }

    def __repr__(self):
        return f"<Category '{self.name}'>"


class User:
    """Represents a user in the system."""

    def __init__(self, username, email):
        self.id = None
        self.username = username
        self.email = email
        self.created_at = datetime.utcnow()

    def to_dict(self):
        return {
            "id": self.id,
            "username": self.username,
            "email": self.email,
            "created_at": self.created_at.isoformat(),
        }

    def __repr__(self):
        return f"<User '{self.username}'>"
PYEOF

git add practice_files/webapp/models.py
commit_with_date "feat: add User model, status field, and task assignment"

# Also modify config.py differently (will conflict with feature/api-endpoints)
cat > practice_files/webapp/config.py << 'PYEOF'
"""Application configuration."""

import os


class Config:
    """Base configuration."""
    SECRET_KEY = os.environ.get("SECRET_KEY", "dev-secret-key")
    SQLALCHEMY_TRACK_MODIFICATIONS = False
    DATABASE_POOL_SIZE = 5


class DevelopmentConfig(Config):
    """Development configuration."""
    DEBUG = True
    SQLALCHEMY_DATABASE_URI = "sqlite:///dev.db"
    DATABASE_POOL_SIZE = 2


class TestingConfig(Config):
    """Testing configuration."""
    TESTING = True
    SQLALCHEMY_DATABASE_URI = "sqlite:///:memory:"
    DATABASE_POOL_SIZE = 1


class ProductionConfig(Config):
    """Production configuration."""
    DEBUG = False
    SQLALCHEMY_DATABASE_URI = os.environ.get("DATABASE_URL")
    DATABASE_POOL_SIZE = 20


config = {
    "development": DevelopmentConfig,
    "testing": TestingConfig,
    "production": ProductionConfig,
}
PYEOF

git add practice_files/webapp/config.py
commit_with_date "feat: add database pool configuration"

git checkout main

# ============================================================
# BRANCH: bugfix/login-fix (cherry-pick exercise)
# ============================================================
git checkout -b bugfix/login-fix

cat > practice_files/webapp/utils.py << 'PYEOF'
"""Utility functions for TaskFlow."""

import re
from datetime import datetime


def validate_priority(priority):
    """Validate task priority level."""
    valid_priorities = ("low", "medium", "high", "critical")
    if priority not in valid_priorities:
        raise ValueError(
            f"Invalid priority '{priority}'. "
            f"Must be one of: {', '.join(valid_priorities)}"
        )
    return priority


def slugify(text):
    """Convert text to URL-friendly slug."""
    text = text.lower().strip()
    text = re.sub(r"[^\w\s-]", "", text)
    text = re.sub(r"[-\s]+", "-", text)
    return text


def format_timestamp(dt):
    """Format a datetime object for display."""
    if dt is None:
        return "N/A"
    return dt.strftime("%Y-%m-%d %H:%M:%S")


def parse_date(date_string):
    """Parse a date string into a datetime object."""
    formats = [
        "%Y-%m-%d",
        "%Y-%m-%dT%H:%M:%S",
        "%Y-%m-%d %H:%M:%S",
        "%d/%m/%Y",
    ]
    for fmt in formats:
        try:
            return datetime.strptime(date_string, fmt)
        except ValueError:
            continue
    raise ValueError(f"Unable to parse date: {date_string}")


def truncate(text, length=50):
    """Truncate text to a given length with ellipsis."""
    if len(text) <= length:
        return text
    return text[: length - 3] + "..."


def count_words(text):
    """Count the number of words in a text."""
    if not text:
        return 0
    return len(text.split())


def sanitize_input(text):
    """Sanitize user input to prevent injection attacks.

    This was missing and caused a security vulnerability
    in the login form processing.
    """
    if not isinstance(text, str):
        return ""
    # Remove null bytes
    text = text.replace("\x00", "")
    # Strip leading/trailing whitespace
    text = text.strip()
    return text
PYEOF

git add practice_files/webapp/utils.py
commit_with_date "fix: add input sanitization to prevent injection in login"

git checkout main

# ============================================================
# BRANCH: experiment/refactor (messy commits to squash/rebase)
# ============================================================
git checkout -b experiment/refactor

# Messy commit 1
sed -i 's/TaskFlow - A lightweight/TaskFlow - A powerful/' practice_files/webapp/app.py
git add practice_files/webapp/app.py
commit_with_date "wip: start refactoring app"

# Messy commit 2
echo "# TODO: refactor this" >> practice_files/webapp/search.py
git add practice_files/webapp/search.py
commit_with_date "wip"

# Messy commit 3
sed -i 's/TaskFlow - A powerful/TaskFlow - A modern/' practice_files/webapp/app.py
git add practice_files/webapp/app.py
commit_with_date "oops, wrong description"

# Messy commit 4
echo "# TODO: add caching" >> practice_files/webapp/utils.py
git add practice_files/webapp/utils.py
commit_with_date "add todo comment"

# Messy commit 5
sed -i '$ d' practice_files/webapp/utils.py  # Remove the TODO we just added
git add practice_files/webapp/utils.py
commit_with_date "remove todo, will do properly"

# Messy commit 6
cat > practice_files/webapp/cache.py << 'PYEOF'
"""Simple caching for TaskFlow."""

_cache = {}

def get_cached(key):
    return _cache.get(key)

def set_cached(key, value):
    _cache[key] = value

def clear_cache():
    _cache.clear()
PYEOF
git add practice_files/webapp/cache.py
commit_with_date "add basic cache module"

# Messy commit 7
cat > practice_files/webapp/cache.py << 'PYEOF'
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
PYEOF
git add practice_files/webapp/cache.py
commit_with_date "fixup: actually implement cache with TTL"

git checkout main

# ============================================================
# BRANCH: release/v1.0 (tag exercise)
# ============================================================
git checkout -b release/v1.0

cat > CHANGELOG.md << 'EOF'
# Changelog

## [1.0.0] - 2025-02-15

### Added
- Task CRUD API endpoints
- Search and filtering
- Pagination support
- Bulk operations
- JSON/CSV export
- Rate limiting middleware
- Task statistics
- Tags and categories
- Input validation
- Kubernetes deployment manifests
- CI/CD pipeline
- Docker support

### Fixed
- Input sanitization for login

### Changed
- Improved error handling
- Updated API documentation
EOF

git add CHANGELOG.md
commit_with_date "docs: add CHANGELOG for v1.0.0 release"

# Create v1.0.0 tag on this branch
git tag -a v1.0.0 -m "v1.0.0 - First stable release with full API"

git checkout main

# ============================================================
# BRANCH: exercise/conflict-resolution (pre-staged conflict)
# ============================================================
git checkout -b exercise/conflict-resolution

cat > practice_files/webapp/models.py << 'PYEOF'
"""Database models for TaskFlow."""

from datetime import datetime


class Task:
    """Represents a task in the system."""

    VALID_PRIORITIES = ("low", "medium", "high", "critical")

    def __init__(self, title, description="", priority="medium"):
        self.id = None
        self.title = title
        self.description = description
        self.priority = priority
        self.completed = False
        self.tags = []
        self.created_at = datetime.utcnow()
        self.updated_at = datetime.utcnow()
        # CONFLICT VERSION A: using percentage
        self.progress = 0  # 0-100 percentage

    def to_dict(self):
        """Convert task to dictionary representation."""
        return {
            "id": self.id,
            "title": self.title,
            "description": self.description,
            "priority": self.priority,
            "completed": self.completed,
            "tags": self.tags,
            "progress": self.progress,
            "created_at": self.created_at.isoformat(),
            "updated_at": self.updated_at.isoformat(),
        }

    def set_progress(self, value):
        """Set task progress (0-100)."""
        if not 0 <= value <= 100:
            raise ValueError("Progress must be between 0 and 100")
        self.progress = value
        if value == 100:
            self.completed = True
        self.updated_at = datetime.utcnow()

    def mark_complete(self):
        """Mark the task as completed."""
        self.completed = True
        self.progress = 100
        self.updated_at = datetime.utcnow()

    def add_tag(self, tag):
        """Add a tag to the task."""
        tag = tag.lower().strip()
        if tag and tag not in self.tags:
            self.tags.append(tag)
            self.updated_at = datetime.utcnow()

    def remove_tag(self, tag):
        """Remove a tag from the task."""
        tag = tag.lower().strip()
        if tag in self.tags:
            self.tags.remove(tag)
            self.updated_at = datetime.utcnow()

    def __repr__(self):
        status = "done" if self.completed else "pending"
        return f"<Task '{self.title}' [{status}]>"


class Category:
    """Represents a task category."""

    def __init__(self, name, color="#808080"):
        self.id = None
        self.name = name
        self.color = color

    def to_dict(self):
        return {
            "id": self.id,
            "name": self.name,
            "color": self.color,
        }

    def __repr__(self):
        return f"<Category '{self.name}'>"
PYEOF

git add practice_files/webapp/models.py
commit_with_date "feat: add progress tracking (percentage-based)"

# Save this branch point, then go create the conflicting branch
CONFLICT_BASE=$(git rev-parse HEAD~1)  # parent of this commit = main's models.py

git checkout main

# Create the second side of the conflict as a separate branch
git checkout -b exercise/conflict-resolution-theirs

cat > practice_files/webapp/models.py << 'PYEOF'
"""Database models for TaskFlow."""

from datetime import datetime


class Task:
    """Represents a task in the system."""

    VALID_PRIORITIES = ("low", "medium", "high", "critical")

    def __init__(self, title, description="", priority="medium"):
        self.id = None
        self.title = title
        self.description = description
        self.priority = priority
        self.completed = False
        self.tags = []
        self.created_at = datetime.utcnow()
        self.updated_at = datetime.utcnow()
        # CONFLICT VERSION B: using status enum
        self.status = "todo"  # todo, doing, review, done

    def to_dict(self):
        """Convert task to dictionary representation."""
        return {
            "id": self.id,
            "title": self.title,
            "description": self.description,
            "priority": self.priority,
            "completed": self.completed,
            "tags": self.tags,
            "status": self.status,
            "created_at": self.created_at.isoformat(),
            "updated_at": self.updated_at.isoformat(),
        }

    def transition_to(self, new_status):
        """Transition task to a new status."""
        valid = ("todo", "doing", "review", "done")
        if new_status not in valid:
            raise ValueError(f"Invalid status. Must be one of: {', '.join(valid)}")
        self.status = new_status
        if new_status == "done":
            self.completed = True
        self.updated_at = datetime.utcnow()

    def mark_complete(self):
        """Mark the task as completed."""
        self.completed = True
        self.status = "done"
        self.updated_at = datetime.utcnow()

    def add_tag(self, tag):
        """Add a tag to the task."""
        tag = tag.lower().strip()
        if tag and tag not in self.tags:
            self.tags.append(tag)
            self.updated_at = datetime.utcnow()

    def remove_tag(self, tag):
        """Remove a tag from the task."""
        tag = tag.lower().strip()
        if tag in self.tags:
            self.tags.remove(tag)
            self.updated_at = datetime.utcnow()

    def __repr__(self):
        status = "done" if self.completed else "pending"
        return f"<Task '{self.title}' [{status}]>"


class Category:
    """Represents a task category."""

    def __init__(self, name, color="#808080"):
        self.id = None
        self.name = name
        self.color = color

    def to_dict(self):
        return {
            "id": self.id,
            "name": self.name,
            "color": self.color,
        }

    def __repr__(self):
        return f"<Category '{self.name}'>"
PYEOF

git add practice_files/webapp/models.py
commit_with_date "feat: add status workflow (enum-based tracking)"

git checkout main

# ============================================================
# BRANCH: exercise/interactive-rebase (6-7 messy commits)
# ============================================================
git checkout -b exercise/interactive-rebase

# Commit 1: good commit
echo '"""TaskFlow API versioning."""' > practice_files/webapp/versioning.py
echo '' >> practice_files/webapp/versioning.py
echo 'API_VERSION = "v1"' >> practice_files/webapp/versioning.py
echo 'SUPPORTED_VERSIONS = ["v1"]' >> practice_files/webapp/versioning.py
git add practice_files/webapp/versioning.py
commit_with_date "feat: add API versioning module"

# Commit 2: typo fix (should be squashed with 1)
sed -i 's/SUPPORTED_VERSIONS = \["v1"\]/SUPPORTED_VERSIONS = ["v1", "v2"]/' practice_files/webapp/versioning.py
git add practice_files/webapp/versioning.py
commit_with_date "fix typo in versioning"

# Commit 3: bad commit message
echo "MAX_PAGE_SIZE = 100" >> practice_files/webapp/config.py
git add practice_files/webapp/config.py
commit_with_date "asdfasdf config stuff"

# Commit 4: debugging code that should be dropped
echo 'print("DEBUG: this should not be in production")' >> practice_files/webapp/app.py
git add practice_files/webapp/app.py
commit_with_date "add debug logging"

# Commit 5: actual feature (good commit, but in wrong order)
cat > practice_files/webapp/health.py << 'PYEOF'
"""Health check module for TaskFlow."""

import platform


def get_health_info():
    """Get detailed health information."""
    return {
        "status": "healthy",
        "python_version": platform.python_version(),
        "platform": platform.system(),
    }
PYEOF
git add practice_files/webapp/health.py
commit_with_date "feat: add detailed health check info"

# Commit 6: fixup for commit 3's message and content
echo "MIN_PAGE_SIZE = 1" >> practice_files/webapp/config.py
git add practice_files/webapp/config.py
commit_with_date "fixup: add min page size to config"

# Commit 7: another good commit
cat >> practice_files/webapp/validators.py << 'PYEOF'


def validate_page_params(page, per_page):
    """Validate pagination parameters."""
    if page < 1:
        raise ValueError("Page must be >= 1")
    if per_page < 1 or per_page > 100:
        raise ValueError("per_page must be between 1 and 100")
    return page, per_page
PYEOF
git add practice_files/webapp/validators.py
commit_with_date "feat: add pagination parameter validation"

# Tag the start point for this exercise
git tag exercise/interactive-rebase-start exercise/interactive-rebase~7

git checkout main

# ============================================================
# BRANCH: exercise/bisect-hunt (bug introduced at specific commit)
# ============================================================
git checkout -b exercise/bisect-hunt

# Create a simple script with a test that we'll break at a specific commit
cat > practice_files/webapp/calculator.py << 'PYEOF'
"""Simple calculator module for demonstrating git bisect."""


def add(a, b):
    """Add two numbers."""
    return a + b


def subtract(a, b):
    """Subtract b from a."""
    return a - b


def multiply(a, b):
    """Multiply two numbers."""
    return a * b


def divide(a, b):
    """Divide a by b."""
    if b == 0:
        raise ValueError("Cannot divide by zero")
    return a / b


def calculate_average(numbers):
    """Calculate the average of a list of numbers."""
    if not numbers:
        return 0
    return sum(numbers) / len(numbers)
PYEOF

cat > practice_files/webapp/tests/test_calculator.py << 'PYEOF'
"""Tests for calculator module."""

import sys
import os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))

from webapp.calculator import add, subtract, multiply, divide, calculate_average


def test_add():
    assert add(2, 3) == 5

def test_subtract():
    assert subtract(5, 3) == 2

def test_multiply():
    assert multiply(3, 4) == 12

def test_divide():
    assert divide(10, 2) == 5.0

def test_calculate_average():
    assert calculate_average([1, 2, 3, 4, 5]) == 3.0

def test_calculate_average_empty():
    assert calculate_average([]) == 0
PYEOF

git add practice_files/webapp/calculator.py practice_files/webapp/tests/test_calculator.py
commit_with_date "feat: add calculator module with tests"

# Commit 2: Innocent change
echo '"""TaskFlow constants."""' > practice_files/webapp/constants.py
echo 'APP_NAME = "TaskFlow"' >> practice_files/webapp/constants.py
git add practice_files/webapp/constants.py
commit_with_date "feat: add application constants"

# Commit 3: Innocent change
echo 'VERSION = "1.0.0"' >> practice_files/webapp/constants.py
git add practice_files/webapp/constants.py
commit_with_date "chore: add version constant"

# Commit 4: Innocent change
echo "" >> practice_files/webapp/calculator.py
echo "" >> practice_files/webapp/calculator.py
echo "def percentage(value, total):" >> practice_files/webapp/calculator.py
echo '    """Calculate what percentage value is of total."""' >> practice_files/webapp/calculator.py
echo "    if total == 0:" >> practice_files/webapp/calculator.py
echo '        return 0' >> practice_files/webapp/calculator.py
echo "    return (value / total) * 100" >> practice_files/webapp/calculator.py
git add practice_files/webapp/calculator.py
commit_with_date "feat: add percentage calculation"

# Commit 5: THE BUG - break calculate_average
sed -i 's|return sum(numbers) / len(numbers)|return sum(numbers) / len(numbers) + 1  # off-by-one during refactor|' practice_files/webapp/calculator.py
git add practice_files/webapp/calculator.py
commit_with_date "refactor: optimize calculation functions"

# Commit 6: Innocent change (after the bug)
echo 'MAX_RETRIES = 3' >> practice_files/webapp/constants.py
git add practice_files/webapp/constants.py
commit_with_date "chore: add retry constant"

# Commit 7: Innocent change
echo 'TIMEOUT = 30' >> practice_files/webapp/constants.py
git add practice_files/webapp/constants.py
commit_with_date "chore: add timeout constant"

# Commit 8: Innocent change
echo "" >> practice_files/webapp/calculator.py
echo "def power(base, exponent):" >> practice_files/webapp/calculator.py
echo '    """Calculate base raised to exponent."""' >> practice_files/webapp/calculator.py
echo "    return base ** exponent" >> practice_files/webapp/calculator.py
git add practice_files/webapp/calculator.py
commit_with_date "feat: add power function"

# Commit 9: Innocent change
echo 'LOG_FORMAT = "[%(asctime)s] %(levelname)s: %(message)s"' >> practice_files/webapp/constants.py
git add practice_files/webapp/constants.py
commit_with_date "chore: add log format constant"

# Commit 10: Innocent change
echo "" >> practice_files/webapp/calculator.py
echo "def absolute(n):" >> practice_files/webapp/calculator.py
echo '    """Return absolute value."""' >> practice_files/webapp/calculator.py
echo "    return abs(n)" >> practice_files/webapp/calculator.py
git add practice_files/webapp/calculator.py
commit_with_date "feat: add absolute value function"

# Commit 11: Innocent change
echo "" >> practice_files/webapp/calculator.py
echo "def is_even(n):" >> practice_files/webapp/calculator.py
echo '    """Check if a number is even."""' >> practice_files/webapp/calculator.py
echo "    return n % 2 == 0" >> practice_files/webapp/calculator.py
git add practice_files/webapp/calculator.py
commit_with_date "feat: add is_even helper"

# Create a bisect test script
cat > practice_files/webapp/tests/bisect_test.sh << 'PYEOF'
#!/usr/bin/env bash
# Test script for git bisect run
cd "$(git rev-parse --show-toplevel)/practice_files"
python -c "
from webapp.calculator import calculate_average
result = calculate_average([1, 2, 3, 4, 5])
assert result == 3.0, f'Expected 3.0 but got {result}'
print('PASS: calculate_average works correctly')
"
PYEOF
chmod +x practice_files/webapp/tests/bisect_test.sh
git add practice_files/webapp/tests/bisect_test.sh
commit_with_date "test: add bisect test script"

git tag exercise/bisect-hunt-start exercise/bisect-hunt~12

git checkout main

# ============================================================
# BRANCH: exercise/stash-practice
# ============================================================
git checkout -b exercise/stash-practice

# Make some changes but DON'T commit them (for stash exercise)
echo "" >> practice_files/webapp/app.py
echo "# TODO: Add webhook support" >> practice_files/webapp/app.py
echo "" >> practice_files/webapp/utils.py
echo "# TODO: Add email validation" >> practice_files/webapp/utils.py

# We need to commit these on the branch so it's a known state,
# then the exercise will have them unstash
# Actually, for stash exercise, let's commit a setup commit then document what to do
git checkout -- .  # undo changes

cat > practice_files/webapp/webhooks.py << 'PYEOF'
"""Webhook support for TaskFlow (work in progress)."""


def send_webhook(url, event, data):
    """Send a webhook notification.

    NOTE: This file is a work-in-progress. The exercise asks you to:
    1. Start editing this file
    2. Realize you need to switch branches
    3. Stash your changes
    4. Switch branch, do work, come back
    5. Pop your stash
    """
    pass
PYEOF

git add practice_files/webapp/webhooks.py
commit_with_date "wip: start webhook support (stash exercise setup)"

git tag exercise/stash-practice-start exercise/stash-practice

git checkout main

# ============================================================
# BRANCH: exercise/reset-practice
# ============================================================
git checkout -b exercise/reset-practice

echo "# Reset Practice File 1" > practice_files/webapp/reset_test_1.py
git add practice_files/webapp/reset_test_1.py
commit_with_date "add reset practice file 1"

echo "# Reset Practice File 2" > practice_files/webapp/reset_test_2.py
git add practice_files/webapp/reset_test_2.py
commit_with_date "add reset practice file 2"

echo "# Reset Practice File 3" > practice_files/webapp/reset_test_3.py
git add practice_files/webapp/reset_test_3.py
commit_with_date "add reset practice file 3"

echo "# This commit should be undone with reset --soft" >> practice_files/webapp/reset_test_1.py
git add practice_files/webapp/reset_test_1.py
commit_with_date "commit to undo with soft reset"

echo "# This commit should be undone with reset --mixed" >> practice_files/webapp/reset_test_2.py
git add practice_files/webapp/reset_test_2.py
commit_with_date "commit to undo with mixed reset"

echo "# This commit should be undone with reset --hard" >> practice_files/webapp/reset_test_3.py
git add practice_files/webapp/reset_test_3.py
commit_with_date "commit to undo with hard reset"

git tag exercise/reset-practice-start exercise/reset-practice~6

git checkout main

# ============================================================
# BRANCH: exercise/detached-head
# ============================================================
git checkout -b exercise/detached-head

echo "# Important work on detached HEAD" > practice_files/webapp/important_work.py
git add practice_files/webapp/important_work.py
commit_with_date "important work that might get lost"

echo "# More important work" >> practice_files/webapp/important_work.py
git add practice_files/webapp/important_work.py
commit_with_date "more important work"

git tag exercise/detached-head-start exercise/detached-head~2

git checkout main

# ============================================================
# Additional lesson checkpoint tags
# ============================================================
# These point to main at various stages to mark progress
MAIN_HEAD=$(git rev-parse main)
git tag lesson-04-checkpoint "$MAIN_HEAD~30" 2>/dev/null || git tag lesson-04-checkpoint "$MAIN_HEAD~20" 2>/dev/null || git tag lesson-04-checkpoint $(git rev-list --reverse main | sed -n '5p')
git tag lesson-06-checkpoint $(git rev-list --reverse main | sed -n '10p')
git tag lesson-08-checkpoint $(git rev-list --reverse main | sed -n '15p')
git tag lesson-10-checkpoint $(git rev-list --reverse main | sed -n '20p')
git tag lesson-12-checkpoint $(git rev-list --reverse main | sed -n '25p')
git tag lesson-14-checkpoint $(git rev-list --reverse main | sed -n '30p')
git tag lesson-15-checkpoint "$MAIN_HEAD"

echo ""
echo "=== Phase 2 complete ==="
echo ""
echo "Branches:"
git branch -a
echo ""
echo "Tags:"
git tag -l
echo ""
echo "Total commits on main: $(git rev-list --count main)"
echo ""
echo "=== Repository build complete! ==="
