"""Input validation for TaskFlow API."""

import re


MAX_TITLE_LENGTH = 200
MAX_DESCRIPTION_LENGTH = 2000


def validate_task_input(data):
    """Validate task creation/update input.

    Args:
        data: Dictionary of task data.

    Returns:
        Tuple of (is_valid, errors).
    """
    errors = []

    if "title" in data:
        title = data["title"]
        if not isinstance(title, str) or not title.strip():
            errors.append("Title must be a non-empty string")
        elif len(title) > MAX_TITLE_LENGTH:
            errors.append(f"Title must be {MAX_TITLE_LENGTH} characters or less")

    if "description" in data:
        desc = data["description"]
        if not isinstance(desc, str):
            errors.append("Description must be a string")
        elif len(desc) > MAX_DESCRIPTION_LENGTH:
            errors.append(f"Description must be {MAX_DESCRIPTION_LENGTH} characters or less")

    if "priority" in data:
        valid = ("low", "medium", "high", "critical")
        if data["priority"] not in valid:
            errors.append(f"Priority must be one of: {', '.join(valid)}")

    if "completed" in data:
        if not isinstance(data["completed"], bool):
            errors.append("Completed must be a boolean")

    return len(errors) == 0, errors


def sanitize_string(text):
    """Remove potentially dangerous characters from input."""
    if not isinstance(text, str):
        return ""
    # Remove control characters
    text = re.sub(r"[\x00-\x08\x0b\x0c\x0e-\x1f]", "", text)
    return text.strip()


def validate_page_params(page, per_page):
    """Validate pagination parameters."""
    if page < 1:
        raise ValueError("Page must be >= 1")
    if per_page < 1 or per_page > 100:
        raise ValueError("per_page must be between 1 and 100")
    return page, per_page
