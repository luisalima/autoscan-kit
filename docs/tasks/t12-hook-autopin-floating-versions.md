---
status: todo
type: task
id: T12
deliverable: D2
created: 2026-06-18
links: []
depends_on: [T1]
---

# T12. Add an opt-in auto-pin (--fix) mode for floating version specifiers

## Objective
T1 made the pre-commit hook *warn* on floating specifiers (`"latest"`/`"*"`); the comparison with pin-guard showed the more complete answer is to *pin* them to exact versions. Add an opt-in fix mode so the hook (or a small companion script) can rewrite floating specifiers in staged manifests to the exact resolved version, closing the loop on the same gap T1 detects.

## What we need to extract / do
- Add an opt-in pin action — decide between a `--fix` flag on the hook flow vs. a standalone `scripts/pin.sh` invoked manually (lean toward a standalone script so the commit-time hook stays read-only and never silently rewrites a commit).
- Resolve the exact version **offline from the lockfile** (the resolved version already recorded in `package-lock.json`/`yarn.lock`/`pnpm-lock.yaml`, `composer.lock`), so the tool stays dependency-free and makes no network calls. If no lockfile is present, do not guess — defer to T1's existing "manifest without lockfile" warning.
- Scope to the manifests T1 already flags for floating specifiers: `package.json`, `composer.json`. (Docker `:latest` is a separate shape — note whether it's in or out of scope; pinning an image to a digest needs a registry call, so likely out for the offline-only version.)
- Keep the rewrite reviewable: change only the version field, preserve formatting/key order as much as possible, and print a diff/summary of what changed.
- Update the README (Layer 1 / trade-offs) to document the pin workflow and its offline-from-lockfile constraint.

## Done when
- A documented, opt-in command pins floating `"latest"`/`"*"` specifiers in `package.json`/`composer.json` to the exact version from the lockfile, and is a no-op when there is nothing to pin or no lockfile exists.
- Behavior is covered by tests in `tests/run.sh` (floating spec + lockfile → pinned; no lockfile → unchanged, defers to T1 warning).
- `shellcheck` stays clean; the commit-time hook remains non-rewriting unless the user opts in.

## Output
A pin command (`scripts/pin.sh` or hook `--fix`), tests, README updates.

## Dependencies
[[t1-hook-manifest-lockfile-check]] — reuses its floating-specifier detection rules; keep them in sync. Compare against pin-guard's `pin.py` for prior art.
