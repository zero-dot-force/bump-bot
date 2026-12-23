---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-23T18:35:17Z
identity: openspec-20261223T183517-jay-flowers
tier: draft
as_of: "bump-bot@5eadc2da2cbcd69358cc84aafae3ac63937b1d4b"
---

A secret-handling change that opens its OpenSpec record up front can still ship the record incomplete: bump-bot's eval-key-helper-sync (PR #196) — the repo's first such change to open its record proactively rather than retroactively — named the reviewer capability correctly (healing the reviewer-evals mislabel) and reserved [P] correctly (task 1.2 depends on 1.1), but omitted design.md and the proposal's Constitution Alignment section entirely, repeating the exact omission recorded against reviewer-evidence-blockers (learning openspec-20261218T195249). The four-artifact set (proposal, design, tasks, delta, per openspec/schemas/unbound-force/schema.yaml where tasks requires [specs, design]) and the house alignment form (scope line naming the constitution version, principles I-V, Development Workflow entry) bind the record's authoring mode, not just its timing: the completeness check belongs at PR-open time, not only after a review flags a missing record — proactive assembly fails at the same seam retroactive assembly did.
