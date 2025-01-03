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
