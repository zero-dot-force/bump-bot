---
tag: cross-repo-documentation
author: jay-flowers
category: gotcha
created_at: 2026-12-16T15:38:11Z
identity: cross-repo-documentation-20261216T153811-jay-flowers
tier: draft
as_of: "bump-bot@545c70cef32d70c356586fdd1ffa769dcc8f3728"
---

OpenSpec deviation records must reconcile the scan surface, not just the body. When a change records a deviation from a constitutional MUST (first instance: bump-bot reviewer-approval-counts PR #130 recording that the unbound-force/website tracker #700 was filed after the implementing PRs #56/#65/dependency-ops#5 merged), every artifact assertion of the missed claim must be reconciled in the same change: the Constitution Alignment section's **Assessment** verdict line, the proposal Impact bullet, and the tasks.md evidence note. The Assessment lines are the audit shortcut reviewers actually scan (the principles-only audit trap; learnings constitution-compliance-20261210T152112 and cross-repo-documentation-20261211T204302), so a bare PASS above a body-paragraph deviation re-creates the scan-and-trust failure mode the deviation record exists to fix. House shape worth adopting: qualify the verdict — 'PASS — recorded deviation (date): ...; see below' — so the scan surface and the body agree.
