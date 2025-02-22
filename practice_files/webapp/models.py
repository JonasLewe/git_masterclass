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
