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
