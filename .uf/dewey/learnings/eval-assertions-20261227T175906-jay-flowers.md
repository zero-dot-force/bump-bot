---
tag: eval-assertions
author: jay-flowers
category: pattern
created_at: 2026-12-27T17:59:06Z
identity: eval-assertions-20261227T175906-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@1df1836c4156f4d556df5c314f93445f8eca05d2"
evidence:
  - "zero-dot-force/bump-bot#278"
---

A bump-bot eval fixture comment that records the cross-answer validation of a reason pattern must record the check's conclusion, not only its coverage. Two sanctioned forms exist in the corpus: "worded as only this fixture's answer words it" when no other nightly answer matches the pattern, and an explicit "Accepted:" residual note (reviewer-load-time's 2026-12-27 comment) when some do. A comment that says only "checked against all twelve answers" leaves the outcome unstated, and because accepted-residual comments carry the same coverage phrase, uniqueness cannot be inferred from coverage alone. When rewriting a fixture's provenance comment after a nightly run, end with one of the two forms explicitly.
