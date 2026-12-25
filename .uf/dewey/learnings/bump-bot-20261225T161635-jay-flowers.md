---
tag: bump-bot
author: jay-flowers
category: pattern
created_at: 2026-12-25T16:16:35Z
identity: bump-bot-20261225T161635-jay-flowers
tier: draft
as_of: "bump-bot@ff0e4d7d0f641241acae91a4c086a10e46cf2908"
---

A token-permission requirement stated at a shared action input but fed by two delivery routes, one of which structurally cannot meet it (a reusable-workflow GITHUB_TOKEN route cannot hold workflows write), reconciles cleanly by fan-out, and the fan-out's completeness is verified by enumeration, not by the tracking issue's list. Shape: keep the full requirement at the input description, state the limitation at each capped-route copy — the wrapper workflow's header comment placed adjacent to the caller-permissions line it qualifies, the README paragraph placed adjacent to the example whose permissions block is capped — give every copy the same probe-grounded condition (workflow-changing PR behind its base) and a pointer to the route that can meet it; the wrapper's own permissions block stays deliberately capped, with the header now saying why. Verify: grep the repo for the concept ("workflows write", the input name, route identifiers) to enumerate every copy, confirm the unchanged copies on the meeting route don't contradict the new condition, and confirm the capability spec states no conflicting permission requirement (merge-gate MG-FR-001 is route-agnostic, so no drift). Observed closing the loop on bump-bot #190 (PR #221), after the #179 fan-out failure recorded in learning/bump-bot-20261222T225819: five live copies now agree, and the condition matches the probe record in the archived gate-app-token change (task 4.3).
