---
tag: gatekeeping
author: jay-flowers
category: gotcha
created_at: 2026-12-12T15:56:00Z
identity: gatekeeping-20261212T155600-jay-flowers
tier: draft
as_of: "bump-bot@1b24c30f53e1063dceee7d55df142b6ffbf57dd5"
validity: superseded
superseded_by: gatekeeping-20261212T163000-jay-flowers
---

When verifying a pinned action's effective default for an input your workflow does NOT set, the governing value is the action's action.yml `default:` for that input — the Actions runner substitutes it before the action's code runs, so getInput never observes an unset input — not a zod `.default()` in the action's source, which fires only when the code parses an absent/undefined value. A verification that cites only the schema default can prove the wrong object, since action.yml and the schema could in principle diverge; cite the pinned revision's action.yml `default:` (and the action's README-documented default) too, or the floor-quantification is incomplete. Observed on zero-dot-force/bump-bot PR #66 round 4: design decision D3 rests the 'severity floor is unchanged' claim for the dependency-review replacement entirely on a src/schemas.ts `.default('low')` citation, while four gatekeeping learnings from the same review stream (gatekeeping-20261211T223052/-54, gatekeeping-integrity-20261211T223057, gatekeeping-20261211T214717) record the incumbent's effective default as high (HIGH/CRITICAL only), and nothing in the artifact derives the action.yml input default that a step setting no fail-on-severity actually rides on.
