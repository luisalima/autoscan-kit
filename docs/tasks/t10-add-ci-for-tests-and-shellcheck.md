---
status: todo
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

## Done when
- A CI workflow runs `tests/run.sh` and shellcheck on every PR to `main`, and is green on this branch's head.
- The decision about root-only vs. templated is recorded in the task or a comment.

## Output
`.github/workflows/ci.yml` (or equivalent).

## Dependencies
None.
