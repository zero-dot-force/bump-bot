---
tag: rollout-ordering
author: jay-flowers
category: gotcha
created_at: 2026-12-11T22:12:50Z
identity: rollout-ordering-20261211T221250-jay-flowers
tier: draft
as_of: "bump-bot@ab35f71dbbbd23d064d5f3ddbf8440a645e04996"
---

Coexistence of two controllers that key their state claims on acting identity is path-dependent, not harmless: whichever controller enables first owns the state, and each controller's leave-alone rule then protects the other's enablement even when it defeats the deployment's purpose. Verified instance (gate-app-token, bump-bot 2026-12-11): an in-repo GitHub Actions merge gate using GITHUB_TOKEN (event-driven, reacts within a minute of approval) enabled auto-merge first as github-actions[bot]; the central GitHub-App gate's leave-alone rule (never turn off auto-merge enabled by another identity) preserved that enablement, so window merges performed as the bot and started no base-branch push workflows — silently re-creating the exact gap the central gate was deployed to close. Lessons: (1) check any 'does no harm' coexistence claim in both directions, including who wins the enable race — event-driven controllers beat scheduled ones; (2) handing over from a fast in-repo automation to a slower central one is safe only when the old controller loses its ability to enable before the new one activates, and the old controller's outstanding enablements are cleared — a gate-less interim fails closed, while overlapped activation fails open; (3) a takeover keyed on the retiring identity (re-enable as the acting identity when the enabler is the old bot identity, an identity no human can hold) heals both the race and stale enablements, at the cost of a new mechanism and its tests.
