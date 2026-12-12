---
tag: gatekeeping
author: jay-flowers
category: gotcha
created_at: 2026-12-11T21:47:17Z
identity: gatekeeping-20261211T214717-jay-flowers
tier: draft
as_of: "bump-bot@5c8ea29dc63918af5ca274680df192ecf42a5b48"
validity: superseded
superseded_by: gatekeeping-20261212T163000-jay-flowers
---

Replacing a gate's enforcement mechanism while declaring "the checks don't change" silently moves the incumbent tool's policy defaults along with the mechanism. bump-bot's merge gate runs actions/dependency-review-action with no fail-on-severity input, so its effective policy is the action's documented default — fail on high and critical advisories only; the gate-app-token design replaced the action with the dependency-graph compare API and specified "failing on any added dependency with a vulnerability", which blocks low and moderate advisories too — a severity-threshold change hiding inside a decision text whose own design lists "changing what the gate checks" as a non-goal. Rule for any mechanism swap on a quality or governance gate: before calling the replacement equivalent, write down the incumbent's effective configuration — every default it rides on — and diff it against the replacement's specified behavior; declare any difference explicitly, because gate-value changes require authorization, not equivalence prose.
