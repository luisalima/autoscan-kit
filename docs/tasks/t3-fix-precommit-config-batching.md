---
status: done
started: 2026-06-11
closed: 2026-06-11
output: repo-template/.pre-commit-config.yaml
type: task
id: T3
deliverable: D1
created: 2026-06-11
links: []
---

# Fix multi-lockfile batching bug in .pre-commit-config.yaml

## Objective
`repo-template/.pre-commit-config.yaml` uses `entry: osv-scanner --lockfile` with `pass_filenames: true`. The pre-commit framework batches all matched filenames into one invocation, so two staged lockfiles produce `osv-scanner --lockfile a b` — `b` is treated as a positional path, not a lockfile flag. The hook silently misbehaves exactly when it matters most.

## What we need to extract / do
- Change the entry to loop per file, e.g. `entry: bash -c 'for f; do osv-scanner --lockfile="$f" || exit 1; done' --`, or use an official osv-scanner pre-commit hook if one exists.
- Test with two lockfiles staged at once (e.g. `package-lock.json` + `requirements.txt`).
- Keep behavior consistent with `git-template/hooks/pre-commit`, which already loops correctly.

## Output
Fixed `repo-template/.pre-commit-config.yaml`.

## Verification
- `tests/run.sh` covers two filenames passed to the pre-commit entry and verifies two separate `osv-scanner scan -L <lockfile>` calls.
- `shellcheck scripts/*.sh git-template/hooks/pre-commit tests/run.sh`

## Dependencies
[[t9-verify-osv-scanner-v2-compat]] — the correct entry syntax depends on which osv-scanner CLI version we target.
