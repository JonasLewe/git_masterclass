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
