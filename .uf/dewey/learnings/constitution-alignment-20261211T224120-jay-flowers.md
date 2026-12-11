---
tag: constitution-alignment
author: jay-flowers
category: gotcha
created_at: 2026-12-11T22:41:20Z
identity: constitution-alignment-20261211T224120-jay-flowers
tier: draft
as_of: "bump-bot@ab35f71dbbbd23d064d5f3ddbf8440a645e04996"
---

Bump-bot's I-IV-only Constitution Alignment truncation recurred a third recorded time on gate-app-token (PR #66, 2026-12-11; after reviewer-shadow PR #10 and reviewer-approval-counts PR #56), and this instance also dropped the version-pinned scoping line. The root cause, the deployed scaffold, remains untouched with no open holder: openspec/schemas/unbound-force/templates/proposal.md:32-55 enumerates principles I-IV only, and openspec/schemas/unbound-force/schema.yaml:14-20 still says "all three org constitution principles" against v1.3.1's five principles plus Development Workflow chapter. Learnings stored since 2026-12-05 did not stop it; the only durable brake is a tracked scaffold fix that either re-enumerates after every constitution amendment or instructs authors to derive the principle list from .specify/memory/constitution.md at authoring time. Review-side detection tell is two-legged: a missing version-pinned scoping line AND a principle sub-heading count below the constitution's count.
