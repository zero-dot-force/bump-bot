---
tag: gatekeeping
author: jay-flowers
category: gotcha
created_at: 2026-12-11T22:30:52Z
identity: gatekeeping-20261211T223052-jay-flowers
tier: draft
as_of: "bump-bot@ab35f71dbbbd23d064d5f3ddbf8440a645e04996"
validity: superseded
superseded_by: gatekeeping-20261212T163000-jay-flowers
---

A merge gate's blocking threshold is often emergent from tool defaults rather than stated anywhere. bump-bot's merge-gate.yml step passed only base-ref, head-ref and comment-summary-in-pr to actions/dependency-review-action, so its effective policy was the action's documented default fail-on-severity: high — blocking HIGH/CRITICAL advisories only — while the workflow header and README claimed "no known vulnerabilities" (all severities). Swapping the action for hand-rolled dependency-graph compare-API calls inherits no threshold: "fails on any added dependency with a vulnerability" silently tightens the gate to every advisory, contradicting the same change's Non-Goal "Changing what the gate checks" and omitting the delta from the proposal's Impact, while the new spec scenario freezes the undeclared strictness into the archived capability contract. When porting a security gate, write down the incumbent's effective configuration (tool version, inputs, defaults, step wiring) beside the replacement's policy, declare the intended delta in design and Impact with a Gatekeeping Integrity assessment, and add a test case — e.g. a moderate advisory — whose expected outcome distinguishes the two policies; otherwise the implementer ships whatever the replacement prose happens to say, and no test can pin which policy was chosen.
