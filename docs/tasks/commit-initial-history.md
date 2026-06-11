---
status: done
closed: 2026-06-11
type: task
deliverable: D1
created: 2026-06-11
---

# Commit the initial history

## Objective
The repo has zero commits — everything is staged on `main` but nothing exists in history. Nothing can be published or shared until this lands.

## What we need to extract / do
- Make the initial commit of the staged files (`.gitignore`, `README.md`, `git-template/`, `repo-template/`, `scripts/`).
- Decide whether to land the known bug fixes ([[fix-precommit-config-batching]], [[fix-publish-rebuild-flow]], [[fix-sc2115-build-dist]]) first or as follow-up commits — either is fine, but the publish flow snapshots this repo's content into dist/, so fixing before first publish avoids shipping known bugs downstream.

## Output
Initial commit(s) on `main`.

## Verification
- Initial commit exists on `main`: `6693581 Initial autoscan kit`.

## Dependencies
None hard; ideally the D1 bug-fix tasks land first or immediately after.
