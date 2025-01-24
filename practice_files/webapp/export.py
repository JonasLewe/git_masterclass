"""Data export functionality for TaskFlow."""

import json
import csv
import io


def export_tasks_json(tasks):
    """Export tasks as a JSON string.

    Args:
        tasks: List of task dictionaries.

    Returns:
        JSON string of tasks.
    """
    return json.dumps({"tasks": tasks, "count": len(tasks)}, indent=2)


def export_tasks_csv(tasks):
    """Export tasks as a CSV string.

    Args:
        tasks: List of task dictionaries.

    Returns:
        CSV string of tasks.
    """
    if not tasks:
        return ""

    output = io.StringIO()
    fieldnames = ["id", "title", "description", "priority", "completed"]
    writer = csv.DictWriter(output, fieldnames=fieldnames, extrasaction="ignore")
    writer.writeheader()

    for task in tasks:
        writer.writerow(task)

    return output.getvalue()


def generate_report(tasks):
    """Generate a summary report of tasks.

    Args:
        tasks: List of task dictionaries.

    Returns:
        Dictionary with report data.
    """
    total = len(tasks)
    completed = sum(1 for t in tasks if t.get("completed"))
    pending = total - completed

    priority_counts = {}
    for task in tasks:
        p = task.get("priority", "unknown")
        priority_counts[p] = priority_counts.get(p, 0) + 1

    return {
        "total_tasks": total,
        "completed": completed,
        "pending": pending,
        "completion_rate": round(completed / total * 100, 1) if total > 0 else 0,
        "by_priority": priority_counts,
    }
