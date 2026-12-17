---
tag: bump-bot
author: jay-flowers
category: context
created_at: 2026-12-17T22:52:41Z
identity: bump-bot-20261217T225241-jay-flowers
tier: draft
as_of: "bump-bot@146353fd90e3439f9ac3200275caf920c64711ca"
---

bump-bot's reviewer pipeline carries its operative requirements in active OpenSpec change deltas (openspec/changes/reviewer-shadow/specs/reviewer/spec.md defines evidence gathering and verdict checking; reviewer-live defines mode posting and selection) while the main spec (openspec/specs/reviewer/spec.md) lags behind, and every reviewer behavior change — down to the small eval-jsonc-key fix — shipped with a full change directory whose proposal records constitution alignment. reviewer-live's proposal records 'schema-checked verdicts' as a principle-V invariant. A reviewer PR that adds a new verdict.json writer (e.g. a script-synthesized blocker verdict that bypasses check()) or a new evidence outcome (refusing a package) changes documented invariants and requirements even when the code is safe by construction. Guard reviews of bump-bot must diff against the active deltas and the proposals' constitution checks, not just the main spec or the PR's linked issue.
