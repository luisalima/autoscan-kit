---
status: done
started: 2026-06-12
closed: 2026-06-12
claimed_by: claude-code @ /Users/lu/code/liwala/autoscan-kit
output: git-template/hooks/pre-commit
type: task
id: T8
deliverable: D2
created: 2026-06-11
links: []
---

# Make the pre-commit hook scan staged content, not the working tree

## Objective
`git-template/hooks/pre-commit` passes the working-tree path to `osv-scanner --lockfile="$f"`. If the staged lockfile differs from the working tree (partial stage, edits after `git add`), the hook scans the wrong version — it can pass a commit that introduces a vuln, or block one that doesn't.

## What we need to extract / do
- Extract staged content via `git show ":$f"` to a temp file (preserving the filename so osv-scanner detects the lockfile type — e.g. `tmpdir/$(basename "$f")`) and scan that.
- Alternatively, if the complexity isn't worth it, document the limitation in a hook comment and the README's "Trade-offs to know" section.
- Test: stage a lockfile, modify it in the working tree, confirm the staged version is what gets scanned.

## Resolution
Closed on 2026-06-12. Took the fix path, not the document-the-limitation path: the hook now extracts each staged blob with `git show ":$f"` into a temp dir (preserving the relative path so osv-scanner detects the lockfile type) and scans the copy.

Evidence:
- `tests/run.sh::test_git_template_hook_scans_staged_content_not_worktree` — stages one version of `package-lock.json`, modifies the working tree, asserts the staged content is what reaches osv-scanner. Failed before the fix, passes after.
- Full suite + `shellcheck scripts/*.sh git-template/hooks/pre-commit tests/run.sh` passed on 2026-06-12.

## Output
Updated `git-template/hooks/pre-commit` (or documented trade-off).

## Dependencies
[[t9-verify-osv-scanner-v2-compat]] — same CLI-surface question affects how the temp-file scan is invoked.
