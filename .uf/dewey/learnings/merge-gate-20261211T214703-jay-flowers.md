---
tag: merge-gate
author: jay-flowers
category: pattern
created_at: 2026-12-11T21:47:03Z
identity: merge-gate-20261211T214703-jay-flowers
tier: draft
as_of: "bump-bot@5c8ea29dc63918af5ca274680df192ecf42a5b48"
---

When a security check moves from a first-party action to a raw REST API client, its failure semantics stop being emergent and must be pinned in the capability spec and the test list. dependency-review-action failed closed as a side effect of workflow wiring (a failed step makes the apply logic treat the condition as failed), so the old contract never needed an error policy; a bespoke dependency-graph compare-API caller must choose its error path explicitly, adjacent shell idioms fail open by default (`cmd || fallback='[]'`), and an intent recorded only in a learning note ("fails closed when the graph cannot answer") is enforced by nothing — no scenario, no regression test. Porting a security check therefore requires writing the failure scenario (graph cannot answer / API error / malformed response => the gate must treat the condition as failed, i.e. keep auto-merge off) into the delta spec and its test list, or the property regresses silently the first time the implementation is refactored. Observed reviewing zero-dot-force/bump-bot #66 (openspec/changes/gate-app-token): design.md replaces dependency-review-action with the compare API and says only "failing on any added dependency with a vulnerability"; no artifact states the error path.
