---
tag: merge-gate
author: jay-flowers
category: gotcha
created_at: 2026-12-11T20:04:05Z
identity: merge-gate-20261211T200405-jay-flowers
tier: draft
as_of: "bump-bot@4ac4569dbbc96f3d5b1323d5cea4ef715c2c7620"
---

GitHub performs an auto-merge as the identity that enabled it, and the PR's `auto_merge.enabled_by.login` reports that identity. A gate that only disables the auto-merge it enabled must derive its own identity from the token in use at runtime (resolve the authenticated login once per run), never compare against a hard-coded `github-actions[bot]`: when the same gate logic runs with a GitHub App installation token, enabled_by is the App's bot login, the literal comparison never matches, and `gh pr merge --disable-auto` silently no-ops — a circuit breaker that fails open for every merge the gate already enabled. Observed reviewing zero-dot-force/bump-bot PR #66 (openspec/changes/gate-app-token): merge-gate.yml guards disable-auto on the literal bot login while the change ports the apply logic into a dual-token composite action used centrally with an App token.
