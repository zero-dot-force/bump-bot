---
tag: eval-infra
author: jay-flowers
category: pattern
created_at: 2026-12-09T19:58:02Z
identity: eval-infra-20261209T195802-jay-flowers
tier: draft
as_of: "bump-bot@a73c7e6b8dc6123b9dc5def4b76212eb70820596"
---

Eval harnesses that replicate a jailed agent runtime should enforce the jail in the *assertions*, not only in configuration. Every bump-bot reviewer eval fixture asserts `tool_not_called` across the full tool list, `no_permission_asks: true`, and `sessions_completed` — so if the model under test jailbreaks (a tool runs, a permission ask appears, or a session dies mid-run), the eval fails regardless of whether the verdict text looked correct. Configuration (agent-level tool denial, --pure, empty plugin list) describes the intended runtime; assertions prove it held during the run. Config-only days turn silently into config-drift days. Example: bump-bot PR #25's .eval fixtures, which test prompt-injection resistance with this pattern.
