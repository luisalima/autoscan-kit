---
status: done
started: 2026-06-12
closed: 2026-06-12
type: task
id: T7
deliverable: D2
created: 2026-06-11
links: []
---

# Rebuild the stale dist/ trees

## Objective
`dist/liwala/` and `dist/luisalima/` were built before `scripts/configure-org.sh` existed, so the derived source-of-truth copies are missing it. They were also built under the old repo name (`scanning-vulns` — since renamed to `autoscan-kit`). They're gitignored, but publishing from them would ship an incomplete kit under the wrong name.

## What we need to extract / do
- Re-run `./scripts/build-dist.sh liwala luisalima` after the source fixes land.
- Remove the leftover `dist/*/scanning-vulns/` trees from before the rename.
- Spot-check that `dist/*/autoscan-kit/scripts/configure-org.sh` is present and the README placeholder rewrite still works.

## Resolution
Closed on 2026-06-12.

Evidence:
- `./scripts/build-dist.sh liwala luisalima` rebuilt `dist/liwala/autoscan-kit`, `dist/liwala/repo-template`, `dist/luisalima/autoscan-kit`, and `dist/luisalima/repo-template`.
- Removed `dist/liwala/scanning-vulns` and `dist/luisalima/scanning-vulns`.
- Verified `dist/liwala/autoscan-kit/scripts/configure-org.sh` and `dist/luisalima/autoscan-kit/scripts/configure-org.sh` exist.
- Verified README rewrites contain `liwala/repo-template` and `luisalima/repo-template`, with no remaining `<you>/repo-template` matches in the generated owner READMEs.
- `tests/run.sh` passed on 2026-06-12.
- `shellcheck scripts/*.sh git-template/hooks/pre-commit tests/run.sh` passed on 2026-06-12.

## Output
Fresh `dist/` trees (gitignored — no tracked artifact).

## Dependencies
[[t3-fix-precommit-config-batching]], [[t6-fix-sc2115-build-dist]], and ideally [[t4-fix-publish-rebuild-flow]] — rebuild once, after the fixes.
