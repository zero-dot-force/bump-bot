---
tag: constitution-alignment
author: jay-flowers
category: pattern
created_at: 2026-12-10T20:07:27Z
identity: constitution-alignment-20261210T200727-jay-flowers
tier: draft
as_of: "bump-bot@7b710480965cd1e551e241eb5baa0397f75a7006"
---

The I-IV-only Constitution Alignment drift first recorded on 2026-12-05 (learning/constitution-alignment-20261205T151549-jay-flowers, bump-bot PR #10 reviewer-shadow) recurred on 2026-12-10 (PR #56 reviewer-approval-counts): the proposal again assessed four principles while org constitution v1.3.1 carries five, and again on a change whose subject (App installation contents:read to contents:write) engages Principle V most directly. The repo's house form is now fixed by two precedents - reviewer-live audits principles I-V plus the Development Workflow chapter (including a Cross-Repo Documentation entry citing the website tracker issue), and eval-jsonc-key assesses all five - so a compliant audit carries three parts: a scoping line pinning the org constitution version it assessed against, one sub-heading per active principle matched to the constitution document by count and name, and a Development Workflow chapter entry. The prior learning's one-time guard (compare sub-headings to the constitution before completing the constitution-check task) did not hold across changes: the comparison must run at every proposal, against the constitution file itself rather than the scaffold template, because the template's enumeration historically drifted from the active principle set and silently propagates a partial-pass gate.
