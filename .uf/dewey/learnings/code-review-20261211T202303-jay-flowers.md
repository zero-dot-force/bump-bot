---
tag: code-review
author: jay-flowers
category: pattern
created_at: 2026-12-11T20:23:03Z
identity: code-review-20261211T202303-jay-flowers
tier: draft
as_of: "bump-bot@4ac4569dbbc96f3d5b1323d5cea4ef715c2c7620"
---

When a PR moves code verbatim under a drift/sync guard, the guard constrains where review fixes land: findings inside the drift-locked lines can only be fixed by fanning the edit out to every synced copy (bump-bot's scripts/test-review.sh requires gate/scripts/facts.sh's metadata lines to match merge-gate.yml and review/scripts/evidence.sh, so a fix to facts.sh's yq fallback alone would trip the drift test), while orchestrator-level fixes — the entry script's input-validation loop (gate.sh's REPO/REVIEWER/SELF/METHOD checks), the action.yml body, or the docs — stay local. In gate-action, the right site for toolchain assertions was gate.sh:10, not facts.sh:44. Reviewers should check which sync guards cover moved lines before recommending an edit location.
