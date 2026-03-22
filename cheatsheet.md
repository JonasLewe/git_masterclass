# Git Masterclass — Quick Reference Cheatsheet

## Setup & Config

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
git config --global core.editor "nvim"             # or vim, code --wait
git config --global pull.rebase true                # rebase on pull by default
git config --global merge.conflictstyle zdiff3      # show base in conflicts (Git 2.35+)
git config --global rerere.enabled true             # remember conflict resolutions
```

## The Three Areas

```
Working Directory  ──git add──▶  Staging Area  ──git commit──▶  Repository
       ◀──git restore──          ◀──git restore --staged──
       ◀────────────── git checkout/restore ──────────────
```

## Creating & Cloning

| Command | Description |
|---------|-------------|
| `git init` | Initialize new repository |
| `git clone <url>` | Clone remote repository |
| `git clone --depth 1 <url>` | Shallow clone (latest commit only) |

## Staging & Committing

| Command | Description |
|---------|-------------|
| `git status` | Show working tree status |
| `git add <file>` | Stage specific file |
| `git add -p` | Stage interactively (hunk by hunk) |
| `git add -N <file>` | Mark intent to add (track without staging content) |
| `git commit -m "msg"` | Commit with message |
| `git commit -v` | Commit with diff shown in editor |
| `git commit --amend` | Amend the last commit |
| `git reset HEAD <file>` | Unstage a file |
| `git restore --staged <file>` | Unstage a file (modern) |
| `git restore <file>` | Discard working directory changes |

## Branching

| Command | Description |
|---------|-------------|
| `git branch` | List local branches |
| `git branch -a` | List all branches (including remote) |
| `git branch <name>` | Create branch |
| `git branch -d <name>` | Delete branch (safe) |
| `git branch -D <name>` | Delete branch (force) |
| `git branch -m <old> <new>` | Rename branch |
| `git switch <branch>` | Switch branch (modern) |
| `git switch -c <branch>` | Create and switch (modern) |
| `git checkout <branch>` | Switch branch (classic) |
| `git checkout -b <branch>` | Create and switch (classic) |

## Merging

| Command | Description |
|---------|-------------|
| `git merge <branch>` | Merge branch into current |
| `git merge --no-ff <branch>` | Force merge commit (no fast-forward) |
| `git merge --abort` | Abort a conflicted merge |
| `git merge --squash <branch>` | Squash all commits into one |
| `git mergetool` | Open merge tool for conflicts |

## Diffing

| Command | Description |
|---------|-------------|
| `git diff` | Working directory vs staging |
| `git diff --staged` | Staging vs last commit |
| `git diff HEAD` | Working directory vs last commit |
| `git diff <a>..<b>` | Compare two branches/commits |
| `git diff --stat` | Show file change summary |
| `git diff --word-diff` | Show word-level changes |
| `git diff --name-only` | Show only changed file names |

## Viewing History

| Command | Description |
|---------|-------------|
| `git log` | Show commit history |
| `git log --oneline` | Compact one-line format |
| `git log --graph --all` | ASCII graph of all branches |
| `git log --oneline --graph --all --decorate` | The "full picture" |
| `git log -p` | Show patches (diffs) |
| `git log --stat` | Show file change stats |
| `git log --author="name"` | Filter by author |
| `git log --since="2 weeks ago"` | Filter by date |
| `git log --grep="pattern"` | Search commit messages |
| `git log -S "string"` | Pickaxe: find when string was added/removed |
| `git log -- <path>` | Show history for specific file |
| `git log main..feature` | Commits in feature not in main |
| `git shortlog -sn` | Commit count by author |

## Blame & Bisect

| Command | Description |
|---------|-------------|
| `git blame <file>` | Show who changed each line |
| `git blame -L 10,20 <file>` | Blame specific line range |
| `git blame --ignore-rev <hash>` | Skip a commit (e.g., formatting) |
| `git blame --ignore-revs-file .git-blame-ignore-revs` | Skip commits from file |
| `git bisect start` | Start binary search |
| `git bisect bad` | Mark current commit as bad |
| `git bisect good <ref>` | Mark a known good commit |
| `git bisect run <script>` | Automate bisect with test script |
| `git bisect reset` | End bisect session |

## Stashing

| Command | Description |
|---------|-------------|
| `git stash` | Stash working directory changes |
| `git stash push -m "msg"` | Stash with a message |
| `git stash push --staged` | Stash only staged changes (Git 2.35+) |
| `git stash --keep-index` | Stash all, restore staged to working dir |
| `git stash list` | List all stashes |
| `git stash pop` | Apply and remove latest stash |
| `git stash apply` | Apply latest stash (keep in list) |
| `git stash show -p` | Show stash contents as diff |
| `git stash drop` | Delete latest stash |
| `git stash branch <name>` | Create branch from stash |

## Rewriting History

| Command | Description |
|---------|-------------|
| `git commit --amend` | Fix last commit (message or content) |
| `git rebase <base>` | Rebase current branch onto base |
| `git rebase -i <base>` | Interactive rebase (pick/reword/edit/squash/fixup/drop) |
| `git rebase -i --exec "cmd"` | Run command after each rebased commit |
| `git rebase --abort` | Abort a rebase in progress |
| `git rebase --continue` | Continue after resolving conflicts |
| `git revert <commit>` | Create new commit that undoes a commit |
| `git reset --soft <ref>` | Move HEAD, keep staging and working dir |
| `git reset --mixed <ref>` | Move HEAD, reset staging, keep working dir |
| `git reset --hard <ref>` | Move HEAD, reset staging AND working dir |
| `git cherry-pick <commit>` | Apply a specific commit to current branch |

## Recovery & Safety

| Command | Description |
|---------|-------------|
| `git reflog` | Show where HEAD has been |
| `git reflog show <branch>` | Show branch's reflog |
| `git reset --hard ORIG_HEAD` | Undo last reset/merge/rebase (quick recovery) |
| `git fsck --lost-found` | Find dangling/unreachable objects |
| `git stash` | Emergency save before risky operations |
| `git branch backup-name` | Create safety branch before rewriting |

## Remotes

| Command | Description |
|---------|-------------|
| `git remote -v` | List remotes with URLs |
| `git remote add <name> <url>` | Add a remote |
| `git fetch` | Download from remote (don't merge) |
| `git fetch --prune` | Fetch and remove deleted remote branches |
| `git pull` | Fetch + merge |
| `git pull --rebase` | Fetch + rebase |
| `git push` | Push to remote |
| `git push -u origin <branch>` | Push and set upstream |
| `git push --force-with-lease` | Force push (safely) |
| `git branch -vv` | Show tracking info for branches |

## Tags

| Command | Description |
|---------|-------------|
| `git tag` | List tags |
| `git tag <name>` | Create lightweight tag |
| `git tag -a <name> -m "msg"` | Create annotated tag |
| `git tag -d <name>` | Delete local tag |
| `git push origin <tag>` | Push a specific tag |
| `git push origin --tags` | Push all tags |

## Worktrees

| Command | Description |
|---------|-------------|
| `git worktree add <path> <branch>` | Create new worktree |
| `git worktree list` | List all worktrees |
| `git worktree remove <path>` | Remove a worktree |

## Cleaning Untracked Files

| Command | Description |
|---------|-------------|
| `git clean -n` | Dry run: show what would be deleted |
| `git clean -f` | Delete untracked files |
| `git clean -fd` | Delete untracked files and directories |
| `git clean -fdx` | Also delete ignored files (build artifacts) |

## .gitignore Patterns

```gitignore
*.log           # Ignore all .log files
!important.log  # But NOT this one
build/          # Ignore build directory
**/temp         # Ignore "temp" in any directory
doc/*.txt       # Ignore .txt in doc/ only (not subdirs)
```

## Git Internals

| Command | Description |
|---------|-------------|
| `git cat-file -t <hash>` | Show object type |
| `git cat-file -p <hash>` | Pretty-print object content |
| `git ls-tree <ref>` | Show tree object contents |
| `git hash-object <file>` | Compute object hash |
| `git rev-parse HEAD` | Show full SHA of HEAD |
| `git count-objects -v` | Count loose objects |

## Useful Aliases

```bash
git config --global alias.st "status -sb"
git config --global alias.lg "log --oneline --graph --all --decorate"
git config --global alias.last "log -1 HEAD --stat"
git config --global alias.unstage "restore --staged"
git config --global alias.amend "commit --amend --no-edit"
git config --global alias.branches "branch -a --sort=-committerdate"
git config --global alias.who "shortlog -sn --all"
```

## Tool Equivalents

| Git Command | lazygit | fugitive (Neovim) |
|-------------|---------|-------------------|
| `git status` | Main view | `:Git` |
| `git add -p` | Select hunks in staging | `:Git add -p` / `s` in `:Git` |
| `git commit` | `c` | `:Git commit` |
| `git log --graph` | Log panel | `:Git log --graph` |
| `git diff` | Files panel | `:Gdiffsplit` |
| `git blame` | blame view | `:Git blame` |
| `git merge` | `M` in branches | `:Git merge` |
| `git rebase -i` | `r` → `i` in commits | `:Git rebase -i` |
| `git stash` | `s` in files | `:Git stash` |
| `git push` | `P` | `:Git push` |
| `git pull` | `p` | `:Git pull` |

## .gitattributes Patterns

```gitattributes
* text=auto                    # Normalize line endings for all text files
*.sh text eol=lf               # Force LF for shell scripts
*.bat text eol=crlf            # Force CRLF for batch files
*.png binary                   # Treat as binary (no diff/merge/text)
*.pdf -diff                    # Suppress diff output
*.lock merge=ours              # Always keep ours during merge
docs/* export-ignore           # Exclude from git archive
*.generated linguist-generated # Hide from GitHub stats/PR diffs
```

## Git LFS

| Command | Description |
|---------|-------------|
| `git lfs install` | Initialize LFS for the repo |
| `git lfs track "*.psd"` | Track file pattern with LFS |
| `git lfs ls-files` | List tracked LFS files |
| `git lfs status` | Show LFS file status |
| `git lfs migrate import --include="*.zip"` | Migrate existing files to LFS |
| `GIT_LFS_SKIP_SMUDGE=1 git clone <url>` | Clone without downloading LFS files |

## Large Repos & Performance

| Command | Description |
|---------|-------------|
| `git clone --depth 1 <url>` | Shallow clone (latest only) |
| `git clone --filter=blob:none <url>` | Partial clone (blobless) |
| `git sparse-checkout init --cone` | Enable sparse checkout |
| `git sparse-checkout set <dir>` | Check out only specific directories |
| `git maintenance start` | Enable background maintenance |
| `git gc` | Run garbage collection |
| `git commit-graph write --reachable` | Build commit graph for faster log |
| `git count-objects -vH` | Show repo size (human-readable) |

## History Surgery

| Command | Description |
|---------|-------------|
| `git filter-repo --invert-paths --path <file>` | Remove file from all history |
| `git filter-repo --strip-blobs-bigger-than 10M` | Remove large blobs from history |
| `git filter-repo --subdirectory-filter <dir>` | Extract subdirectory as new repo |
| `git filter-repo --mailmap mailmap.txt` | Rewrite author information |
| `bfg --delete-files <file>` | BFG: remove files by name |
| `bfg --replace-text passwords.txt` | BFG: replace sensitive strings |

## Submodules & Subtree

| Command | Description |
|---------|-------------|
| `git submodule add <url> <path>` | Add a submodule |
| `git submodule update --init --recursive` | Initialize and update all submodules |
| `git submodule update --remote` | Update submodules to latest remote |
| `git clone --recurse-submodules <url>` | Clone with submodules |
| `git subtree add --prefix=<dir> <url> <branch> --squash` | Add subtree |
| `git subtree pull --prefix=<dir> <url> <branch> --squash` | Update subtree |

## Advanced Rebase

| Command | Description |
|---------|-------------|
| `git rebase --onto <new> <old> <branch>` | Transplant commits to new base |
| `git rebase -i --exec "make test"` | Run command after each rebased commit |
| `git rebase -i --autosquash` | Auto-arrange fixup!/squash! commits |
| `git rebase -i --rebase-merges` | Preserve merge commits during rebase |
| `git rebase -i --update-refs` | Update stacked branch pointers |
| `git commit --fixup=<hash>` | Create auto-fixup commit |
| `git range-diff <r1>...<r2>` | Compare two versions of a branch |

## Emergency Commands

```bash
# Undo the last commit (keep changes staged)
git reset --soft HEAD~1

# Undo the last commit (keep changes unstaged)
git reset HEAD~1

# Completely undo the last commit (DESTRUCTIVE)
git reset --hard HEAD~1

# I accidentally committed to main instead of a feature branch
git branch feature-branch    # save current work
git reset --hard HEAD~1      # undo commit on main
git switch feature-branch    # switch to feature branch

# I need to undo a pushed commit
git revert <commit-hash>     # creates an "undo" commit

# I force-pushed and need to recover
git reflog                   # find the commit before force-push
git reset --hard <hash>      # go back to it

# I deleted a branch I need
git reflog                   # find the last commit of that branch
git branch <name> <hash>     # recreate it
```
