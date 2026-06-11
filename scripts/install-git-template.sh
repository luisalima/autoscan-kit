#!/usr/bin/env bash
# Install the pre-commit hook into your global git template directory.
# Idempotent. Re-running updates the hook in place.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOK_SRC="$SCRIPT_DIR/../git-template/hooks/pre-commit"
TEMPLATE_DST="${GIT_TEMPLATE_DIR:-$HOME/.git_template}"

existing=$(git config --global --get init.templateDir 2>/dev/null || true)
if [[ -n "$existing" && "$existing" != "$TEMPLATE_DST" && "${FORCE:-0}" != "1" ]]; then
  echo "init.templateDir is already set to: $existing" >&2
  echo "Refusing to switch it. Either:" >&2
  echo "  - install into the existing dir: GIT_TEMPLATE_DIR=$existing $0" >&2
  echo "  - or override:                   FORCE=1 $0" >&2
  exit 1
fi

mkdir -p "$TEMPLATE_DST/hooks"
cp "$HOOK_SRC" "$TEMPLATE_DST/hooks/pre-commit"
chmod +x "$TEMPLATE_DST/hooks/pre-commit"

git config --global init.templateDir "$TEMPLATE_DST"

echo "✓ Installed pre-commit hook into: $TEMPLATE_DST/hooks/"
echo "✓ git config --global init.templateDir = $TEMPLATE_DST"
echo ""
echo "All future 'git init' / 'git clone' will inherit this hook."
echo "To apply to an existing repo:  cd <repo> && git init"
