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
