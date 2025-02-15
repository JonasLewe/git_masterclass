"""Search functionality for TaskFlow."""


def search_tasks(tasks, query):
    """Search tasks by title and description.

    Args:
        tasks: List of task dictionaries.
        query: Search query string.

    Returns:
        List of matching tasks.
    """
    if not query:
        return tasks

    query = query.lower()
    results = []

    for task in tasks:
        if query in task["title"].lower():
            results.append(task)
        elif query in task.get("description", "").lower():
            results.append(task)

    return results


def sort_tasks(tasks, sort_by="id", reverse=False):
    """Sort tasks by a given field.

    Args:
        tasks: List of task dictionaries.
        sort_by: Field name to sort by.
        reverse: Sort in descending order if True.

    Returns:
        Sorted list of tasks.
    """
    valid_fields = ("id", "title", "priority", "completed")
    if sort_by not in valid_fields:
        sort_by = "id"

    priority_order = {"critical": 0, "high": 1, "medium": 2, "low": 3}

    if sort_by == "priority":
        return sorted(tasks, key=lambda t: priority_order.get(t["priority"], 99), reverse=reverse)

    return sorted(tasks, key=lambda t: t.get(sort_by, ""), reverse=reverse)
# TODO: refactor this
