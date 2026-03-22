# Git Masterclass

A hands-on Git training course built directly into a Git repository.
Learn Git by doing — with real branches, real commits, and real conflicts to resolve.

## What Makes This Different

Unlike tutorials that just show you commands, **this repo IS the training ground**.
Every exercise uses the actual Git history of this project. You'll merge real branches,
resolve real conflicts, bisect real bugs, and rebase real commits.

The practice project is **TaskFlow** — a Flask-based task management API that was built
commit-by-commit across the history of this repo.

## Prerequisites

- Git installed (2.23+ recommended for `git switch`/`git restore`)
- A terminal you're comfortable with
- A text editor (the lessons include tips for Neovim/lazygit users)
- Basic command-line familiarity

## How to Use This Course

1. **Read the lesson files** in `lessons/` — they're numbered in order
2. **Do the TRY IT NOW sections** — run the commands right here in this repo
3. **Tackle the CHALLENGES** — checkout exercise branches and solve problems
4. **Check hints** in `solutions/hints.md` only after trying on your own
5. **Reset exercises** with `bash scripts/reset.sh` if you need a fresh start

## Learning Path

### Module 1: Understanding Git (start here)

| # | Lesson | Level | What You'll Learn |
|---|--------|-------|-------------------|
| 01 | [How Git Thinks](lessons/01-how-git-thinks.txt) | Beginner | Git internals, .git/ directory, content-addressable storage |
| 02 | [The Three Areas](lessons/02-the-three-areas.txt) | Beginner | Working directory, staging area, repository |
| 03 | [Commits, Refs, and HEAD](lessons/03-commits-refs-head.txt) | Beginner | Commit anatomy, branches as pointers, detached HEAD |

### Module 2: Daily Workflow

| # | Lesson | Level | What You'll Learn |
|---|--------|-------|-------------------|
| 04 | [Add & Commit Mastery](lessons/04-add-commit-mastery.txt) | Beginner | Patch staging, commit messages, interactive add |
| 05 | [.gitignore and Tracking](lessons/05-gitignore-and-tracking.txt) | Beginner | Ignore patterns, untracking files, .gitkeep, git clean |
| 06 | [Diff in Depth](lessons/06-diff-in-depth.txt) | Intermediate | All forms of git diff, reading patches |

### Module 3: Branching & Merging

| # | Lesson | Level | What You'll Learn |
|---|--------|-------|-------------------|
| 07 | [Branching Fundamentals](lessons/07-branching-fundamentals.txt) | Intermediate | Branch operations, switching, visualization |
| 08 | [Merging Strategies](lessons/08-merging-strategies.txt) | Intermediate | Fast-forward, 3-way merge, squash merge, --no-ff |
| 09 | [Merge Conflicts](lessons/09-merge-conflicts.txt) | Intermediate | Conflict resolution, mergetool, zdiff3, abort |

### Module 4: Reading History

| # | Lesson | Level | What You'll Learn |
|---|--------|-------|-------------------|
| 10 | [Git Log Power User](lessons/10-log-power-user.txt) | Intermediate | Filtering, formatting, searching history |
| 11 | [Blame & Bisect](lessons/11-blame-and-bisect.txt) | Intermediate | Finding who changed what, --ignore-rev, binary search for bugs |
| 12 | [Stash & Worktrees](lessons/12-stash-and-worktrees.txt) | Intermediate | Saving work temporarily, --staged, multiple working directories |

### Module 5: Rewriting History

| # | Lesson | Level | What You'll Learn |
|---|--------|-------|-------------------|
| 13 | [Amend, Revert, and Reset](lessons/13-amend-revert-reset.txt) | Advanced | Undoing commits safely and dangerously |
| 14 | [Interactive Rebase](lessons/14-interactive-rebase.txt) | Advanced | Squash, reword, reorder, drop, exec, break |
| 15 | [Cherry-Pick & Reflog](lessons/15-cherry-pick-reflog.txt) | Advanced | Selective commits, ORIG_HEAD, recovery, the safety net |

### Module 6: Collaboration & Tools

| # | Lesson | Level | What You'll Learn |
|---|--------|-------|-------------------|
| 16 | [Remotes, Fetch, Push](lessons/16-remotes-fetch-push.txt) | Intermediate | Remote operations, tracking branches |
| 17 | [Collaboration Workflows](lessons/17-collaboration-workflows.txt) | Advanced | GitHub Flow, Gitflow, trunk-based, PRs, gh CLI |
| 18 | [Tooling & Integration](lessons/18-tooling-and-integration.txt) | Intermediate | lazygit, fugitive, delta, hooks, signing |
| 19 | [lazygit Deep Dive](lessons/19-lazygit-deep-dive.txt) | Intermediate | Custom patches, bisect, worktrees, undo/redo, config |

### Module 7: Mastery

| # | Lesson | Level | What You'll Learn |
|---|--------|-------|-------------------|
| 20 | [.gitattributes and Line Endings](lessons/20-gitattributes-and-line-endings.txt) | Advanced | File attributes, line ending normalization, merge strategies per file |
| 21 | [Large Repos and Performance](lessons/21-large-repos-and-performance.txt) | Advanced | Git LFS, sparse checkout, partial clone, git maintenance |
| 22 | [History Surgery](lessons/22-history-surgery.txt) | Expert | git filter-repo, removing secrets, BFG Cleaner |
| 23 | [Submodules and Subtree](lessons/23-submodules-and-subtree.txt) | Advanced | Multi-repo strategies, submodules vs subtree |
| 24 | [Advanced Rebase and Range-Diff](lessons/24-advanced-rebase-and-range-diff.txt) | Expert | --onto, range-diff, stacked PRs, --update-refs |

## Repository Structure

```
git_masterclass/
├── README.md                ← You are here
├── lessons/                 ← 24 lesson files (read in order)
├── practice_files/
│   ├── webapp/              ← Flask app (the project you "built")
│   │   ├── app.py           ← Application factory with CRUD API
│   │   ├── models.py        ← Task and Category classes
│   │   ├── bulk.py          ← Bulk operations
│   │   ├── config.py        ← Configuration
│   │   ├── errors.py        ← Custom error classes
│   │   ├── export.py        ← Data export
│   │   ├── middleware.py    ← Request middleware
│   │   ├── search.py        ← Search functionality
│   │   ├── stats.py         ← Statistics endpoints
│   │   ├── utils.py         ← Utility functions
│   │   ├── validators.py    ← Input validation
│   │   ├── requirements.txt
│   │   └── tests/           ← pytest test suite
│   └── infrastructure/      ← DevOps config files
│       ├── Dockerfile
│       ├── docker-compose.yml
│       ├── deploy.yaml
│       └── .github/workflows/ci.yml
├── solutions/hints.md       ← Exercise solutions (try first!)
├── cheatsheet.md            ← Quick-reference command card
├── scripts/
│   ├── reset.sh             ← Reset exercises to starting state
│   └── build_repo.sh        ← Rebuild full repo with all exercise branches
└── Makefile                 ← Dev commands: make test, make lint, etc.
```

## Branches in This Repo

These branches were created for the exercises:

| Branch | Purpose | Used In |
|--------|---------|---------|
| `main` | Clean main branch with all files | — |
| `feature/user-auth` | Fast-forward merge exercise | Lesson 08 |
| `feature/api-endpoints` | Three-way merge exercise | Lesson 08 |
| `feature/database` | Conflict-causing branch | Lesson 09 |
| `bugfix/login-fix` | Cherry-pick exercise | Lesson 15 |
| `experiment/refactor` | Messy commits to squash | Lesson 14 |
| `release/v1.0` | Release/tag exercise | Lesson 07 |
| `exercise/conflict-resolution` | Pre-staged merge conflict | Lesson 09 |
| `exercise/interactive-rebase` | 7 messy commits to clean up | Lesson 14 |
| `exercise/bisect-hunt` | Bug to find with bisect | Lesson 11 |
| `exercise/stash-practice` | Stash workflow exercise | Lesson 12 |
| `exercise/reset-practice` | soft/mixed/hard reset | Lesson 13 |
| `exercise/detached-head` | Detached HEAD recovery | Lesson 15 |

## Tags

| Tag | Description |
|-----|-------------|
| `v0.1.0` | First API version |
| `v0.2.0` | Search, pagination, bulk ops |
| `v1.0.0` | Stable release |
| `exercise/*-start` | Starting points for exercises |
| `lesson-*-checkpoint` | Progress markers |

## Resetting Exercises

If you've modified an exercise branch and want to start over:

```bash
# Reset a specific exercise:
bash scripts/reset.sh stash
bash scripts/reset.sh bisect
bash scripts/reset.sh rebase

# Reset all exercises:
bash scripts/reset.sh
```

**Manual reset** (the learning way):
```bash
git checkout main
git branch -D exercise/stash-practice
git checkout -b exercise/stash-practice exercise/stash-practice-start
```

## Quick Reference

See [cheatsheet.md](cheatsheet.md) for a complete command reference card.

## Acknowledgments

Inspired by the hands-on learning philosophy of practical training repos —
learn by doing, not just reading.

Built with the excellent [Pro Git](https://git-scm.com/book/en/v2) book
by Scott Chacon and Ben Straub as a reference.
