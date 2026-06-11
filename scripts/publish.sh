#!/usr/bin/env bash
# Publish a built dist to GitHub as two repos: <owner>/autoscan-kit
# and <owner>/repo-template (the latter flagged as a template repository).
#
# Usage:  ./scripts/publish.sh <owner> [--public|--private]
# Run    ./scripts/build-dist.sh <owner>  first.

set -euo pipefail

usage() {
  echo "Usage: $0 <owner> [--public|--private]" >&2
  exit 1
}

[[ $# -lt 1 ]] && usage
OWNER="$1"; shift
VISIBILITY="--public"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --public)  VISIBILITY="--public"  ;;
    --private) VISIBILITY="--private" ;;
    *) usage ;;
  esac
  shift
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIST="$(cd "$SCRIPT_DIR/.." && pwd)/dist/$OWNER"

[[ -d "$DIST" ]] || { echo "no dist for $OWNER — run build-dist.sh first" >&2; exit 1; }
command -v gh >/dev/null || { echo "gh CLI not installed: brew install gh" >&2; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "not authed: gh auth login" >&2; exit 1; }

publish_repo() {
  local dir="$1" name="$2" desc="$3"
  local repo="$OWNER/$name" remote_url
  echo "==> $OWNER/$name"
  (
    cd "$dir"

    if [[ ! -d .git ]]; then
      git init -q -b main
    fi

    if gh repo view "$repo" >/dev/null 2>&1; then
      remote_url="$(gh repo view "$repo" --json url --jq .url)"
    else
      gh repo create "$repo" \
        $VISIBILITY \
        --description "$desc"
      remote_url="$(gh repo view "$repo" --json url --jq .url)"
    fi

    if git remote get-url origin >/dev/null 2>&1; then
      git remote set-url origin "$remote_url"
    else
      git remote add origin "$remote_url"
    fi

    if ! git rev-parse --verify HEAD >/dev/null 2>&1; then
      if git ls-remote --exit-code --heads origin main >/dev/null 2>&1; then
        git fetch -q origin main
        git update-ref refs/heads/main FETCH_HEAD
        git symbolic-ref HEAD refs/heads/main
      fi
    fi

    git add -A
    if git diff --cached --quiet; then
      if git rev-parse --verify HEAD >/dev/null 2>&1; then
        echo "  no changes"
      else
        git commit --allow-empty -q -m "initial commit"
      fi
    else
      if git rev-parse --verify HEAD >/dev/null 2>&1; then
        git commit -q -m "sync from autoscan-kit"
      else
        git commit -q -m "initial commit"
      fi
    fi

    git push -u origin main
  )
}

publish_repo "$DIST/autoscan-kit" "autoscan-kit" \
  "Automated dependency vulnerability scanning across local + CI + org defaults."

publish_repo "$DIST/repo-template" "repo-template" \
  "Starter template with Dependabot + OSV-Scanner CI baked in."

echo "==> marking $OWNER/repo-template as a template repository"
gh api -X PATCH "repos/$OWNER/repo-template" -f is_template=true >/dev/null
echo "✓ done"
