---
tag: constitution-alignment
author: jay-flowers
category: pattern
created_at: 2026-12-10T20:07:25Z
identity: constitution-alignment-20261210T200725-jay-flowers
tier: draft
as_of: "bump-bot@7b710480965cd1e551e241eb5baa0397f75a7006"
---

When adjudicating council feedback on an OpenSpec proposal.md Constitution Alignment section that audits fewer principles than the constitution carries (here I–IV against v1.3.1's five, plus the Development Workflow chapter), the accept/author-decides boundary turns on where the omitted principle's substance already lives. If the trade-off is fully reasoned elsewhere in the same change artifacts — as in bump-bot's reviewer-approval-counts change, where the Principle V least-privilege analysis existed at proposal.md:43–45 and design.md:74/76–81 — extending the alignment section to the house form (reviewer-live and eval-jsonc-key precedents: I–V plus a Development Workflow entry) is transcription of an already-made decision, so the feedback is ACCEPT (apply in-PR). Only when the omitted entry would create new substance does the fix become AUTHOR-DECIDES. The recurring tell, seen on reviewer-shadow, reviewer-live, and reviewer-approval-counts: the dropped entry is the principle the change engages most, because agents scope the audit to the principles that pass easily.
