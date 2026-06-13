---
status: done
started: 2026-06-12
closed: 2026-06-12
type: task
id: T6
deliverable: D2
created: 2026-06-11
links: []
---

# Guard the rm -rf in build-dist.sh (shellcheck SC2115)

## Objective
`build-dist.sh:31` runs `rm -rf "$DIST/$owner"`. Shellcheck SC2115 flags it: if `$DIST` ever expanded empty, this becomes `rm -rf /<owner>`. Cheap insurance on the only destructive line in the repo.

## What we need to extract / do
- Change to `rm -rf "${DIST:?}/$owner"`.
- Re-run shellcheck across `scripts/*.sh` and the git hook to confirm a clean pass.

## Resolution
Closed by audit on 2026-06-12. D1 removed the destructive owner-root delete entirely: `scripts/build-dist.sh` now creates `dist/<owner>/autoscan-kit` and `dist/<owner>/repo-template`, then refreshes each with `rsync -a --delete --exclude '.git'`.

Evidence:
- `scripts/build-dist.sh` contains no `rm -rf`.
- `shellcheck scripts/*.sh git-template/hooks/pre-commit tests/run.sh` passed on 2026-06-12.

## Output
No new tracked artifact; `scripts/build-dist.sh` was already rewritten by [[t4-fix-publish-rebuild-flow]].

## Dependencies
None. Coordinate with [[t4-fix-publish-rebuild-flow]] if that task replaces the `rm -rf` entirely.
