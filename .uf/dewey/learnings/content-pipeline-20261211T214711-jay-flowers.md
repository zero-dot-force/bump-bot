---
tag: content-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-12-11T21:47:11Z
identity: content-pipeline-20261211T214711-jay-flowers
tier: draft
as_of: "bump-bot@5c8ea29dc63918af5ca274680df192ecf42a5b48"
---

In Unbound Force hero-repo OpenSpec changes, a Docs-phase task that instructs OPENING the per-change unbound-force/website tracker can go stale when the tracker is filed out-of-band during a stacked review before the proposing PR merges: gate-app-token (zero-dot-force/bump-bot#66) kept task 3.2's "open the tracker, house title: …" instruction after the #67 review had already filed website#660 for the same change-id, so literal task execution would file a duplicate. At review time, re-check the open-instruction against the tracker repo's open list (the change-id parenthetical makes coverage checkable) and convert the instruction to a citation across all three places — proposal Impact bullet, Constitution Alignment "Development Workflow" entry, Docs-phase task — the reviewer-live precedent names its tracker number (#589) inline; future-tense "will open / opened before the implementing PR merges" prose with no issue number is the tell that the citation pass is still owed.
