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
