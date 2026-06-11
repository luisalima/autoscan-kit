---
status: todo
type: task
deliverable: D2
created: 2026-06-11
---

# Make the pre-commit hook scan staged content, not the working tree

## Objective
`git-template/hooks/pre-commit` passes the working-tree path to `osv-scanner --lockfile="$f"`. If the staged lockfile differs from the working tree (partial stage, edits after `git add`), the hook scans the wrong version — it can pass a commit that introduces a vuln, or block one that doesn't.

## What we need to extract / do
- Extract staged content via `git show ":$f"` to a temp file (preserving the filename so osv-scanner detects the lockfile type — e.g. `tmpdir/$(basename "$f")`) and scan that.
- Alternatively, if the complexity isn't worth it, document the limitation in a hook comment and the README's "Trade-offs to know" section.
- Test: stage a lockfile, modify it in the working tree, confirm the staged version is what gets scanned.

## Output
Updated `git-template/hooks/pre-commit` (or documented trade-off).

## Dependencies
[[verify-osv-scanner-v2-compat]] — same CLI-surface question affects how the temp-file scan is invoked.
