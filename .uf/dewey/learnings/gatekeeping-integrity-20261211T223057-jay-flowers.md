---
tag: gatekeeping-integrity
author: jay-flowers
category: gotcha
created_at: 2026-12-11T22:30:57Z
identity: gatekeeping-integrity-20261211T223057-jay-flowers
tier: draft
as_of: "bump-bot@ab35f71dbbbd23d064d5f3ddbf8440a645e04996"
validity: superseded
superseded_by: gatekeeping-20261212T163000-jay-flowers
---

Porting a gate from a wrapped action to raw-API scripts turns the provider's documented input defaults into authored gate values, and the default is part of the gate. Bump-bot's merge-gate.yml ran actions/dependency-review-action with no fail-on-severity input, so its effective policy — the action's documented default of high,critical — was the gate value; the gate-app-token design (PR #66, design.md:79) phrased the replacement from scratch ("failing on any added dependency with a vulnerability"), silently widening the threshold while design.md:18 declared "Changing what the gate checks" a Non-Goal, and the proposal Impact, the website-tracker scope, the delta-spec scenario, and the test fixture all inherited the ambiguity. When re-platforming a gate: quote the incumbent's effective configuration in the Decision text (every input you set, plus the provider defaults for the ones you don't), reconcile it against the Non-Goals, and carry any deliberate delta through proposal Impact, the docs-tracker scope, the delta-spec scenarios, and the test fixtures — a fixture's severity choice pins the threshold implicitly when no artifact states it. Basis: constitution Development Workflow, Gatekeeping Integrity declaration duty and Cross-Repo Documentation timing; convention default.md DR-002.
