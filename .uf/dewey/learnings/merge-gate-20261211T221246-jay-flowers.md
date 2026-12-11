---
tag: merge-gate
author: jay-flowers
category: pattern
created_at: 2026-12-11T22:12:46Z
identity: merge-gate-20261211T221246-jay-flowers
tier: draft
as_of: "bump-bot@ab35f71dbbbd23d064d5f3ddbf8440a645e04996"
---

Identity-keyed enablement migrations must be ordered removal-before-addition per resource. When two enablement paths over the same resource (e.g., an in-repo GITHUB_TOKEN auto-merge gate and a central GitHub App gate) carry different acting identities, coexistence is not harmless: the faster-triggered path (event-driven vs hourly cron) one-directionally captures enablement, an identity-keyed "leave alone what someone else enabled" rule preserves the capture indefinitely, and any post-enable assertion ("after enabling, read it back and assert the enabler") never fires because the new path performed no enable. The window is silent — every log reads as designed — and the resource keeps operating under the identity the migration was replacing. Removing the old path first makes the interim fail closed (feature absent, merges wait); keeping both makes it fail open (merges proceed under the old identity with the new path's guarantee silently negated; acceptance probes become nondeterministic races). If coexistence must be supported, it needs an explicit takeover rule keyed on the legacy identity plus a test — and the special-cased identity must be unambiguous (github-actions[bot] can be an adopter's deliberately chosen GITHUB_TOKEN mode, not only a transitional one). Observed in zero-dot-force/bump-bot openspec/changes/gate-app-token (design.md "One gate per repo" decision vs tasks.md 4.1→4.2 rollout order, PR #66 review).
