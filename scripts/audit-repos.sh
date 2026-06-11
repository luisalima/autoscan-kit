#!/usr/bin/env bash
# Audit GitHub repos for missing security files (dependabot.yml, osv-scanner workflow).
# Usage: ./audit-repos.sh [owner]    # defaults to @me

set -euo pipefail

OWNER="${1:-@me}"
LIMIT="${LIMIT:-200}"

if ! command -v gh >/dev/null 2>&1; then
  echo "gh CLI not installed: brew install gh" >&2
  exit 1
fi

check() {
  local repo="$1" path="$2"
  if gh api "repos/$repo/contents/$path" >/dev/null 2>&1; then
    printf "  ok      %s\n" "$path"
  else
    printf "  MISSING %s\n" "$path"
  fi
}

gh repo list "$OWNER" --no-archived --json nameWithOwner -L "$LIMIT" --jq '.[].nameWithOwner' \
  | while IFS= read -r repo; do
      echo "== $repo =="
      check "$repo" ".github/dependabot.yml"
      check "$repo" ".github/workflows/osv-scanner.yml"
    done
