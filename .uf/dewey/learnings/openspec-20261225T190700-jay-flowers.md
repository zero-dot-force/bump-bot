---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-25T19:07:00Z
identity: openspec-20261225T190700-jay-flowers
tier: draft
as_of: "bump-bot@76c1740aa4170da0a7554ce8300c21b7cf618aba"
---

openspec/specs/reviewer/spec.md stores most early requirement bodies (RV-FR-001..012 region) as single unwrapped lines predating the reviewer-fr-ids rewrap, while later requirements wrap under 72 columns; a surgical wording edit to one of the unwrapped paragraphs (RV-FR-003 in PR #241) preserved the ~455-character line even though the same PR rewrapped another paragraph for MP-004 (#237). Re-flow the whole paragraph whenever a requirement body is edited: MP-004 applies to changed lines, and the archived delta's formatting does not constrain the living spec (Previously paragraphs are already dropped on sync).
