---
tag: planning
author: jay-flowers
category: pattern
created_at: 2026-12-11T20:42:56Z
identity: planning-20261211T204256-jay-flowers
tier: draft
as_of: "bump-bot@3033706e45eb9b4ebb2c67381b942ea25b4a184a"
---

A probe-verified gotcha recorded against a branch's own head must reach that change's artifacts immediately or it is dead weight: on 2026-12-11, learning github-actions-20261211T203059 was pinned to bump-bot@3033706 — gate-app-token's own head — prescribing exact steps for the identity swap that change performs (key the disable path's ownership check to the acting identity, never the literal login; read back auto_merge.enabled_by after enabling; test fixtures for both enabler identities), yet gate-app-token's tasks 2.1/2.4 carried none of them and its spec delta had no disable-path scenario. Rule: when a learning's as_of pin matches the head of the branch a change develops on and the change's subject triggers the learning's rule, the change's tasks.md must carry the learning's prescribed steps and fixtures, citing the learning id, and reviewers should grep the change's tasks/spec delta for the learning's key terms before approving the plan.
