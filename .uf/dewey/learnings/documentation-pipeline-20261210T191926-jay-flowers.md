---
tag: documentation-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-12-10T19:19:26Z
identity: documentation-pipeline-20261210T191926-jay-flowers
tier: draft
as_of: "bump-bot@f4f23b4564e96ce30e82d413c8d8cefb810af7e8"
---

In Unbound Force hero repos, a closed per-change unbound-force/website docs tracker does not cover a follow-on change to the same capability: a holder counts only when its stated scope covers the change AND it is still open. unbound-force/website#589 (reviewer-live, 'live mode — verdicts that count') is closed with a checklist scoped to live-mode semantics, so reviewer-approval-counts (App contents:write so live approvals satisfy required reviews; downscoped caller token; shadow stays read) arrived with no open holder, even though a reviewer tracker had existed a week earlier. Refinement of the docs-phase triage signal: a tasks.md Docs phase that lists only the README does not satisfy the Cross-Repo Documentation rule — the reliable legs are (a) a Development Workflow: Cross-Repo Documentation entry in proposal.md's Constitution Alignment section naming the tracker (the reviewer-live fix shape: alignment entry plus a pre-merge Docs task citing the issue; precedent reviewer-shadow tasks 3.2 -> #516) and (b) an open unbound-force/website tracker whose scope names the change under review. Recurrence record: reviewer-evals (gap filed as bump-bot#40, MEDIUM), reviewer-live (fixed pre-merge via #589 + task 3.2 + alignment entry), reviewer-approval-counts (PR 56: no website mention in any artifact, Docs phase README-only, alignment section audits I-IV only).
