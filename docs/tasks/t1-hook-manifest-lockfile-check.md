---
status: done
started: 2026-06-12
closed: 2026-06-12
claimed_by: claude-code @ /Users/lu/code/liwala/autoscan-kit
output: git-template/hooks/pre-commit
type: task
id: T1
deliverable: D2
created: 2026-06-12
links: []
---

# T1. Warn on manifests staged without lockfiles and on floating version specifiers

## Objective
The kit only scans lockfiles, so a repo (or commit) with a manifest but no lockfile gets zero commit-time coverage, and floating specifiers like `"latest"` / `"*"` in manifests make resolution unreviewable even when a lockfile exists. Add a commit-time check that closes both holes.

## What we need to extract / do
- In `git-template/hooks/pre-commit`, detect when a manifest is staged without its corresponding lockfile (staged or already committed). Pairs to cover: `package.json` → `package-lock.json`/`yarn.lock`/`pnpm-lock.yaml`, `pyproject.toml` → `poetry.lock`/`uv.lock` (or pinned `requirements*.txt`), `Cargo.toml` → `Cargo.lock`, `Gemfile` → `Gemfile.lock`, `go.mod` → `go.sum`, `composer.json` → `composer.lock`.
- Flag floating version specifiers in staged manifests: `"latest"` / `"*"` ranges in `package.json`, and `FROM <image>:latest` (or no tag) in staged Dockerfiles.
- Decide warn vs. block for each check (suggest: warn for missing lockfile, since some repos legitimately omit them; warn for floating specifiers too — keep `SKIP_OSV=1` as the bypass either way).
- Mirror the same checks in `scripts/audit-repos.sh` only if cheap; otherwise note as follow-up.
- Document the new behavior in the hook header comment and the README.
- Tests in `tests/run.sh`: manifest staged without lockfile triggers the warning; manifest + lockfile staged together does not; `"latest"` in a staged `package.json` is flagged.

## Resolution
Closed on 2026-06-12. Decisions made during implementation:
- **Warn, never block**, for both checks; `SKIP_OSV=1` still bypasses everything.
- Dockerfiles: only an explicit `:latest` tag is flagged. Untagged `FROM` lines are skipped — they false-positive on multi-stage build references (`FROM builder`) and `FROM scratch`.
- `pyproject.toml` is satisfied by `poetry.lock`, `uv.lock`, or a tracked `requirements.txt`.
- A lockfile counts whether staged or already tracked (checked via `git cat-file -e :path` against the index).
- Mirroring the checks in `scripts/audit-repos.sh` was skipped — it needs per-repo content fetches, which fails the "only if cheap" bar. Open a follow-up task if wanted.

Evidence:
- `tests/run.sh`: `test_hook_warns_on_manifest_without_lockfile`, `test_hook_quiet_when_manifest_has_lockfile`, `test_hook_warns_on_floating_version_specifiers` — red before the change, green after.
- Full suite (9 tests) + `shellcheck scripts/*.sh git-template/hooks/pre-commit tests/run.sh` passed on 2026-06-12.

## Done when
- Staging a covered manifest without its lockfile produces a warning (or block, per the decision above) from the pre-commit hook.
- Staging a `package.json` containing `"latest"` or `"*"` version specifiers produces a warning.
- Both behaviors are covered by tests in `tests/run.sh` and documented in the README.
- `shellcheck` stays clean.

## Output
Updated `git-template/hooks/pre-commit`, `tests/run.sh`, `README.md`.

## Dependencies
None hard. Touches the same hook as [[t8-hook-scan-staged-lockfiles]] — coordinate or sequence the two edits to avoid conflicts.
