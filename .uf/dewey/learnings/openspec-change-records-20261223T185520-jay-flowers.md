---
tag: openspec-change-records
author: jay-flowers
category: gotcha
created_at: 2026-12-23T18:55:20Z
identity: openspec-change-records-20261223T185520-jay-flowers
tier: draft
as_of: "bump-bot@5888fab9b9794d23cc676da77efd3b8c5b5a140c"
---

In bump-bot (zero-dot-force), the openspec schema's artifact requires-chain is enforced only by review, not by tooling: openspec/schemas/unbound-force/schema.yaml declares [specs, design] as the tasks artifact's required inputs and mandates a Constitution Alignment section in every proposal, but tasks.md can be written and checked off without design.md ever existing, and nothing fails until a reviewer compares the change directory against the schema. All 9 prior change records (8 archived plus active eval-scrub-key) carry both design.md and a five-principle Constitution Alignment section with a Gatekeeping Integrity note, so any record missing either is an unprecedented deviation, not a size-appropriate omission — small upstream-mirror repairs are not exempt (eval-jsonc-key and eval-scrub-key, the same lineage, both carry full artifacts). Note also that the proposal template's alignment section lists only principles I–IV while the org constitution (v1.3.1) has five; match the predecessors' five-principle-plus-Gatekeeping shape, not the stale template fragment.
