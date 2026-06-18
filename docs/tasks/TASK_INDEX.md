> Frontmatter is the source of truth. This index is a derived view — if they disagree, read the individual .md files.

## D1 — Release blockers

- [x] [T2. Commit the initial history](t2-commit-initial-history.md) — `done`
- [x] [T3. Fix multi-lockfile batching bug in .pre-commit-config.yaml](t3-fix-precommit-config-batching.md) — `done` → repo-template/.pre-commit-config.yaml
- [x] [T4. Make the publish/rebuild flow re-runnable](t4-fix-publish-rebuild-flow.md) — `done` → scripts/publish.sh
- [x] [T5. Rename repo to autoscan-kit](t5-rename-repo-to-autoscan-kit.md) — `done`

## D2 — Hardening

- [x] [T1. Warn on manifests staged without lockfiles and on floating version specifiers](t1-hook-manifest-lockfile-check.md) — `done` → git-template/hooks/pre-commit
- [x] [T6. Guard the rm -rf in build-dist.sh (shellcheck SC2115)](t6-fix-sc2115-build-dist.md) — `done`
- [x] [T7. Rebuild the stale dist/ trees](t7-rebuild-stale-dist.md) — `done`
- [x] [T8. Make the pre-commit hook scan staged content, not the working tree](t8-hook-scan-staged-lockfiles.md) — `done` → git-template/hooks/pre-commit
- [x] [T9. Verify osv-scanner v2 CLI compatibility](t9-verify-osv-scanner-v2-compat.md) — `done` → git-template/hooks/pre-commit
- [x] [T10. Add CI that runs tests/run.sh and shellcheck on this repo](t10-add-ci-for-tests-and-shellcheck.md) — `done` → .github/workflows/ci.yml
- [x] [T11. Mirror the manifest/lockfile checks into audit-repos.sh](t11-audit-repos-manifest-lockfile-checks.md) — `done` → scripts/audit-repos.sh
- [ ] [T12. Add an opt-in auto-pin (--fix) mode for floating version specifiers](t12-hook-autopin-floating-versions.md) — `todo`
- [ ] [T13. Spike: an IoC / zero-day supply-chain detection layer](t13-spike-ioc-zeroday-layer.md) — `todo`

## Open questions

_None yet._
