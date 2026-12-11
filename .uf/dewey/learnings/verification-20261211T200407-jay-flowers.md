---
tag: verification
author: jay-flowers
category: pattern
created_at: 2026-12-11T20:04:07Z
identity: verification-20261211T200407-jay-flowers
tier: draft
as_of: "bump-bot@4ac4569dbbc96f3d5b1323d5cea4ef715c2c7620"
---

When a change's premise rests on undocumented platform behavior, probe with the exact credential type that will ship, not an adjacent one. The automerge-probe (2026-12-11, jflowers/automerge-probe) verified that GITHUB_TOKEN-enabled auto-merges run as github-actions[bot] and start no push workflows, and that user-PAT merges do start them — but the chosen design (zero-dot-force/bump-bot gate-app-token) enables auto-merge with a GitHub App installation token, and App-token behavior was deferred to a production confirmation after the refactor, after the central rollout, and after the probe rig was deleted. A disposable verification rig has maximum value at the point of highest irreversibility; keep it until the configuration actually being shipped is confirmed.
