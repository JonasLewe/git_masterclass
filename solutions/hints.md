# Git Masterclass — Solutions & Hints

This file contains solutions for every exercise and challenge in the course.
**Try to solve each challenge on your own first!** Use the hints in the lesson
files before coming here.

---

## Lesson 04: Add & Commit Mastery

### Challenge: Selective Staging with `git add -p`

**Goal**: Stage only specific hunks from a modified file.

**Solution**:
```bash
# 1. Make multiple changes to practice_files/webapp/utils.py
# 2. Use interactive staging:
git add -p practice_files/webapp/utils.py

# 3. For each hunk, choose:
#    y = stage this hunk
#    n = skip this hunk
#    s = split into smaller hunks
#    e = manually edit the hunk

# 4. Verify with:
git diff --staged   # shows only what you staged
git diff            # shows what's still unstaged

# 5. Commit the staged portion:
git commit -m "feat: update specific utility functions"
```

---

## Lesson 05: .gitignore and File Tracking

### Challenge: Fix Accidentally Committed `__pycache__`

**Solution**:
```bash
# 1. Remove __pycache__ from tracking (but keep on disk):
git rm -r --cached **/__pycache__/ 2>/dev/null
git rm -r --cached practice_files/webapp/__pycache__/ 2>/dev/null

# 2. Verify .gitignore already has __pycache__/ listed:
grep -n "pycache" .gitignore

# 3. If not in .gitignore, add it:
echo "__pycache__/" >> .gitignore

# 4. Commit:
git add .gitignore
git commit -m "fix: remove __pycache__ from tracking"
```

---

## Lesson 06: Diff in Depth

### Challenge: Read a Diff and Predict Changes

**Solution**:
The key to reading diffs:
- Lines starting with `-` are removed (old version)
- Lines starting with `+` are added (new version)
- Lines with no prefix are context (unchanged)
- `@@ -10,5 +10,7 @@` means: starting at line 10, old has 5 lines, new has 7

```bash
# Compare two branches to see what changed:
git diff main..feature/user-auth --stat
git diff main..feature/user-auth -- practice_files/webapp/auth.py

# Compare specific commits:
git diff v0.1.0..v0.2.0 --stat
```

---

## Lesson 08: Merging Strategies

### Challenge: Fast-Forward and Three-Way Merges

**Solution**:
```bash
# Part 1: Fast-forward merge
git checkout main
git merge feature/user-auth
# This is a fast-forward because main hasn't moved since
# feature/user-auth branched off. Git just moves the pointer.

# Part 2: Three-way merge
git merge feature/api-endpoints
# This creates a merge commit because both main (now including
# user-auth changes) and feature/api-endpoints have diverged.
# Git finds the common ancestor and creates a new merge commit.

# Verify:
git log --oneline --graph -10
```

**Reset**:
```bash
git checkout main
git reset --hard lesson-15-checkpoint
git branch -D feature/user-auth 2>/dev/null
git checkout -b feature/user-auth v0.1.0  # recreate from tag
```

---

## Lesson 09: Merge Conflicts

### Challenge: Resolve the Conflict

**Goal**: Merge `exercise/conflict-resolution-theirs` into `exercise/conflict-resolution`.

**Solution**:
```bash
# 1. Checkout the base branch:
git checkout exercise/conflict-resolution

# 2. Start the merge:
git merge exercise/conflict-resolution-theirs
# This will report a conflict in practice_files/webapp/models.py

# 3. Open the conflicted file and look for markers:
#    <<<<<<< HEAD (your version — percentage-based progress)
#    =======
#    >>>>>>> exercise/conflict-resolution-theirs (their version — status enum)

# 4. Resolve by keeping BOTH features (recommended solution):
#    - Keep the progress field AND the status field
#    - Keep set_progress() AND transition_to()
#    - Update to_dict() to include both

# 5. After editing, mark as resolved:
git add practice_files/webapp/models.py
git commit -m "merge: combine progress tracking and status workflow"
```

**The ideal merged version should include**:
- Both `self.progress = 0` and `self.status = "todo"`
- Both `set_progress()` and `transition_to()` methods
- Both fields in `to_dict()`

**Reset**:
```bash
git checkout main
git branch -D exercise/conflict-resolution
git checkout -b exercise/conflict-resolution exercise/conflict-resolution-theirs~1
# Then re-apply the progress tracking commit
```

---

## Lesson 10: Git Log Power User

### Useful Exploration Commands

```bash
# See all branches visualized:
git log --oneline --graph --all --decorate

# Find who made the most commits:
git shortlog -sn

# Find commits that mention "search":
git log --grep="search" --oneline

# Find when "validate_priority" was added:
git log -S "validate_priority" --oneline

# See history of a specific file:
git log --oneline -- practice_files/webapp/models.py

# See what changed between v0.1.0 and v0.2.0:
git log v0.1.0..v0.2.0 --oneline
```

---

## Lesson 11: Blame, Bisect, and Detective Work

### Challenge: Find the Bug with Bisect

**Goal**: Find which commit broke `calculate_average()` in `exercise/bisect-hunt`.

**Solution (Manual)**:
```bash
# 1. Start bisect:
git checkout exercise/bisect-hunt
git bisect start

# 2. Current state is bad (test fails):
git bisect bad

# 3. The first commit on this branch was good:
git bisect good exercise/bisect-hunt-start

# 4. Git checks out a middle commit. Test it:
cd practice_files
python -c "from webapp.calculator import calculate_average; print(calculate_average([1,2,3,4,5]))"
# If result is 3.0 → good. If result is 4.0 → bad.
cd ..
git bisect good   # or git bisect bad

# 5. Repeat until git identifies the commit.
# The bad commit is: "refactor: optimize calculation functions"
# It changed: return sum(numbers) / len(numbers)
# To:         return sum(numbers) / len(numbers) + 1

# 6. End bisect:
git bisect reset
```

**Solution (Automated)**:
```bash
git checkout exercise/bisect-hunt
git bisect start
git bisect bad HEAD
git bisect good exercise/bisect-hunt-start
git bisect run practice_files/webapp/tests/bisect_test.sh
# Git automatically finds the offending commit!
git bisect reset
```

---

## Lesson 12: Stash and Worktrees

### Challenge: Stash Workflow

**Solution**:
```bash
# 1. Switch to the exercise branch:
git checkout exercise/stash-practice

# 2. Start editing webhooks.py (add some code):
echo 'import requests' >> practice_files/webapp/webhooks.py
echo '' >> practice_files/webapp/webhooks.py
echo 'def notify(url, payload):' >> practice_files/webapp/webhooks.py
echo '    requests.post(url, json=payload)' >> practice_files/webapp/webhooks.py

# 3. Oh no, you need to switch branches! Stash your work:
git stash push -m "WIP: webhook implementation"

# 4. Verify clean state:
git status  # should be clean

# 5. Switch to main and do some work:
git checkout main
# (look around, cherry-pick something, etc.)

# 6. Switch back and pop your stash:
git checkout exercise/stash-practice
git stash pop

# 7. Your webhook changes are back!
git diff
```

---

## Lesson 13: Amend, Revert, and Reset

### Challenge: Practice Reset Modes

**Solution**:
```bash
git checkout exercise/reset-practice

# See the current state (6 commits):
git log --oneline

# SOFT RESET — undo commit, keep changes staged:
git reset --soft HEAD~1
git status              # Changes are staged (green)
git log --oneline       # One fewer commit
git commit -m "commit to undo with soft reset"  # re-commit to restore

# MIXED RESET — undo commit, keep changes unstaged:
git reset --mixed HEAD~1
# (or just git reset HEAD~1 — mixed is the default)
git status              # Changes are unstaged (red)
git log --oneline       # One fewer commit
git add .
git commit -m "commit to undo with mixed reset"  # restore

# HARD RESET — undo commit, DISCARD changes:
git reset --hard HEAD~1
git status              # Clean — changes are GONE
git log --oneline       # One fewer commit
# Changes are gone! (but recoverable via reflog)
```

**Reset to start over**:
```bash
git checkout main
git branch -D exercise/reset-practice
git checkout -b exercise/reset-practice exercise/reset-practice-start
```

---

## Lesson 14: Interactive Rebase

### Challenge: Clean Up Messy History

**Goal**: Clean up the 7 commits on `exercise/interactive-rebase`.

**Solution**:
```bash
git checkout exercise/interactive-rebase
git log --oneline  # See the 7 messy commits

# Start interactive rebase from the branch point:
git rebase -i exercise/interactive-rebase-start

# In the editor, change the plan:
#
# pick abc1234 feat: add API versioning module
# squash abc1235 fix typo in versioning          ← squash into previous
# reword abc1236 asdfasdf config stuff            ← reword this
# drop abc1237 add debug logging                  ← drop this entirely
# pick abc1238 feat: add detailed health check info
# squash abc1239 fixup: add min page size to config  ← squash into health check above
# pick abc1240 feat: add pagination parameter validation

# Save and close. Git will:
# 1. Squash "fix typo" into "versioning module" (edit combined message)
# 2. Let you reword "asdfasdf" → "feat: add pagination config limits"
# 3. Drop the debug logging commit
# 4. Squash the fixup into the config commit
# 5. Keep the pagination validation as-is

# Verify:
git log --oneline
# Should now have ~4 clean commits instead of 7 messy ones
```

**Reset**:
```bash
git checkout main
git branch -D exercise/interactive-rebase
git checkout -b exercise/interactive-rebase exercise/interactive-rebase-start
# Then re-apply commits or use reflog
```

---

## Lesson 15: Cherry-Pick, Reflog, and Recovery

### Challenge Part 1: Cherry-Pick the Bugfix

**Solution**:
```bash
# 1. Find the commit hash on bugfix/login-fix:
git log bugfix/login-fix --oneline -3
# Find the "fix: add input sanitization" commit hash

# 2. Cherry-pick it onto main:
git checkout main
git cherry-pick <hash-of-sanitization-commit>

# 3. Verify:
git log --oneline -3
git diff HEAD~1  # Should show the sanitize_input() function added
```

### Challenge Part 2: Recover a Deleted Branch

**Solution**:
```bash
# 1. Delete the branch:
git branch -D exercise/detached-head
# Git prints the hash it was pointing to — note it!

# 2. Oh no! We need it back. Check reflog:
git reflog
# Look for the entry mentioning exercise/detached-head

# 3. Recreate the branch:
git branch exercise/detached-head <hash-from-reflog>

# 4. Verify:
git log exercise/detached-head --oneline
# Should see "important work that might get lost" and "more important work"
```

---

## Lesson 17: Collaboration Workflows

### Challenge: Simulate PR Workflow

**Solution**:
```bash
# 1. Create a feature branch:
git checkout -b feature/my-new-feature main

# 2. Make changes and commit:
echo "# New feature" > practice_files/webapp/new_feature.py
git add practice_files/webapp/new_feature.py
git commit -m "feat: add new feature module"

# 3. Review what would be in the PR:
git log main..feature/my-new-feature --oneline
git diff main..feature/my-new-feature

# 4. Simulate code review (examine the diff):
git diff main..feature/my-new-feature --stat

# 5. Merge using --no-ff (like GitHub's merge button):
git checkout main
git merge --no-ff feature/my-new-feature -m "Merge: add new feature module (#1)"

# 6. Clean up:
git branch -d feature/my-new-feature

# 7. Tag the release:
git tag -a v1.1.0 -m "v1.1.0 - New feature"
```

---

## Lesson 20: .gitattributes and Line Endings

### Challenge: Build a .gitattributes for a Multi-Platform Project

**Solution**:
```bash
# Create the .gitattributes file:
cat > .gitattributes << 'EOF'
# Universal line ending normalization
* text=auto

# Force specific line endings
*.sh text eol=lf
*.bat text eol=crlf

# Binary files
*.png binary
*.jpg binary
*.gif binary
*.svg binary
*.psd binary

# LFS (requires git lfs install)
*.psd filter=lfs diff=lfs merge=lfs -text

# Suppress noisy diffs for minified files
*.min.js -diff
*.min.css -diff

# GitHub / Linguist
dist/* linguist-generated
vendor/* linguist-vendored
*.jsx linguist-language=JavaScript

# Merge strategies
package-lock.json merge=ours
CHANGELOG.md merge=union

# Archive exclusions
tests/ export-ignore
docs/ export-ignore
.gitattributes export-ignore
.gitignore export-ignore
EOF

# Verify your work:
git check-attr --all src/app.py
# src/app.py: text: auto

git check-attr --all scripts/deploy.sh
# scripts/deploy.sh: text: set, eol: lf

git check-attr --all assets/logo.png
# assets/logo.png: binary: set, diff: unset, merge: unset, text: unset

git check-attr --all dist/bundle.min.js
# dist/bundle.min.js: diff: unset, linguist-generated: set

git check-attr --all package-lock.json
# package-lock.json: merge: ours

# Re-normalize existing files:
git add --renormalize .
git status
# This shows files whose line endings will be corrected on next commit
```

**Key insight**: The `merge=ours` strategy for `package-lock.json` requires
a merge driver definition. For a simple "keep ours" behavior, you can set it
up with: `git config merge.ours.driver true`

**Reset**: Delete the `.gitattributes` file if you want to start over.

---

## Lesson 21: Large Repos and Performance

### Challenge: Monorepo Workflow with Sparse Checkout and Partial Clone

**Solution**:
```bash
# Task 1: Clone with partial clone (blobless)
git clone --filter=blob:none file:///tmp/challenge-mono /tmp/mono-work
cd /tmp/mono-work

# Task 2: Set up sparse checkout in cone mode
git sparse-checkout init --cone
git sparse-checkout set services/api libs/auth

# Task 3: Verify only the right files are on disk
find . -name "*.py" | sort
# Should show ONLY:
#   ./libs/auth/lib.py
#   ./services/api/app.py
#   ./services/api/test_app.py

ls services/
# Should show only: api (not web, worker, admin)

# Task 4: Temporarily add worker, inspect, then remove
git sparse-checkout add services/worker
cat services/worker/app.py
# print('worker')

git sparse-checkout set services/api libs/auth
# services/worker disappears from disk

# Task 5: Verify full history is available
git log --oneline
# Should show the init commit (full history, despite sparse checkout)

# Task 6: Compare repo sizes
git count-objects -v
# Note: size-pack will be small because blobs are fetched lazily

# For comparison, do a full clone:
git clone file:///tmp/challenge-mono /tmp/mono-full
cd /tmp/mono-full && git count-objects -v
# size-pack will be larger (all blobs present)

# Task 7: Enable performance optimizations
cd /tmp/mono-work
git config core.fsmonitor true
git config core.untrackedCache true
git commit-graph write --reachable
```

**Key insight**: `--filter=blob:none` + sparse checkout is the ideal combo.
You get full commit history (for log, blame, bisect) but only download file
contents for the directories you actually work in.

**Reset**: `rm -rf /tmp/challenge-mono /tmp/mono-work /tmp/mono-full`

---

## Lesson 22: History Surgery

### Challenge: Find and Remove the Bloat

**Solution**:
```bash
# Task 1: Check initial repo size
cd /tmp/bloat-challenge
git count-objects -vH
# size-pack: ~150 MiB (despite files being "deleted")

# Task 2: Find the largest objects
git verify-pack -v .git/objects/pack/*.idx \
    | sort -k 3 -n | tail -5
# Note the hashes of the two largest objects

# Task 3: Map hashes to filenames
git rev-list --objects --all | grep <hash-of-largest>
# assets/video.mp4
git rev-list --objects --all | grep <hash-of-second>
# database.dump

# Alternative: use filter-repo --analyze for a quick overview
pip install git-filter-repo   # if not installed
git filter-repo --analyze
cat .git/filter-repo/analysis/blob-shas-and-paths.txt | head -10

# Task 4: Remove both files from entire history
git filter-repo --invert-paths \
    --path database.dump \
    --path assets/video.mp4 \
    --force

# Task 5: Garbage collect
git reflog expire --expire=now --all
git gc --prune=now --aggressive

# Task 6: Check the result
git count-objects -vH
# size-pack: a few KiB -- bloat is gone!

# Verify no traces remain:
git log --oneline --all --diff-filter=A -- database.dump assets/video.mp4
# No output = files never existed in rewritten history
```

**Bonus — BFG alternative**:
```bash
# If using BFG Repo-Cleaner (Java required):
java -jar bfg.jar --strip-blobs-bigger-than 1M
git reflog expire --expire=now --all
git gc --prune=now --aggressive
```

**Key insight**: `git rm` only removes files from the current tree. The blobs
persist in history forever. `git filter-repo` rewrites ALL commits, so this
changes every commit hash. Coordinate with your team before doing this on a
shared repo.

**Reset**: Re-run the SETUP commands from the lesson to recreate the bloated repo.

---

## Lesson 23: Submodules and Subtree

### Challenge: Submodule and Subtree Side-by-Side

**Solution**:
```bash
# --- SETUP ---
mkdir /tmp/challenge-lib && cd /tmp/challenge-lib
git init
echo "function greet() { return 'hello'; }" > lib.js
git add . && git commit -m "Initial lib commit"

# --- PART A: Submodule project ---
mkdir /tmp/challenge-submod && cd /tmp/challenge-submod
git init && echo "# Submodule Project" > README.md
git add . && git commit -m "Init"

git submodule add /tmp/challenge-lib vendor/lib
git commit -m "Add lib submodule"

# Inspect:
cat .gitmodules
# [submodule "vendor/lib"]
#   path = vendor/lib
#   url = /tmp/challenge-lib

ls vendor/lib/
# lib.js

# --- PART B: Subtree project ---
mkdir /tmp/challenge-subtree && cd /tmp/challenge-subtree
git init && echo "# Subtree Project" > README.md
git add . && git commit -m "Init"

git subtree add --prefix=vendor/lib /tmp/challenge-lib main --squash
# Creates a merge commit with squashed library history

ls vendor/lib/
# lib.js

git log --oneline --graph
# Shows the squash merge commit

# --- PART C: Update the library ---
cd /tmp/challenge-lib
echo "function farewell() { return 'goodbye'; }" >> lib.js
git add . && git commit -m "Add farewell function"

# Pull into submodule project:
cd /tmp/challenge-submod
git submodule update --remote
git add vendor/lib
git commit -m "Update lib submodule"

# Pull into subtree project:
cd /tmp/challenge-subtree
git subtree pull --prefix=vendor/lib /tmp/challenge-lib main --squash

# --- PART D: Compare ---

# Submodule project log:
cd /tmp/challenge-submod
git log --oneline --graph
# Clean log, but requires "git submodule update" step

# Subtree project log:
cd /tmp/challenge-subtree
git log --oneline --graph
# Has squash merge commits, but no special setup needed

# Verify both have updated content:
cat /tmp/challenge-submod/vendor/lib/lib.js
cat /tmp/challenge-subtree/vendor/lib/lib.js
# Both show greet() and farewell()

# Clone test — submodule:
git clone /tmp/challenge-submod /tmp/clone-submod
ls /tmp/clone-submod/vendor/lib/
# EMPTY! Need: git submodule init && git submodule update
# Or clone with: git clone --recurse-submodules

# Clone test — subtree:
git clone /tmp/challenge-subtree /tmp/clone-subtree
ls /tmp/clone-subtree/vendor/lib/
# lib.js is there immediately!
```

**Key insight**: Subtrees are simpler for consumers (just clone and go).
Submodules give you precise version pinning and cleaner separation. Choose
subtree for small libraries, submodules for large dependencies that need
independent versioning.

**Reset**: `rm -rf /tmp/challenge-lib /tmp/challenge-submod /tmp/challenge-subtree /tmp/clone-submod /tmp/clone-subtree`

---

## Lesson 24: Advanced Rebase and Range-Diff

### Challenge: Transplant and Verify

**Solution**:
```bash
# --- SETUP ---
git checkout -b challenge-main main
echo "main v1" > app.txt && git add . && git commit -m "Init app"
echo "main v2" >> app.txt && git add . && git commit -m "Update app"

git checkout -b challenge-feature-A
echo "feature A" > a.txt && git add . && git commit -m "Add feature A"
echo "feature A v2" >> a.txt && git add . && git commit -m "Improve A"

git checkout -b challenge-feature-B
echo "feature B" > b.txt && git add . && git commit -m "Add feature B"
echo "feature B v2" >> b.txt && git add . && git commit -m "Polish B"
echo "feature B v3" >> b.txt && git add . && git commit -m "Finalize B"

# --- Task 1: Save a backup reference ---
git branch challenge-backup

# --- Task 2: Transplant feature-B onto challenge-main ---
# This says: "Take commits reachable from challenge-feature-B but NOT from
# challenge-feature-A, and replay them onto challenge-main."
git rebase --onto challenge-main challenge-feature-A challenge-feature-B

# --- Task 3: Verify with range-diff ---
git range-diff \
    challenge-feature-A..challenge-backup \
    challenge-main..challenge-feature-B

# Expected output (all "=" means patches are identical):
#   1:  abc1234 = 1:  def5678 Add feature B
#   2:  abc1235 = 2:  def5679 Polish B
#   3:  abc1236 = 3:  def5680 Finalize B

# --- Task 4: Verify branch structure ---
git log --oneline --graph challenge-feature-B
# * <hash> Finalize B
# * <hash> Polish B
# * <hash> Add feature B
# * <hash> Update app
# * <hash> Init app
#
# No "Add feature A" or "Improve A" commits!

# Confirm feature-A commits are NOT in the history:
git log --oneline challenge-feature-B | grep "feature A"
# No output = success

# --- CLEANUP ---
git checkout main
git branch -D challenge-main challenge-feature-A challenge-feature-B
git branch -D challenge-backup
```

**Key insight**: `git rebase --onto` gives you surgical control over where
commits land. Always use `range-diff` to verify that the patches are preserved
after a transplant — the "=" marker means the patch content is identical,
even though the commit hashes changed.

**Reset**: Run the CLEANUP commands above.

---

## General Tips

### When Things Go Wrong

1. **Don't panic.** Git almost never truly loses data.
2. **Check `git reflog`** — it records every HEAD movement for 90 days.
3. **Check `git stash list`** — you might have stashed something you forgot.
4. **Check `git fsck --lost-found`** — finds dangling commits and blobs.
5. **Create a backup branch** before risky operations: `git branch backup`

### Commit Message Format (Conventional Commits)

```
<type>(<scope>): <description>

<body>

<footer>
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `perf`, `ci`

### The Golden Rules

1. **Never rebase public/shared branches** (main, develop, release/*)
2. **Never force-push to shared branches** without `--force-with-lease`
3. **Always `git status` before committing** — know what you're committing
4. **Make small, focused commits** — each commit should do one thing
5. **Write meaningful commit messages** — future you will thank present you
