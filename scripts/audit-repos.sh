#!/usr/bin/env bash
# Audit GitHub repos for missing security files and dependency hygiene.
#
# Usage: ./audit-repos.sh [owner] [--deep]    # owner defaults to @me
#
# Default mode checks for the recommended security files (dependabot.yml,
# osv-scanner workflow) — one lightweight API call each.
#
# --deep additionally flags, per repo:
#   - a manifest committed without its lockfile (zero scan coverage)
#   - floating version specifiers ("latest"/"*" in package.json/composer.json,
#     a :latest base image in a Dockerfile)
# These rules mirror git-template/hooks/pre-commit. --deep is opt-in because it
# fetches the repo tree plus the content of each manifest/Dockerfile it finds.

set -euo pipefail

OWNER="@me"
DEEP=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --deep) DEEP=1 ;;
    -*) echo "unknown option: $1" >&2; exit 1 ;;
    *)  OWNER="$1" ;;
  esac
  shift
done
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

# Manifest -> candidate lockfiles. Parity with git-template/hooks/pre-commit.
lockfiles_for() {
  case "$1" in
    package.json)   echo "package-lock.json yarn.lock pnpm-lock.yaml" ;;
    pyproject.toml) echo "poetry.lock uv.lock requirements.txt" ;;
    Cargo.toml)     echo "Cargo.lock" ;;
    Gemfile)        echo "Gemfile.lock" ;;
    go.mod)         echo "go.sum" ;;
    composer.json)  echo "composer.lock" ;;
  esac
}

deep_check() {
  local repo="$1" branch="$2"
  local tree
  if ! tree="$(gh api "repos/$repo/git/trees/$branch?recursive=1" --jq '.tree[].path' 2>/dev/null)"; then
    printf "  (deep) could not read tree for %s\n" "$branch"
    return
  fi

  local path base dir locks lock lock_path found
  while IFS= read -r path; do
    [[ -z "$path" ]] && continue
    base="${path##*/}"
    dir="${path%/*}"
    [[ "$dir" == "$path" ]] && dir="."

    # manifest without a lockfile
    locks="$(lockfiles_for "$base")"
    if [[ -n "$locks" ]]; then
      found=0
      for lock in $locks; do
        lock_path="$lock"
        [[ "$dir" != "." ]] && lock_path="$dir/$lock"
        if grep -qxF "$lock_path" <<<"$tree"; then
          found=1
          break
        fi
      done
      [[ $found -eq 0 ]] && printf "  WARN    %s — no lockfile (%s); nothing to scan\n" "$path" "$locks"
    fi

    # floating version specifiers (needs file content)
    case "$base" in
      package.json|composer.json)
        if gh api "repos/$repo/contents/$path" -H "Accept: application/vnd.github.raw" 2>/dev/null \
             | grep -qE '":[[:space:]]*"(latest|\*)"'; then
          printf "  WARN    %s — floating version specifier (\"latest\"/\"*\")\n" "$path"
        fi
        ;;
      Dockerfile|Dockerfile.*)
        if gh api "repos/$repo/contents/$path" -H "Accept: application/vnd.github.raw" 2>/dev/null \
             | grep -qiE '^[[:space:]]*FROM[[:space:]]+[^[:space:]]+:latest([[:space:]]|$)'; then
          printf "  WARN    %s — :latest base image; pin a tag or digest\n" "$path"
        fi
        ;;
    esac
  done <<< "$tree"
}

gh repo list "$OWNER" --no-archived --json nameWithOwner,defaultBranchRef -L "$LIMIT" \
  --jq '.[] | "\(.nameWithOwner)\t\(.defaultBranchRef.name // "")"' \
  | while IFS=$'\t' read -r repo branch; do
      [[ -z "$repo" ]] && continue
      echo "== $repo =="
      check "$repo" ".github/dependabot.yml"
      check "$repo" ".github/workflows/osv-scanner.yml"
      if [[ $DEEP -eq 1 ]]; then
        if [[ -n "$branch" ]]; then
          deep_check "$repo" "$branch"
        else
          printf "  (deep) no default branch (empty repo?)\n"
        fi
      fi
    done
