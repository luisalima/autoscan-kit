---
status: done
started: 2026-06-18
closed: 2026-06-18
claimed_by: claude-code @ /Users/lu/code/liwala/autoscan-kit
output: scripts/audit-repos.sh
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

## Resolution
Closed on 2026-06-18. Added a `--deep` flag to `scripts/audit-repos.sh` (default mode unchanged: just the dependabot/osv-scanner presence checks).

Approach to keep API cost bounded:
- One tree fetch per repo (`git/trees/<default-branch>?recursive=1`) gives every path at any depth, so the **manifest-without-lockfile** check needs no per-file calls — it just looks for the sibling lockfile in the tree listing. Same manifest→lockfile pairs as the hook.
- Only the **floating-specifier** check fetches file content (raw `contents` call per `package.json`/`composer.json`/Dockerfile found) — that's the expensive part, so the whole deep pass is gated behind `--deep`.
- Default branch comes from the existing `gh repo list` call (added `defaultBranchRef`), so no extra per-repo call for it.

Parity with `git-template/hooks/pre-commit`: same lockfile map, same `"latest"`/`"*"` pattern, same `:latest`-only Docker rule (untagged `FROM` not flagged).

Verification:
- `tests/run.sh` adds `test_audit_default_mode_skips_deep_checks` and `test_audit_deep_flags_missing_lockfile_and_floating`, driven by a fake `gh` serving a canned repo tree + file contents. Both were red before the rewrite, green after.
- Full suite (11 tests) + `shellcheck scripts/*.sh git-template/hooks/pre-commit tests/run.sh` pass on 2026-06-18.
- README Layer 4 documents `--deep`.

## Done when
- `audit-repos.sh` reports manifests-without-lockfiles and floating specifiers for an org's repos, behind an opt-in flag if the content fetches are expensive.
- Detection rules match T1's hook so the layers agree.
- `shellcheck` stays clean.

## Output
Updated `scripts/audit-repos.sh`.

## Dependencies
[[t1-hook-manifest-lockfile-check]] — mirrors its detection rules; keep them in sync.
