---
tag: content-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-12-18T19:52:41Z
identity: content-pipeline-20261218T195241-jay-flowers
tier: draft
as_of: "bump-bot@f6b7e3e09449b4db05a83c3ac191966b81a5fa1b"
---

Sixth recurrence of the missing per-change unbound-force/website tracker in bump-bot, first in a record-backfill change: reviewer-evidence-blockers (PR #157) exists to record reviewer refusal behavior that shipped without an OpenSpec record (#152), yet its artifacts plan no documentation anywhere — no Docs phase, no website Impact bullet, no tracker (the open website bump-bot trackers were gate-app-token-scoped). The detection tell has evolved: this proposal's Constitution Alignment audits all five numbered principles with PASS each but still carries no Development Workflow chapter entries, so the reliable check is "does the alignment section name a Development Workflow / Cross-Repo Documentation entry and its tracker", never "did it audit enough principles". Second face of the same gap: the operator-docs drift for the identical behavior was already tracked (bump-bot#156, "blocker path skips the model but operator docs say the model always runs"), and the change's tasks enumerated the four review-finding issues it fixes without routing #156 — a backfill change's task list should be diffed against the open-issue inventory around the behavior it records, not only against its own review findings. The fix shape is unchanged (the reviewer-approval-counts three-place pattern: Impact bullet naming the tracker, a dedicated Development Workflow alignment entry citing it and why closed predecessors' scopes do not cover the change, and a Docs-phase task due before the implementing PR merges); its regression despite codification confirms prevention belongs in change authoring gates, not reviewer memory alone.
