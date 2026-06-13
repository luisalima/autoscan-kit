---
status: done
started: 2026-06-11
closed: 2026-06-11
output: scripts/publish.sh
type: task
id: T4
deliverable: D1
created: 2026-06-11
links: []
---

# Make the publish/rebuild flow re-runnable

## Objective
`publish.sh` only works once per owner: `gh repo create --source=. --push` fails if the repo already exists, and `build-dist.sh` does `rm -rf "$DIST/$owner"` on every rebuild, destroying the local `.git` that any re-publish would need. The README's documented loop ("rebuild whenever the source changes and re-run publish") errors out after the first publish.

## What we need to extract / do
- Pick an approach: (a) a `sync` mode in `publish.sh` that detects an existing remote repo and force-pushes/regenerates a commit on top, or (b) have `build-dist.sh` preserve `dist/<owner>/*/.git` across rebuilds (rsync `--delete` with `--exclude .git` instead of `rm -rf`), then `publish.sh` commits and pushes incrementally.
- Make `publish.sh` idempotent: create the repo if missing, push updates if it exists.
- Update the README's "Publishing to GitHub" section to match the real behavior.

## Output
Updated `scripts/publish.sh` (and possibly `scripts/build-dist.sh`), README section corrected.

## Verification
- `tests/run.sh` covers rebuilds that preserve derived repo `.git` directories.
- `tests/run.sh` covers publish creating missing repos, publishing to existing populated repos, and marking `repo-template` as a template.
- `shellcheck scripts/*.sh git-template/hooks/pre-commit tests/run.sh`

## Dependencies
None.
