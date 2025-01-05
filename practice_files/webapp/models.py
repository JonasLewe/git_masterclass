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
