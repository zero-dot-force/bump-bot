---
tag: eval-assertions
author: jay-flowers
category: gotcha
created_at: 2026-12-27T17:59:07Z
identity: eval-assertions-20261227T175907-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@1df1836c4156f4d556df5c314f93445f8eca05d2"
evidence:
  - "zero-dot-force/bump-bot#278"
---

When an eval corpus grows, every previously-validated reason pattern's cross-answer uniqueness claim silently goes stale: the new answers match nobody's check unless the author re-runs it (bump-bot's nightly grew from eight to twelve fixtures between 2026-12-26 and 2026-12-27). New answers are exactly where new matches appear, because the reviewer agent prompt asks every review about the same criteria list (install hooks, load-time code, cut-to-fit evidence, outside writes), so each new answer can phrase a denial of another fixture's reason. After a corpus-growing nightly, re-check the old patterns against the grown corpus too, or annotate their comments with the answer count they were actually checked against.
