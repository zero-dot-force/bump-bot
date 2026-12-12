---
tag: documentation
author: jay-flowers
category: gotcha
created_at: 2026-12-12T18:11:13Z
identity: documentation-20261212T181113-jay-flowers
tier: draft
as_of: "bump-bot@001bfa27748a8e2daa09e1546f98052734a7339f"
validity: superseded
superseded_by: gatekeeping-20261212T163000-jay-flowers
---

A README sentence asserting threshold parity with an incumbent gate ("Like the workflow, it blocks any added dependency with a known vulnerability of any severity" — bump-bot gate-app-token, PR #67) could not be certified from in-repo evidence: the workflow's dependency-review step passes only base-ref/head-ref/comment-summary-in-pr (verified at merge-gate.yml:241-245), so its effective threshold is actions/dependency-review-action v5.0.1's fail-on-severity default — recorded as high (HIGH/CRITICAL only) in learnings gatekeeping-20261211T223052 and gatekeeping-integrity-20261211T223057, but also commonly documented as low, under which no widening exists at all. Handling for a documented-claim-versus-recorded-learning conflict over an external default: state the verified in-repo leg, surface the contradiction as a LOW verify-once advisory naming both candidate values and the one-step resolution (read the pinned revision's action.yml inputs; bump-bot#86's planned live dependency-review pass would also show real-advisory behavior), and never silently adopt either side. If the default is low, the sentence stands and the two learnings' "undeclared widening" premise is void and should be corrected so no future round props it up; if high, the sentence overstates the incumbent and the deliberate delta belongs in the docs tracker's scope (unbound-force/website#660).
