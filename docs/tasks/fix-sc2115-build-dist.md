---
status: todo
type: task
deliverable: D2
created: 2026-06-11
---

# Guard the rm -rf in build-dist.sh (shellcheck SC2115)

## Objective
`build-dist.sh:31` runs `rm -rf "$DIST/$owner"`. Shellcheck SC2115 flags it: if `$DIST` ever expanded empty, this becomes `rm -rf /<owner>`. Cheap insurance on the only destructive line in the repo.

## What we need to extract / do
- Change to `rm -rf "${DIST:?}/$owner"`.
- Re-run shellcheck across `scripts/*.sh` and the git hook to confirm a clean pass.

## Output
Fixed `scripts/build-dist.sh`, shellcheck clean.

## Dependencies
None. Coordinate with [[fix-publish-rebuild-flow]] if that task replaces the `rm -rf` entirely.
