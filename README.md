# TaskFlow

A lightweight task management API built with Flask.

## Features

- Create, read, update, and delete tasks
- Filter tasks by status and priority
- Search tasks by title and description
- Sort and paginate results
- Bulk operations
- Export to JSON/CSV

## Quick Start

```bash
pip install -r practice_files/webapp/requirements.txt
cd practice_files
flask --app webapp.app run
```

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /health | Health check |
| GET | /api/tasks | List tasks (with filtering, search, pagination) |
| POST | /api/tasks | Create a new task |
| GET | /api/tasks/:id | Get a specific task |
| PUT | /api/tasks/:id | Update a task |
| DELETE | /api/tasks/:id | Delete a task |

## Running Tests

```bash
cd practice_files
python -m pytest webapp/tests/ -v
```

## Docker

```bash
cd practice_files/infrastructure
docker-compose up
```

## Project Structure

```
practice_files/
├── webapp/
│   ├── app.py           # Flask application factory
│   ├── config.py        # Configuration classes
│   ├── models.py        # Data models
│   ├── utils.py         # Helper functions
│   ├── search.py        # Search & sort
│   ├── errors.py        # Error handlers
│   ├── validators.py    # Input validation
│   ├── middleware.py     # Rate limiting
│   ├── bulk.py          # Bulk operations
│   ├── export.py        # Data export
│   ├── stats.py         # Statistics
│   └── tests/           # Test suite
└── infrastructure/
    ├── Dockerfile
    ├── docker-compose.yml
    ├── deploy.yaml      # Kubernetes manifests
    └── .github/workflows/ci.yml
```
