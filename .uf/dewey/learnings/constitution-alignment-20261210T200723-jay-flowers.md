---
tag: constitution-alignment
author: jay-flowers
category: gotcha
created_at: 2026-12-10T20:07:23Z
identity: constitution-alignment-20261210T200723-jay-flowers
tier: draft
as_of: "bump-bot@7b710480965cd1e551e241eb5baa0397f75a7006"
---

Recurrence of the I-IV constitution-audit truncation, bump-bot PR #56 (change reviewer-approval-counts): the proposal.md Constitution Alignment section again assessed four of five active principles, this time on a permission-widening change (App installation `contents: read` -> `contents: write`) whose most-engaged principle, V (Security by Default), is exactly the omitted one. Every other alignment section in the repo's openspec/changes/ audits all five principles (reviewer-live:69, reviewer-shadow:59, reviewer-evals:60, eval-jsonc-key:103), and reviewer-live:37 opens with an explicit audit-scope declaration ("Assessed against the Unbound Force org constitution: principles I-V, and the Development Workflow chapter's cross-repo documentation rule"). The workable guard, extending learning constitution-alignment-20261205T151549: open every Constitution Alignment section with a one-line scope declaration naming the audited principle set, matched to the constitution document by count and name, so a hand-shortened or template-drifted audit is visible in the section's first line instead of only in its missing last heading. Reviewer feedback extending such an audit to the engaged principle is data-driven HIGH, and the fix is record-only when the trade-off is already documented in the change's other artifacts (What Changes, Impact, design.md decisions and risks).
