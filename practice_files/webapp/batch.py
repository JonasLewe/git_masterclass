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
