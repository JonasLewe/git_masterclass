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
print("DEBUG: this should not be in production")
