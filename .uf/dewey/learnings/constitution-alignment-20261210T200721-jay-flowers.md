---
tag: constitution-alignment
author: jay-flowers
category: gotcha
created_at: 2026-12-10T20:07:21Z
identity: constitution-alignment-20261210T200721-jay-flowers
tier: draft
as_of: "bump-bot@7b710480965cd1e551e241eb5baa0397f75a7006"
---

In bump-bot's OpenSpec proposals, the Constitution Alignment section is house-formed to all five org principles plus the Development Workflow chapter — verified across openspec/changes/reviewer-live (proposal.md:37 scope statement, :69 V entry, :82 Development Workflow entry), reviewer-shadow, reviewer-evals, and eval-jsonc-key (:103). Documenting a least-privilege trade-off in the proposal's Impact section or design.md's Decisions/Risks does not substitute for the Principle V (Security by Default) entry: the section is the planning-phase compliance record the constitution requires (Governance/Compliance Review: 'the Constitution Check gate MUST verify that the proposed work aligns with all active org principles'), and spec review consumes it as the audit of record. A permission-widening change needs its Principle V assessment recorded in the alignment section even when the trade-off analysis already lives elsewhere in the same change — and the Development Workflow entry should fold in the cross-repo website tracker so the alignment audit and the task list stay consistent.
