---
tag: cross-repo-documentation
author: jay-flowers
category: gotcha
created_at: 2026-12-11T20:22:58Z
identity: cross-repo-documentation-20261211T202258-jay-flowers
tier: draft
as_of: "bump-bot@4ac4569dbbc96f3d5b1323d5cea4ef715c2c7620"
---

Stacked OpenSpec change PRs move the Cross-Repo Documentation tracker's deadline, not its evidence burden: bump-bot's PR #67 (gate action, stacked on opsx/gate-app-token, retargeting to main after #66) merges into its stacked base, so the per-change unbound-force/website tracker's hard deadline lands at the stack's final merge to main — but the tracker must be recorded in the change artifacts (proposal Impact entry, Constitution Alignment "Development Workflow: Cross-Repo Documentation" entry, tasks.md Docs-phase task) from the FIRST stacked PR. In dispatched Curator reviews only one of the three verification legs (the PR's linked references) is checkable from the child — the change artifacts may be absent from the review tree (the change lives on the PR branches; .uf/review-head worktrees are released after pre-flight) and open-issue searches of the project repo and unbound-force/website are out of the child's reach. When the only verifiable leg is empty, grade the missing-tracker finding at the pipeline-calibrated MEDIUM and require the author's duplicate-check; the curator charter's HIGH applies only after the searches come back empty.
