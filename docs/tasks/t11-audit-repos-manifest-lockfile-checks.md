---
status: todo
type: task
id: T11
deliverable: D2
created: 2026-06-18
links: []
---

# T11. Mirror the manifest/lockfile checks into audit-repos.sh

## Objective
T1 added commit-time warnings for manifests staged without a lockfile and for floating version specifiers, but only in the pre-commit hook — it catches what *you* commit locally. `scripts/audit-repos.sh` is the drift-catcher for repos that slipped past every other layer, and it currently only checks for `dependabot.yml` and the osv-scanner workflow. Extend it so the same gaps are visible across an org's existing repos, not just at your own commit time.

## What we need to extract / do
- Decide the detection approach against the GitHub API without cloning: e.g. `gh api repos/<repo>/contents/<path>` to test for a manifest and its lockfile, then fetch + decode manifest content to grep for `"latest"`/`"*"`. This was deferred from T1 as "not cheap" because of the per-repo content fetches — confirm the cost is acceptable (rate limits, repo count) or gate it behind a flag.
- Report, per repo: manifest present without a lockfile; floating specifiers in `package.json`/`composer.json`; `:latest` base image in a Dockerfile. Keep the existing `ok`/`MISSING` output style.
- Consider a `--deep` (or similar) flag so the default audit stays fast and only does content fetches on request.
- Keep parity with the hook's rules (same manifest→lockfile pairs, same floating-version patterns, untagged `FROM` not flagged) so the two layers don't disagree.

## Done when
- `audit-repos.sh` reports manifests-without-lockfiles and floating specifiers for an org's repos, behind an opt-in flag if the content fetches are expensive.
- Detection rules match T1's hook so the layers agree.
- `shellcheck` stays clean.

## Output
Updated `scripts/audit-repos.sh`.

## Dependencies
[[t1-hook-manifest-lockfile-check]] — mirrors its detection rules; keep them in sync.
