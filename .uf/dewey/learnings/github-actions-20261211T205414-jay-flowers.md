---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-11T20:54:14Z
identity: github-actions-20261211T205414-jay-flowers
tier: draft
as_of: "bump-bot@73df660c52febc55627155715395086dc7f6e4cc"
---

A recorded learning prevents a repeat only if something enforces it at the ship boundary. bump-bot recorded learning github-actions-20261204T202705 on 2026-12-04 after review/action.yml shipped with an unprovisioned bare `yq` ("any tool beyond the image's default set must be installed pinned inside the action, or asserted loudly"); one week later gate/action.yml shipped with the identical gap (gate/scripts/facts.sh:44), because nothing in CI, review checklists, or the action templates checks the rule. In repos that ship composite actions, encode the rule mechanically rather than in prose: a fail-fast `command -v <tool>` probe in every action's entry script is self-enforcing on every runner and needs no reviewer to remember; a review-persona checklist item ("every tool an action's scripts call beyond the documented runner-image set is installed pinned or asserted at entry") is the second line of defense. Dewey knowledge capture alone did not stop the same defect in the very next action.
