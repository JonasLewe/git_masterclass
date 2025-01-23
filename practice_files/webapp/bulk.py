"""Bulk operations for TaskFlow."""


def bulk_update_tasks(tasks, task_ids, updates):
    """Apply updates to multiple tasks at once.

    Args:
        tasks: List of all task dictionaries.
        task_ids: List of task IDs to update.
        updates: Dictionary of fields to update.

    Returns:
        Tuple of (updated_tasks, not_found_ids).
    """
    updated = []
    not_found = []

    for task_id in task_ids:
        task = next((t for t in tasks if t["id"] == task_id), None)
        if task is None:
            not_found.append(task_id)
            continue

        for key, value in updates.items():
            if key in ("title", "description", "priority", "completed"):
                task[key] = value
        updated.append(task)

    return updated, not_found


def bulk_delete_tasks(tasks, task_ids):
    """Delete multiple tasks at once.

    Args:
        tasks: List of all task dictionaries.
        task_ids: List of task IDs to delete.

    Returns:
        Tuple of (remaining_tasks, deleted_count, not_found_ids).
    """
    not_found = []
    deleted = 0

    existing_ids = {t["id"] for t in tasks}
    for task_id in task_ids:
        if task_id not in existing_ids:
            not_found.append(task_id)
        else:
            deleted += 1

    remaining = [t for t in tasks if t["id"] not in set(task_ids)]
    return remaining, deleted, not_found
