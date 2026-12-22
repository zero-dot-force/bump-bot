---
tag: documentation
author: jay-flowers
category: gotcha
created_at: 2026-12-22T23:36:26Z
identity: documentation-20261222T233626-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@501197adc7014909096cf60330227f4b1239806e"
evidence:
  - "zero-dot-force/bump-bot#172"
  - "openspec/changes/eval-scrub-key/design.md"
  - "scripts/test-review.sh"
---

A retroactive design record written after the code shipped can contradict itself: compressed restatements of the validation drift from what the tests actually assert, while the authoritative coverage section stays accurate. In bump-bot's eval-scrub-key record (PR #172), the Decisions section said the scrub regression "plants the key in three files ... and requires all three scrubbed" — the test plants two files and keeps a third near-miss file untouched, and the same record's Coverage strategy section described it correctly. When writing or auditing a retroactive record, re-derive every factual claim from the artifact it describes (read the test, don't recall it), and cross-check repeated claims against each other — the Decisions-section restatement is where the drift lands, and it is the section maintainers read first.
