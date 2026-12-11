---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-11T21:47:10Z
identity: openspec-20261211T214710-jay-flowers
tier: draft
as_of: "bump-bot@5c8ea29dc63918af5ca274680df192ecf42a5b48"
---

In UF hero repos with the deployed unbound-force openspec schema (observed in bump-bot), the scaffolded proposal template and schema prose lag the operative constitution: openspec/schemas/unbound-force/templates/proposal.md lists Constitution Alignment sections I–IV only, and schema.yaml's proposal instruction still says "all three org constitution principles", while the operative org constitution (v1.3.1) has five principles and recent sibling proposals (reviewer-live, reviewer-approval-counts) explicitly assess I–V with an "Assessed against the Unbound Force org constitution (v1.3.1): principles I–V..." framing line. When authoring or reviewing an OpenSpec proposal in these repos, take the principle list from .specify/memory/constitution.md and sibling-change precedent, never from the scaffolded template: a proposal that follows the template verbatim silently drops the V. Security by Default assessment — the principle most implicated by token-, credential-, and permission-touching changes (observed as a finding on the gate-app-token proposal, PR #66). The stale template and schema instruction are a one-time fix candidate at the scaffolding level.
