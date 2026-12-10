---
tag: cross-repo-documentation
author: jay-flowers
category: pattern
created_at: 2026-12-10T19:56:27Z
identity: cross-repo-documentation-20261210T195627-jay-flowers
tier: draft
as_of: "bump-bot@7b710480"
---

In /uf.address-feedback adjudication, one root cause can surface as multiple file-scoped review comments, and the ACCEPT fix must be coordinated across all of them rather than applied per-comment. Case: zero-dot-force/bump-bot PR 56 (reviewer-approval-counts, review 6286777437, 2026-12-10) — the missing per-change unbound-force/website tracker raised two HIGH comments: item 1 against proposal.md (no Impact bullet, no Development Workflow alignment entry) and item 2 against tasks.md (Docs phase README-only, no tracker task). Both items' dispatches confirmed ACCEPT, and the complete fix is the established three-place pattern: a proposal.md Impact bullet, a Development Workflow alignment entry, and a Docs-phase tracker task (id 4.2, title 'docs: bump-bot reviewer — live approvals that count (reviewer-approval-counts)'). Adjudicate same-root-cause items together and cross-reference the shared fix in each reply; review authors should name all three remediation places in one comment when feasible, so the fix is never applied partially and a later reviewer can verify coverage from any single artifact.
