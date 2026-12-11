---
tag: constitution-alignment
author: jay-flowers
category: pattern
created_at: 2026-12-11T22:41:18Z
identity: constitution-alignment-20261211T224118-jay-flowers
tier: draft
as_of: "bump-bot@ab35f71dbbbd23d064d5f3ddbf8440a645e04996"
---

Third recurrence of the I-IV-only Constitution Alignment drift in zero-dot-force/bump-bot (gate-app-token PR #66, after reviewer-shadow PR #10 and reviewer-approval-counts PR #56): the scaffold was never swept — openspec/schemas/unbound-force/templates/proposal.md still enumerates principles I-IV only and schema.yaml still instructs 'all three org constitution principles' — so each new proposal re-inherits the gap unless the author derives the enumeration from .specify/memory/constitution.md at authoring time. Applying the recorded adjudication rule (learning/constitution-alignment-20261210T200725): the omitted V. Security by Default entry was in-PR transcription (ACCEPT-apply) because the least-privilege substance was fully reasoned in design.md Options/Risks, and the same held for the Gatekeeping Integrity entry because the mechanism swap's fail surface is verifiably equivalent — the action at merge-gate.yml:241 runs vulnerability-only defaults, matching the compare-API step's 'fail on any added dependency with a vulnerability'. Two refinements to the house form observed: the Development Workflow chapter is assessed per ENGAGED rule (reviewer-live legitimately omitted a Gatekeeping Integrity entry — it moved no gate — while reviewer-approval-counts and gate-app-token must carry it because they touch gate machinery or breaker placement), and a compliant audit opens with a scoping line that pins the constitution version, so later amendments make drift detectable by diff.
