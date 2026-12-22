---
tag: secret-handling
author: jay-flowers
category: pattern
created_at: 2026-12-22T23:36:19Z
identity: secret-handling-20261222T233619-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@501197adc7014909096cf60330227f4b1239806e"
evidence:
  - "zero-dot-force/bump-bot#172"
  - ".eval/lib/scrub-key.sh"
---

In a scrub-then-verify secret-removal design, make the verification pass fail toward flagging: read the secret the same way the scrub does, and prefer primitives whose corrupted-input behavior over-reports rather than under-reports — perl's index($_, $ENV{KEY}) with an unset or unexported variable coerces to the empty string and returns 0, flagging every line, so the gate closes. Then gate the downstream consumer (e.g. artifact upload) on the verify pass's outcome. The common corruption modes then fail closed rather than open: an unexported env var makes the verify pass flag everything; an unreadable or unopenable file makes perl exit non-zero, which fails the find -exec and the step. The residual risk of a guard/export mismatch (bump-bot .eval/lib/scrub-key.sh, issue #184) is therefore a withheld artifact (availability), not a leaked one — but only because the second pass inherits the same corrupted input and over-reports.
