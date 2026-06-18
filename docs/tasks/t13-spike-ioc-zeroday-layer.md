---
status: todo
type: task
id: T13
deliverable: D2
created: 2026-06-18
links: []
---

# T13. Spike: an IoC / zero-day supply-chain detection layer

## Objective
autoscan-kit scans for *known* vulnerabilities via the OSV database, which structurally lags real-world npm/pip compromises — a freshly-hijacked or typosquatted package isn't in any advisory yet. pin-guard targets exactly this gap with an IoC database plus heuristics (obfuscation markers, oversized config files with whitespace runs, install-time scripts, recently-published versions). This spike explores whether and how autoscan-kit should add a fifth layer for the malicious-but-not-yet-catalogued case. **Exploratory: the output is a recommendation, not production code.**

## What we need to extract / do
Declare the spike per the `spike` skill, keep throwaway probes isolated, and discard them before any real implementation. Investigate:
- **Data source for IoCs** — the core open question. Options: maintain a small local `iocs.json` (like pin-guard); consume an external feed (OSV malicious-packages, GitHub Advisory malware entries, OpenSSF package-analysis); or heuristics-only with no list. Weigh freshness, maintenance burden, and the "a supply-chain tool shouldn't have a supply chain" principle.
- **Heuristics worth porting** — unpinned-spec detection (already covered by T1), install/postinstall script presence, obfuscation/whitespace-run detection, oversized config files, version published within the last N hours.
- **Fit with existing layers** — does this live in the pre-commit hook, the audit script, CI, or a new standalone scanner? Does it stay multi-ecosystem or start npm-only like pin-guard?
- **False-positive cost** — heuristic detection blocks/warns on legitimate packages; decide warn-only vs. block, and how to allowlist.

## Done when
- A short findings doc (in this task or a linked note) recommends: data-source approach, which heuristics to adopt, where the layer lives, and warn-vs-block.
- The recommendation resolves into next steps: an ADR if the data-source choice is durable/architectural, a `question` if a decision needs the user, and a buildable follow-up task for implementation.
- Any exploratory code is discarded (spike discipline).

## Output
A recommendation (findings + chosen direction). No shipped feature from this task itself.

## Dependencies
None to start. Prior art: pin-guard (`scan.py`, `iocs.json`), OSV malicious-packages dataset, OpenSSF package-analysis. Related to [[t1-hook-manifest-lockfile-check]] (unpinned-spec overlap) and [[t12-hook-autopin-floating-versions]].
