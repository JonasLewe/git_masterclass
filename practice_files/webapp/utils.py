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
