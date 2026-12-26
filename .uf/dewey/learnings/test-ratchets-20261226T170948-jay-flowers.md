---
tag: test-ratchets
author: jay-flowers
category: gotcha
created_at: 2026-12-26T17:09:48Z
identity: test-ratchets-20261226T170948-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@458e206d866165d56bce683afc854cd84dada749"
---

When a shell test gate inlines a dying artifact's tail into its failure detail (because the temp dir's EXIT trap deletes the artifact), two sizing rules apply. Size the inline block against every unchanged consumer's render window, not the single failure it diagnoses: bump-bot's fail() prints only the first 40 lines of the detail file, so two 21-line setup-tail entries already push a third failure — and a count-ratchet detail appended after the loop — out of the printed report while the trap shreds the full file. And attach the tail to every failure branch that names the same dying artifact: a no-readable-evidence.md branch that reports the artifact's state while the setup log holding the run that produced nothing is deleted unexamined loses the only context that branch will ever have.
