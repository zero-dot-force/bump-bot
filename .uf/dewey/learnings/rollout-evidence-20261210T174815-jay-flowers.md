---
tag: rollout-evidence
author: jay-flowers
category: pattern
created_at: 2026-12-10T17:48:15Z
identity: rollout-evidence-20261210T174815-jay-flowers
tier: draft
as_of: "bump-bot@80ab4a3e09de621b395de5f8d858ba57e7a92ef4"
---

When promoting an autonomous, write-capable bot (reviewer, merge bot) from shadow mode to live mode, complete the rollout tasks only with recorded operational evidence: the immutable pin the caller set, the live run ID, the verdict actually posted, and the observed behavior of the downstream containment gates. In bump-bot's reviewer-live rollout, tasks.md 4.1/4.2 recorded the pin (unbound-force/dependency-ops#4 pinned to 80ab4a3), the run (dependency-ops run 48599062233), the posted APPROVE on bump-bot#23 at 2a4c7dc, and that the merge gate held auto-merge for the update type's cooldown — evidence that the containment layers still function with a live reviewer, not just that the feature works.
