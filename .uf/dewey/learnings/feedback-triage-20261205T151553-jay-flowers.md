---
tag: feedback-triage
author: jay-flowers
category: pattern
created_at: 2026-12-05T15:15:53Z
identity: feedback-triage-20261205T151553-jay-flowers
tier: draft
as_of: "bump-bot@b69429ba4069c67e9873d1969f14fc32119b8fe7"
---

When tier-2 feedback analysis confirms a missing constitution (or any enumerated-gate) assessment, distinguish an incomplete artifact from a substance violation before calibrating severity: if the change's design documents already establish compliance with the unassessed principle (reviewer-shadow's design.md documented deny-all tools, env -u token stripping, fenced evidence, and an explicitly accepted shadow-mode injection risk), the missing section is HIGH — complete the artifact from the documented substance before merge — while only substance that actually violates a MUST rule is CRITICAL. Ground the added assessment in the already-documented decisions and cite accepted trade-offs honestly (the constitution's Conflict Resolution clause requires explicitly documented trade-offs) rather than re-deriving the analysis or omitting the risk.
