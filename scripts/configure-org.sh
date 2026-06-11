#!/usr/bin/env bash
# Configure org-level Dependabot defaults; optionally backfill existing repos.
#
# Usage:  ./scripts/configure-org.sh <org> [--backfill] [--dry-run]
#
# Default mode: enables dependency graph + Dependabot alerts + security
# updates as the *default* for newly-created repos in <org>.
# Existing repos are NOT touched in default mode.
#
# --backfill: additionally enables alerts + automated security fixes on
#             every existing non-archived repo in <org>.
# --dry-run:  print the API calls without making them.

set -euo pipefail

usage() {
  echo "Usage: $0 <org> [--backfill] [--dry-run]" >&2
  exit 1
}

[[ $# -lt 1 ]] && usage
ORG="$1"; shift
BACKFILL=0
DRY=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --backfill) BACKFILL=1 ;;
    --dry-run)  DRY=1 ;;
    *) usage ;;
  esac
  shift
done

command -v gh >/dev/null || { echo "gh CLI not installed: brew install gh" >&2; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "not authed: gh auth login" >&2; exit 1; }

# Verify the target is actually an org — PATCH /orgs/* errors confusingly on users.
owner_type=$(gh api "users/$ORG" --jq .type 2>/dev/null || echo "")
if [[ "$owner_type" != "Organization" ]]; then
  echo "Error: '$ORG' is not a GitHub organization (type=${owner_type:-not-found})." >&2
  echo "For personal accounts, toggle defaults at github.com/settings/security_analysis." >&2
  exit 1
fi

run() {
  if [[ $DRY -eq 1 ]]; then
    echo "  DRY-RUN: $*"
  else
    "$@" >/dev/null
  fi
}

echo "==> setting new-repo defaults on org: $ORG"
run gh api -X PATCH "orgs/$ORG" \
  -F dependency_graph_enabled_for_new_repositories=true \
  -F dependabot_alerts_enabled_for_new_repositories=true \
  -F dependabot_security_updates_enabled_for_new_repositories=true
echo "  ✓ new repos in $ORG will inherit Dependabot alerts + security updates"

if [[ $BACKFILL -eq 1 ]]; then
  echo "==> fetching non-archived repos in $ORG"
  repos=$(gh api --paginate "orgs/$ORG/repos?type=all&per_page=100" \
            --jq '.[] | select(.archived == false) | .name')
  count=$(printf "%s" "$repos" | grep -c . || true)
  echo "  $count repo(s) to process"

  while IFS= read -r repo; do
    [[ -z "$repo" ]] && continue
    echo "  - $ORG/$repo"
    run gh api -X PUT "repos/$ORG/$repo/vulnerability-alerts"
    run gh api -X PUT "repos/$ORG/$repo/automated-security-fixes"
  done <<< "$repos"
  echo "  ✓ backfill complete"
fi

echo "done."
