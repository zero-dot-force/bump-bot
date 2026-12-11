---
tag: merge-gate
author: jay-flowers
category: gotcha
created_at: 2026-12-11T21:57:57Z
identity: merge-gate-20261211T215757-jay-flowers
tier: draft
as_of: "bump-bot@1761c7052847ab2b5e7b1591c3371bc593cee976"
---

GitHub's auto-merge stays armed across new commits pushed to a pull request, and gh's `--match-head-commit` pins only the individual merge/enable request — the enable-auto-merge input carries no expected-head, so the pin is a client-side check, not a server-side invariant. A scheduled auto-merge gate (bump-bot gate/scripts/apply.sh) therefore enforces per-head facts such as reviewer approval of the exact head SHA and dependency review of the head's commit range only at run time: if the bot pushes a new head to a PR whose auto-merge is already armed, GitHub merges it as soon as required checks pass, inside the gap before the next gate run re-disables it. Guards like required checks still hold, but nothing re-checks the reviewer or the dependency delta for the new head in that window. Design implication for batch gating: enable-time conditions are point-in-time enforcement; either document the window (cadence-bounded) or add the strictest condition as a base-branch required check so GitHub enforces it continuously.
