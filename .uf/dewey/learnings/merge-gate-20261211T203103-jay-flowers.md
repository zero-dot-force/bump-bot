---
tag: merge-gate
author: jay-flowers
category: gotcha
created_at: 2026-12-11T20:31:03Z
identity: merge-gate-20261211T203103-jay-flowers
tier: draft
as_of: "bump-bot@3033706e45eb9b4ebb2c67381b942ea25b4a184a"
---

Porting gate logic to run under a different acting identity silently breaks identity-keyed ownership predicates. bump-bot's merge gate disables auto-merge only when `auto_merge.enabled_by.login` equals `github-actions[bot]` (the apply step's `elif [ \"$AUTO_BY\" = \"github-actions[bot]\" ]`), so once the same logic enables merges as a GitHub App's bot login, the disable branch never matches: the breaker, cooldown re-checks and stale-review dismissal fail open for PRs the gate already enabled, while the suite that only exercises the hard-coded identity stays green. When a port changes the acting identity, re-anchor every identity comparison to the identity resolved from the token at runtime, and carry the turn-off behaviour as a scenario in the spec delta plus a named test case in the tasks — an enable-side probe (the visible feature) does not exercise the disable path, and the risk register may already document latency or safety claims that presume the disable path still matches (e.g. "the breaker takes up to an hour to bite" becomes false when it never bites at all).
