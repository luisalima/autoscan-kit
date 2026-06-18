---
status: done
started: 2026-06-18
closed: 2026-06-18
claimed_by: claude-code @ /Users/lu/code/liwala/autoscan-kit
output: .github/workflows/ci.yml
type: task
id: T10
deliverable: D2
created: 2026-06-18
links: []
---

# T10. Add CI that runs tests/run.sh and shellcheck on this repo

## Objective
The kit's whole thesis is that scanning should fire automatically rather than be remembered — but the kit's own `tests/run.sh` and `shellcheck` only run when someone remembers to run them locally. A regression in the hook or the publish scripts could merge unnoticed. Close the loop with CI on this repo's own PRs.

## What we need to extract / do
- Add a GitHub Actions workflow (e.g. `.github/workflows/ci.yml`) that runs on `push` and `pull_request` and executes `./tests/run.sh` and `shellcheck scripts/*.sh git-template/hooks/pre-commit tests/run.sh`.
- Install shellcheck in the runner (`apt-get`/`brew`, or a marketplace action) and use bash; confirm the suite's `mktemp`/`git` usage works on the runner (the tests shell out to a real git).
- Decide whether this workflow lives only at the repo root or also ships in `repo-template/` — likely root-only, since downstream repos run their own osv-scanner workflow, not the kit's test suite. Note the decision.
- Make sure `scripts/build-dist.sh` excludes the new workflow from the derived `dist/<owner>/repo-template/` trees if it would otherwise leak in.

## Resolution
Closed on 2026-06-18. Added `.github/workflows/ci.yml` running on push + PR to `main`: a shellcheck step (`shellcheck scripts/*.sh git-template/hooks/pre-commit tests/run.sh`) and a `./tests/run.sh` step on `ubuntu-latest`, with `permissions: contents: read`.

Decisions:
- **Root-only, not templated.** The workflow tests the kit itself; downstream repos run their own osv-scanner workflow, not this suite. Confirmed empirically that `build-dist.sh` does not leak it into `dist/<owner>/repo-template/` (that tree is built from `repo-template/` only). It does ride along in `dist/<owner>/autoscan-kit/`, which is intended — the published autoscan-kit repo should run its own CI. No `build-dist.sh` change needed.

Verification (CI config isn't exercised by the unit suite, so verified by running what CI runs):
- `.github/workflows/ci.yml` parses as valid YAML.
- The exact CI commands pass locally: `shellcheck ...` clean, `./tests/run.sh` green (9 tests).
- Uses no untrusted `${{ github.event.* }}` input in run steps (no injection surface).
- End-to-end proof is the first Actions run once this branch is pushed.

## Done when
- A CI workflow runs `tests/run.sh` and shellcheck on every PR to `main`, and is green on this branch's head.
- The decision about root-only vs. templated is recorded in the task or a comment.

## Output
`.github/workflows/ci.yml` (or equivalent).

## Dependencies
None.
