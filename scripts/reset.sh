#!/usr/bin/env bash
#
# reset.sh — Restore all exercise branches to their starting state.
#
# This script deletes and recreates exercise branches from their
# start tags. Use this if you've made changes to exercise branches
# and want to start fresh.
#
# USAGE:
#   bash scripts/reset.sh          # Reset all exercise branches
#   bash scripts/reset.sh bisect   # Reset only the bisect exercise
#
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

cd "$(git rev-parse --show-toplevel)"

# Make sure we're on main first
CURRENT_BRANCH=$(git branch --show-current)
if [[ "$CURRENT_BRANCH" != "main" ]]; then
    echo -e "${YELLOW}Switching to main branch first...${NC}"
    git checkout main
fi

reset_branch() {
    local branch="$1"
    local start_tag="$2"
    local description="$3"

    if git show-ref --verify --quiet "refs/tags/$start_tag"; then
        echo -e "${BLUE}Resetting ${branch}...${NC}"
        git branch -D "$branch" 2>/dev/null || true
        git checkout -b "$branch" "$start_tag" --quiet
        git checkout main --quiet
        echo -e "${GREEN}  ✓ ${branch} → ${start_tag} (${description})${NC}"
    else
        echo -e "${RED}  ✗ Tag '${start_tag}' not found — skipping ${branch}${NC}"
    fi
}

reset_simple_branch() {
    local branch="$1"
    local source_ref="$2"
    local description="$3"

    echo -e "${BLUE}Resetting ${branch}...${NC}"
    git branch -D "$branch" 2>/dev/null || true
    git checkout -b "$branch" "$source_ref" --quiet
    git checkout main --quiet
    echo -e "${GREEN}  ✓ ${branch} reset (${description})${NC}"
}

echo ""
echo "======================================"
echo "  Git Masterclass — Exercise Reset"
echo "======================================"
echo ""

TARGET="${1:-all}"

case "$TARGET" in
    bisect|bisect-hunt)
        reset_branch "exercise/bisect-hunt" "exercise/bisect-hunt-start" "bisect bug hunt"
        # Replay the bisect-hunt commits
        echo -e "${YELLOW}  Note: This resets to the start tag. You need to rebuild the branch.${NC}"
        echo -e "${YELLOW}  Run: bash scripts/build_repo.sh (bisect section) to fully rebuild.${NC}"
        ;;
    rebase|interactive-rebase)
        reset_branch "exercise/interactive-rebase" "exercise/interactive-rebase-start" "interactive rebase"
        echo -e "${YELLOW}  Note: This resets to the start tag. Messy commits need rebuilding.${NC}"
        ;;
    conflict|conflict-resolution)
        echo -e "${BLUE}Resetting conflict exercise branches...${NC}"
        # These need to be rebuilt from main
        git branch -D exercise/conflict-resolution 2>/dev/null || true
        git branch -D exercise/conflict-resolution-theirs 2>/dev/null || true
        echo -e "${YELLOW}  Note: Conflict branches need to be rebuilt with build_repo.sh.${NC}"
        ;;
    stash|stash-practice)
        reset_branch "exercise/stash-practice" "exercise/stash-practice-start" "stash practice"
        ;;
    reset|reset-practice)
        reset_branch "exercise/reset-practice" "exercise/reset-practice-start" "reset practice"
        ;;
    detached|detached-head)
        reset_branch "exercise/detached-head" "exercise/detached-head-start" "detached head recovery"
        ;;
    all)
        echo "Resetting ALL exercise branches..."
        echo ""

        # Exercise branches with start tags
        reset_branch "exercise/stash-practice" "exercise/stash-practice-start" "stash practice"
        reset_branch "exercise/reset-practice" "exercise/reset-practice-start" "reset practice"
        reset_branch "exercise/detached-head" "exercise/detached-head-start" "detached head recovery"

        echo ""
        echo -e "${YELLOW}Note: The following branches require the full build script to rebuild${NC}"
        echo -e "${YELLOW}since they contain multiple commits beyond their start tags:${NC}"
        echo "  - exercise/bisect-hunt (12 commits with specific bug placement)"
        echo "  - exercise/interactive-rebase (7 messy commits)"
        echo "  - exercise/conflict-resolution (conflicting changes)"
        echo ""
        echo "To fully rebuild everything, run:"
        echo "  bash scripts/build_repo.sh"
        echo ""

        # Feature and other branches (these don't need resetting typically,
        # but we can verify they exist)
        echo "Checking feature branches..."
        for branch in feature/user-auth feature/api-endpoints feature/database bugfix/login-fix experiment/refactor release/v1.0; do
            if git show-ref --verify --quiet "refs/heads/$branch"; then
                echo -e "${GREEN}  ✓ ${branch} exists${NC}"
            else
                echo -e "${RED}  ✗ ${branch} missing (run build_repo.sh to recreate)${NC}"
            fi
        done
        ;;
    *)
        echo "Usage: bash scripts/reset.sh [target]"
        echo ""
        echo "Targets:"
        echo "  all                 Reset all exercise branches (default)"
        echo "  bisect              Reset exercise/bisect-hunt"
        echo "  rebase              Reset exercise/interactive-rebase"
        echo "  conflict            Reset exercise/conflict-resolution"
        echo "  stash               Reset exercise/stash-practice"
        echo "  reset               Reset exercise/reset-practice"
        echo "  detached            Reset exercise/detached-head"
        exit 1
        ;;
esac

echo ""
echo -e "${GREEN}Done!${NC}"
echo ""
echo "Current branch: $(git branch --show-current)"
echo "Run 'git branch' to see all branches."
