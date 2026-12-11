---
tag: rollout-ordering
author: jay-flowers
category: gotcha
created_at: 2026-12-11T22:12:48Z
identity: rollout-ordering-20261211T221248-jay-flowers
tier: draft
as_of: "bump-bot@ab35f71dbbbd23d064d5f3ddbf8440a645e04996"
---

When a design lets two controllers write the same state and leans on identity-scoped leave-alone semantics ("turn off only what this identity turned on"), evaluate the enable path's first-writer race, not just the disable path. In any dual-controller window the faster writer — typically the event-driven one — wins the enable, the slower controller's leave-alone rule then preserves the inferior state, the post-enable assertion never fires (the slower controller never enabled), and the logs describe the degraded state as designed behavior. Safe rollout must encode removal-before-addition as a stated precondition in the task list ("remove the old writer before adding the repo to the new controller's matrix"), never as a follow-up ("remove once migrated"): the interim with neither controller fails closed (work waits), while the interim with both fails silently open (work proceeds in the degraded state). Recorded in bump-bot's gate-app-token review: the 'One gate per repo' decision called a second gate harmless because it reasoned only about the disable path, and tasks ordered central-gate cutover before in-repo caller removal, re-creating the exact push-workflow gap the change closed during every cutover window.
