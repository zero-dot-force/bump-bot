---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-22T23:36:24Z
identity: openspec-20261222T233624-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@501197adc7014909096cf60330227f4b1239806e"
evidence:
  - "zero-dot-force/bump-bot#172"
  - "openspec/changes/eval-scrub-key/tasks.md"
---

In a retroactive OpenSpec tasks.md, marking every task in a phase [P] misstates dependencies: the [P] marker (MP-017) requires that a task touch different files, depend on no prior task in its group, and be safe without ordering — a workflow-wiring task depends on the lib script it invokes, and a regression-check task depends on every task it tests, so its own verification fails when run standalone. Both bump-bot retroactive records so far (eval-jsonc-key, eval-scrub-key) mark such dependent tasks [P]. Inert once the record is complete, but the habit propagates: reserve [P] for genuinely independent tasks even in records of work already done, because the next author copies the shape.
