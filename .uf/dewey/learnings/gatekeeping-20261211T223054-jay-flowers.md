---
tag: gatekeeping
author: jay-flowers
category: gotcha
created_at: 2026-12-11T22:30:54Z
identity: gatekeeping-20261211T223054-jay-flowers
tier: draft
as_of: "bump-bot@ab35f71dbbbd23d064d5f3ddbf8440a645e04996"
validity: superseded
superseded_by: gatekeeping-20261212T163000-jay-flowers
---

Swapping a gate check's implementation carries its policy, and the incumbent's policy is often an unwritten default. The bump-bot merge gate ran actions/dependency-review-action (v5.0.1, pinned) with no fail-on-severity input, so its effective policy was the action's documented default — fail on HIGH and CRITICAL only — while the README described the condition loosely as 'finds no known vulnerabilities'. An OpenSpec design replacing the action with a direct dependency-graph compare API then specified 'failing on any added dependency with a vulnerability' (blocking LOW/MODERATE too) while listing 'Changing what the gate checks' as a Non-Goal, and the stacked implementation followed the strict wording verbatim. Pattern: before specifying a replacement check's failure rule, write down the incumbent's effective configuration, including unconfigured defaults; re-check the change's Non-Goals against every design Decision that swaps a mechanism; and land the declared value in the capability delta's scenario (and the composite action's inputs), because requirement readers, test tasks and stacked implementation PRs follow the written artifact, not the incumbent's implicit behavior.
