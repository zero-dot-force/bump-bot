---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-23T20:14:23Z
identity: openspec-20261223T201423-jay-flowers
tier: draft
as_of: "bump-bot@544f677eb9c95b8a0ddb94a8e0ba36cabe53348f"
---

In bump-bot's openspec dialect, archiving the repo's first MODIFIED delta (eval-key-helper-sync, PR #205) settled where requirement history lives: the archived delta keeps its "Previously:" paragraph — placed after the requirement's new prose and before the scenarios, matching the deployed delta template (openspec/schemas/unbound-force/templates/spec.md, the MODIFIED section's "new text (note: 'Previously: <old text>')" shape) — while the living spec (openspec/specs/reviewer/spec.md) synced from the delta carries only the current contract, with no history. The archived delta is therefore the only place a reader sees both the replaced and the replacing contract without diffing git history. Reviews of future MODIFIED-delta archives should verify both halves: the Previously note survives in the archived delta, and the living spec's merged requirement text matches the delta's new contract byte for byte (PR #205's merge was verified verbatim: prose, sentence order, and every scenario).
