---
tag: openspec-governance
author: jay-flowers
category: decision
created_at: 2026-12-22T23:36:22Z
identity: openspec-governance-20261222T233622-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@501197adc7014909096cf60330227f4b1239806e"
evidence:
  - "zero-dot-force/bump-bot#172"
  - "openspec/changes/eval-scrub-key/design.md"
  - "openspec/specs/reviewer/spec.md"
---

When a convention pack MUST rule conflicts with a repo's established spec shape and a change documents the deviation as "a conscious choice for consistency", the record should also track a migration path — otherwise every subsequent delta inherits the deviation and the rule stays perpetually unsatisfied. In bump-bot, openspec/specs/reviewer/spec.md (synced verbatim from the archived eval-jsonc-key delta) carries no FR id lines and no MP-014 allocation header; the eval-scrub-key delta repeats that shape with a documented choice note but no convergence follow-up, so every future reviewer-capability delta must choose between pack compliance (MP-013/MP-014) and main-spec consistency. The durable fix migrates the main spec to id-bearing requirements once, at sync/archive time, so deltas stop forking from the pack.
