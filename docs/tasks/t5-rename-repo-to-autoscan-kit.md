---
status: done
type: task
id: T5
deliverable: D1
created: 2026-06-11
closed: 2026-06-11
links: []
---

# Rename repo to autoscan-kit

## Objective
`scanning-vulns` described the topic, not the point. `autoscan-kit` carries the repo's thesis — scanning that fires automatically, packaged as a kit.

## What we need to extract / do
- ~~Update README title and `<owner>/scanning-vulns` publishing reference.~~
- ~~Update `scripts/build-dist.sh` (dist output path + header comment).~~
- ~~Update `scripts/publish.sh` (published repo name + header comment).~~
- Remaining for the user (outside this working copy's control):
  - Rename the local directory if desired: `mv ~/code/liwala/scanning-vulns ~/code/liwala/autoscan-kit`.
  - If a GitHub repo was already created under the old name, rename it in repo Settings (GitHub redirects the old URL).

## Output
Renamed references in `README.md`, `scripts/build-dist.sh`, `scripts/publish.sh`. Stale `dist/` cleanup is covered by [[t7-rebuild-stale-dist]].

## Dependencies
None.
