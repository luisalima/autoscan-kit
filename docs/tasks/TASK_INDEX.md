> Frontmatter is the source of truth. This index is a derived view — if they disagree, read the individual .md files.

## D1 — Release blockers

- [ ] [Commit the initial history](commit-initial-history.md) — `todo`
- [x] [Fix multi-lockfile batching bug in .pre-commit-config.yaml](fix-precommit-config-batching.md) — `done` → repo-template/.pre-commit-config.yaml
- [x] [Make the publish/rebuild flow re-runnable](fix-publish-rebuild-flow.md) — `done` → scripts/publish.sh
- [x] [Rename repo to autoscan-kit](rename-repo-to-autoscan-kit.md) — `done`

## D2 — Hardening

- [ ] [Guard the rm -rf in build-dist.sh (shellcheck SC2115)](fix-sc2115-build-dist.md) — `todo`
- [ ] [Rebuild the stale dist/ trees](rebuild-stale-dist.md) — `todo`
- [ ] [Make the pre-commit hook scan staged content, not the working tree](hook-scan-staged-lockfiles.md) — `todo`
- [x] [Verify osv-scanner v2 CLI compatibility](verify-osv-scanner-v2-compat.md) — `done` → git-template/hooks/pre-commit

## Open questions

_None yet._
