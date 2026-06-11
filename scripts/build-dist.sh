#!/usr/bin/env bash
# Build per-owner dist directories ready to push as separate GitHub repos.
#
# Usage:  ./scripts/build-dist.sh <owner> [<owner>...]
# Output: dist/<owner>/autoscan-kit/    (source-of-truth repo content)
#         dist/<owner>/repo-template/   (standalone template repo content)
#
# The <you>/repo-template placeholders in autoscan-kit/README.md are
# rewritten to <owner>/repo-template for each owner.

set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <owner> [<owner>...]" >&2
  echo "Example: $0 liwala luisalima" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST="$SRC_ROOT/dist"

command -v rsync >/dev/null || { echo "rsync required" >&2; exit 1; }

for owner in "$@"; do
  echo "==> building dist for: $owner"

  out_sv="$DIST/$owner/autoscan-kit"
  out_rt="$DIST/$owner/repo-template"

  mkdir -p "$out_sv" "$out_rt"

  # Source-of-truth content (excludes .git and dist itself).
  rsync -a \
    --delete \
    --exclude '.git' \
    --exclude 'dist' \
    "$SRC_ROOT/" "$out_sv/"

  # Standalone template content (just repo-template's children).
  rsync -a \
    --delete \
    --exclude '.git' \
    "$SRC_ROOT/repo-template/" "$out_rt/"

  # Rewrite README placeholders for this owner.
  # Portable sed: -i.bak works on both macOS and GNU.
  sed -i.bak "s|<you>/repo-template|$owner/repo-template|g" "$out_sv/README.md"
  rm -f "$out_sv/README.md.bak"

  echo "  ✓ $out_sv"
  echo "  ✓ $out_rt"
done

echo ""
echo "Inspect: ls -la dist/"
echo "Publish: ./scripts/publish.sh <owner>"
