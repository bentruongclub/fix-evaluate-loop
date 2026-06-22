#!/usr/bin/env bash
# One-time setup: authenticate, then create + push the public repo.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
GH="${GH:-$HOME/bin/gh}"
REPO_NAME="${REPO_NAME:-fix-evaluate-loop}"

if ! command -v "$GH" >/dev/null 2>&1; then
  echo "gh not found. Install: https://cli.github.com/ (or set GH=path/to/gh)"
  exit 1
fi

if ! "$GH" auth status >/dev/null 2>&1; then
  echo "GitHub login required (one time)."
  echo "Run: $GH auth login"
  echo "  - GitHub.com → HTTPS → Login with browser (or paste token)"
  exit 1
fi

cd "$REPO_DIR"

if [[ -z "$(git status --porcelain)" ]]; then
  echo "Working tree clean."
else
  git add -A
  git commit -m "Update fix-evaluate-loop skill"
fi

if git remote get-url origin >/dev/null 2>&1; then
  echo "Remote already set: $(git remote get-url origin)"
else
  "$GH" repo create "$REPO_NAME" \
    --public \
    --source=. \
    --remote=origin \
    --description "Agent skill: fix → evaluate → loop until the task is actually done"
fi

git push -u origin main
echo ""
echo "Published: $("$GH" repo view --json url -q .url)"