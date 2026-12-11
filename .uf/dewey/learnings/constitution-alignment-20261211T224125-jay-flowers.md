---
tag: constitution-alignment
author: jay-flowers
category: gotcha
created_at: 2026-12-11T22:41:25Z
identity: constitution-alignment-20261211T224125-jay-flowers
tier: draft
as_of: "bump-bot@ab35f71dbbbd23d064d5f3ddbf8440a645e04996"
---

Recurrence on zero-dot-force/bump-bot PR #66 (gate-app-token): the Constitution Alignment section again enumerated only principles I–IV (plus cross-repo documentation) six days and four learnings after the identical reviewer-shadow failure (PR #10), because the durable scaffolding fix never shipped — the proposal template still stops at IV (openspec/schemas/unbound-force/templates/proposal.md:32-55) and schema.yaml:17-18 still says "all three org constitution principles". While that fix is pending, review-time detection is the only control. Three artifacts to sweep, three different phrasings: the template (heading enumeration), schema.yaml (the wrapped phrase "all three org constitution" + newline + "principles" — a single-line grep for the full phrase misses it), and .opencode/agents/cobalt-crush-dev.md:22 ("The four constitutional principles"), which tells the composing agent there are four principles and so re-seeds the drift at authoring time. The in-proposal remedy that matches house precedent: a version-pinned scope statement (as reviewer-approval-counts/proposal.md:53-55) plus V and Gatekeeping Integrity entries transcribed from design.md's existing Decisions/Risks — transcription, never invention.
