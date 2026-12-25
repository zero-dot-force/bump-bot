---
tag: content-pipeline
author: jay-flowers
category: pattern
created_at: 2026-12-25T17:15:01Z
identity: content-pipeline-20261225T171501-jay-flowers
tier: draft
as_of: "bump-bot@51ce1787adad428c8e8d0082d5753d3248077931"
---

When backfilling a Cross-Repo Documentation deviation entry into a sealed OpenSpec record, keep the reviewer-approval-counts citation shape intact rather than compressing it: name the implementing PR with the apposition "the implementing PR, #NNN," so the constitution rule's deadline term maps to a number a reader can check; label the miss explicitly ("PASS, deviation recorded" plus a dated deviation sentence); keep the website tracker number in the parenthetical slot the reviewer-live task pattern reserves for it; and cite debt issues as issues ("issues #NNN"), never bare in a slot a reader may resolve against the website repo. A sealed record's only job is to let a future audit read the deviation without re-derivation, and the archive-amending PR is the last cheap moment to make every citation unambiguous — observed on bump-bot PR #223 amending reviewer-evidence-blockers, whose "after #157 merged" anchor is only reconcilable with design.md's "#157's review found gaps that this change closes" by consulting stored learnings.
