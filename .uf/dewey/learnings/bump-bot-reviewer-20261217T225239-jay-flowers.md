---
tag: bump-bot-reviewer
author: jay-flowers
category: pattern
created_at: 2026-12-17T22:52:39Z
identity: bump-bot-reviewer-20261217T225239-jay-flowers
tier: draft
as_of: "bump-bot@146353fd90e3439f9ac3200275caf920c64711ca"
---

In bump-bot's reviewer pipeline, a new verdict-production path belongs in verdict.sh — the stage that owns the personaVerdict schema — never in review.sh (which would fork the orchestrator flow) or evidence.sh (which stays model-free); the synthesized verdict must be schema-conformant by construction (persona, verdict vocabulary, findings shape) so post.sh, the merge gate and select.sh stay producer-agnostic. The reviewer-hardening-12 blocker path is the template: evidence.sh records the gap as data ($WORK/blockers, one reason per line), verdict.sh turns it into a checked CHANGES_REQUESTED, and review.sh/post.sh flow unchanged. The same change must update the two operator-facing pipeline descriptions — README.md's Reviewer section and review/action.yml's description — because this repo has no CHANGELOG and its established convention (reviewer-shadow, reviewer-live) treats those descriptions as the behavior record; a deterministic no-model verdict path shipped without touching them reads as drift on the next audit.
