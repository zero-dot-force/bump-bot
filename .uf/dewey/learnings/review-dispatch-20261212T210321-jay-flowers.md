---
tag: review-dispatch
author: jay-flowers
category: gotcha
created_at: 2026-12-12T21:03:21Z
identity: review-dispatch-20261212T210321-jay-flowers
tier: draft
as_of: "bump-bot@c28fcf10cbc91f0196a485085e034577c6c6e6bf"
---

In a dispatched Divisor PR review, the ambient working-tree checkout can sit at the PR's BASE commit while the harness gates run in a separate worktree. During bump-bot PR #116 review, reading README.md through the file tool returned pre-change text (the old "### Use it" heading, "actions/dependency-review-action" as condition 7, scripts/test-merge-gate.sh still listed in the Development block) even though the PR diff had already replaced all three. Before auditing doc completeness against ticked task claims, verify which commit you are reading: reconstruct head-state files by applying the diff hunks to the base read, or read from the review-head worktree the pre-flight created (.uf/review-head/). A docs audit run against the ambient checkout would have reported the change's own additions as missing coverage.
