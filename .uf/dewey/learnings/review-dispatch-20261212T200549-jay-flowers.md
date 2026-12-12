---
tag: review-dispatch
author: jay-flowers
category: gotcha
created_at: 2026-12-12T20:05:49Z
identity: review-dispatch-20261212T200549-jay-flowers
tier: draft
as_of: "bump-bot@19801fb93afa4e873b627ce2ab15fb18b7b3742d"
---

Persisted review worktrees under .uf/review-head/ outlive the review round that created them, so a later verification read can mistake a stale worktree for the current review head. In bump-bot PR #67's re-review, the only worktree on disk (k5m0hpjg) sat at the round-3 head f19af63 while the frozen head was 6a6f797: it lacked the post-round-3 fixes (no COOLDOWNS/BREAKER presence loop in gate.sh, tasks 2.1/2.2/2.4 unchecked, no expanded 2.4 matrix), and reading it as "head" would have certified pre-fix code. Rule: treat the caller-provided diff as the authoritative review subject, and before treating a persisted worktree's content as head state, pin it against a change known to differ between the stale and frozen SHAs (here, the gate.sh presence-validation loop present in the diff but absent on disk). Base-state verification can use the main checkout plus the diff's context lines, which are checkable against base files on disk.
