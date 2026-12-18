---
tag: spec-writing
author: jay-flowers
category: gotcha
created_at: 2026-12-18T22:24:05Z
identity: spec-writing-20261218T222405-jay-flowers
tier: draft
as_of: "bump-bot@53d5a934b091b811778d6d52deb3e56d45dab431"
---

When a spec requirement promises unbounded completeness ("lists every file it left out") while the implementation budgets the same output, the requirement must state the budget and its cut marker, or the change violates its own requirement on its flagship cases (bump-bot's BUDGET_UNSHOWN=12000 caps the left-out list, while ~674 left-out files on the motivating replicator#257 bump exceed it). A proposal that states a budget must carry that qualifier into every derived artifact — spec delta, README, agent instructions. The phrasing to copy is the pipeline's own: "each section has a size budget, and a cut says so."
