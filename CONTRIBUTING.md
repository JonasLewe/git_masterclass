# Contributing to TaskFlow

## Branch Naming Convention

- `feature/<name>` — New features
- `bugfix/<name>` — Bug fixes
- `experiment/<name>` — Experimental changes
- `release/v<version>` — Release branches

## Commit Messages

Follow Conventional Commits:
- `feat: add user authentication`
- `fix: correct task deletion bug`
- `docs: update API documentation`
- `refactor: simplify search logic`
- `test: add missing unit tests`

## Pull Request Process

1. Create a feature branch from `main`
2. Make your changes with clear, atomic commits
3. Write or update tests as needed
4. Update documentation if relevant
5. Open a PR against `main`
6. Wait for code review and CI to pass

## Development Setup

```bash
pip install -r practice_files/webapp/requirements.txt
make test
make run
```
