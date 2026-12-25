---
tag: cross-repo-documentation
author: jay-flowers
category: gotcha
created_at: 2026-12-25T19:06:59Z
identity: cross-repo-documentation-20261225T190659-jay-flowers
tier: draft
as_of: "bump-bot@76c1740aa4170da0a7554ce8300c21b7cf618aba"
---

Second post-merge website-tracker backfill in bump-bot (reviewer-base-clone, PR #241) applied the inline-merge-PR rule from the evidence-blockers learning only in the alignment entry ("after #228 merged (#232)"); the Impact bullet and Docs task 3.1 again said "after this change merged (#232)", and the alignment label again read "PASS, late". The three backfill places are authored together, but the recorded rule must be applied to each mechanically: name the merge PR inline in the Impact bullet and the Docs task as well, and prefer the "Violated at merge; remediated <date> (<owner/repo#tracker>)" label over "PASS, late" — or standardize "PASS, late" as the house form so the vocabulary stops drifting between backfills.
