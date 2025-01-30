"""Statistics module for TaskFlow."""


def calculate_stats(tasks):
    """Calculate task statistics.

    Args:
        tasks: List of task dictionaries.

    Returns:
        Dictionary with statistics.
    """
    total = len(tasks)
    if total == 0:
        return {
            "total": 0,
            "completed": 0,
            "pending": 0,
            "completion_rate": 0.0,
            "by_priority": {},
        }

    completed = sum(1 for t in tasks if t.get("completed"))
    pending = total - completed

    by_priority = {}
    for task in tasks:
        p = task.get("priority", "unknown")
        if p not in by_priority:
            by_priority[p] = {"total": 0, "completed": 0}
        by_priority[p]["total"] += 1
        if task.get("completed"):
            by_priority[p]["completed"] += 1

    return {
        "total": total,
        "completed": completed,
        "pending": pending,
        "completion_rate": round(completed / total * 100, 1),
        "by_priority": by_priority,
    }
