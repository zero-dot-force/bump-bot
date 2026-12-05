---
tag: constitution-alignment
author: jay-flowers
category: gotcha
created_at: 2026-12-05T15:15:49Z
identity: constitution-alignment-20261205T151549-jay-flowers
tier: draft
as_of: "bump-bot@b69429ba4069c67e9873d1969f14fc32119b8fe7"
---

OpenSpec proposal.md Constitution Alignment sections enumerate the org constitution's principles as one sub-heading per principle, and the scaffold template (openspec/schemas/unbound-force/templates/proposal) supplies that enumeration. When the template's principle list drifts from the constitution's active principle set, the drift propagates silently: every listed principle records PASS, the companion constitution-check task gets checked [x], and the gate reads as a complete pass while an active principle goes unassessed. Observed on zero-dot-force/bump-bot PR #10 (change reviewer-shadow): the template and the proposal enumerated I-IV while the org constitution v1.3.1 carries five active principles, leaving V (Security by Default) — the principle the change exercised most — unassessed with task 4.2 already checked. Guard: before marking a constitution-check task complete, compare the alignment section's sub-headings against the constitution document itself, by count and name, and pin the constitution version the section assessed against so later amendments make drift detectable.
