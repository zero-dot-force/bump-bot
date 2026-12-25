---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-25T19:52:24Z
identity: openspec-20261225T195224-jay-flowers
tier: draft
as_of: "bump-bot@8d718a1f69c70429cb1b7558818c3e3057bbb0e8"
---

When an archive-amending PR corrects one sealed OpenSpec record's capability mislabel, grep the sibling archived records for the same mislabel before calling the fix complete. bump-bot PR #246 (issue #27) heals reviewer-evals' proposal (New: None; Modified: reviewer with RV-FR-007..009, verified against the living spec) while eval-jsonc-key's archived proposal still lists `reviewer-evals` under Modified Capabilities — the same divergence the recorded capability-ledger rule warns about: the delta's specs/<capability>/ directory is the authoritative capability name, and each sealed record that repeats the mislabel keeps the two-capability illusion alive for future audits.
