---
tag: error-handling
author: jay-flowers
category: gotcha
created_at: 2026-12-11T22:22:26Z
identity: error-handling-20261211T222226-jay-flowers
tier: draft
as_of: "bump-bot@ab35f71dbbbd23d064d5f3ddbf8440a645e04996"
---

When a CI security check's fail-closed behavior is emergent from step wiring rather than a stated requirement, porting the check into scripts silently drops it. In bump-bot's merge-gate.yml the dependency review fails closed via explicit wiring — the apply step converts steps.review.outcome != success into want=off — and actions/dependency-review-action errors on a repo whose dependency graph is disabled (the default for private repos), so the incumbent blocks merges there on day one. The gate-app-token delta (PR #66) moved the check into gate/scripts against the dependency-graph compare API, and the porting source carries the house failure-normalization idiom `cmd || default` (merge-gate.yml:155, deps=$(yq ...) || deps='[]'); applied to the compare call, the emptied result satisfies the "fail on any added dependency with a vulnerability" predicate vacuously — fail-open while dependency_review: true. The same idiom is safe in its original facts-step use only because empty deps cascades into "update type unknown", which blocks the merge — the surrounding predicate, not the idiom, decides open vs closed. Migrating a security check therefore requires pinning its error outcome as a spec scenario (GIVEN the check cannot answer, THEN the gate blocks and logs the failure) plus an error fixture in the test task; otherwise the archived contract permits the control to vanish without any gate noticing.
