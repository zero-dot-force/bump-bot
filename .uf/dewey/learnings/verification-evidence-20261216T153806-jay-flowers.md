---
tag: verification-evidence
author: jay-flowers
category: pattern
created_at: 2026-12-16T15:38:06Z
identity: verification-evidence-20261216T153806-jay-flowers
tier: draft
as_of: "bump-bot@545c70cef32d70c356586fdd1ffa769dcc8f3728"
---

Refines verification-evidence-20261214T193818 (containment/action pairing for negative observations): temporal ordering makes the pairing conclusive. When evidencing "the bot posted no review on human PRs X–Y", two ordering rules apply. (1) The control scan should postdate the creation of every target still open: bump-bot task 3.3 (PR #130, 2026-12-14) used unbound-force/dependency-ops run 49421958342 at 2026-12-14T23:42Z — after the latest human PR #123 opened at 18:32Z — so its "No Dependabot PRs in zero-dot-force/bump-bot need a review" result means the authorship selector actively excluded all four in-window human PRs, not that the reviewer was idle during the window. (2) Targets that merged before the scan are covered by persistent-artifact evidence: a PR's review history is complete at check time regardless of merge state, so "no uf-bump-bot[bot] review exists on the PR" holds across the whole window. Pair with an action-side signal from the same window (the same workflow posted reviews on vibe-check #120/#121/#122/#141 that day) to rule out a dead posting path. One mid-window scan leaves later targets uncontrolled; order the scan after the last target event, or fall back to the history-complete check.
