---
status: todo
type: task
deliverable: D2
created: 2026-06-11
---

# Rebuild the stale dist/ trees

## Objective
`dist/liwala/` and `dist/luisalima/` were built before `scripts/configure-org.sh` existed, so the derived source-of-truth copies are missing it. They were also built under the old repo name (`scanning-vulns` — since renamed to `autoscan-kit`). They're gitignored, but publishing from them would ship an incomplete kit under the wrong name.

## What we need to extract / do
- Re-run `./scripts/build-dist.sh liwala luisalima` after the source fixes land.
- Remove the leftover `dist/*/scanning-vulns/` trees from before the rename.
- Spot-check that `dist/*/autoscan-kit/scripts/configure-org.sh` is present and the README placeholder rewrite still works.

## Output
Fresh `dist/` trees (gitignored — no tracked artifact).

## Dependencies
[[fix-precommit-config-batching]], [[fix-sc2115-build-dist]], and ideally [[fix-publish-rebuild-flow]] — rebuild once, after the fixes.
