---
status: done
started: 2026-06-11
closed: 2026-06-11
output: git-template/hooks/pre-commit
type: task
id: T9
deliverable: D2
created: 2026-06-11
links: []
---

# Verify osv-scanner v2 CLI compatibility

## Objective
The hook and pre-commit config use the v1-style `osv-scanner --lockfile` flag. osv-scanner v2 restructured the CLI around `scan source -L`, and `brew install osv-scanner` now ships v2.x. If the old flag is removed or deprecated, the hook degrades exactly where it's supposed to protect.

## What we need to extract / do
- Check the installed version (`osv-scanner --version`) and run the hook's invocation form against a real lockfile.
- Confirm whether `--lockfile` still works on v2, is deprecated, or fails.
- Decide the minimum supported version and update the invocation in `git-template/hooks/pre-commit` and `repo-template/.pre-commit-config.yaml` accordingly (possibly with a version-detect fallback).
- Note the supported version in the README install instructions.

## Output
A verified, documented invocation; updates to the hook/config if needed.

## Verification
- Official OSV-Scanner V2 usage documents `osv-scanner scan -L package-lock.json` for lockfile scans.
- `git-template/hooks/pre-commit` and `repo-template/.pre-commit-config.yaml` now use `osv-scanner scan -L`.
- `README.md` notes that v2.x is expected and shows the hook invocation form.
- `tests/run.sh`
- `shellcheck scripts/*.sh git-template/hooks/pre-commit tests/run.sh`

## Dependencies
None — do this first; [[t3-fix-precommit-config-batching]] and [[t8-hook-scan-staged-lockfiles]] depend on the answer.
