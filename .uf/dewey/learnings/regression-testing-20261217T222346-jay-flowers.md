---
tag: regression-testing
author: jay-flowers
category: pattern
created_at: 2026-12-17T22:23:46Z
identity: regression-testing-20261217T222346-jay-flowers
tier: draft
as_of: "bump-bot@af001a6e7663a37f26ec5f7d2c495a78dd3682cb"
---

A twin test that pins the untested arm of a character class (the .yaml arm of a `\.ya?ml$` workflow-suffix match, say) is only proven when the defect it guards is temporarily re-introduced: narrow the production pattern to the already-tested spelling, confirm the twin fails with the original error signature, then restore the pattern and confirm the suite passes. A twin test never seen failing proves nothing about the regression it claims to catch. In bump-bot PR #144 the .yaml reusable-workflow twin was verified exactly this way: with the pattern narrowed to \.yml$, the subdirectory fallback's cd into a file aborts the evidence run under set -euo pipefail, so the narrowing cannot pass silently.
