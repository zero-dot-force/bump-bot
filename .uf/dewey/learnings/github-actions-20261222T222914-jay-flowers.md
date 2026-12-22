---
tag: github-actions
author: jay-flowers
category: pattern
created_at: 2026-12-22T22:29:14Z
identity: github-actions-20261222T222914-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

Fail-closed artifact scrubbing in GitHub Actions: ::add-mask:: redacts only the step-log stream, so a workflow that holds a live secret and captures full output into a retained artifact needs a scrub step — and the scrub must gate the upload (if: always() && steps.<id>.outcome == 'success') so a failed scrub uploads nothing, rather than scrubbing best-effort. Equally important: run the scrub before every consumer of the captured output, not just before the upload. Content copied into $GITHUB_STEP_SUMMARY by an earlier step (e.g. cat results/eval-summary.md >> $GITHUB_STEP_SUMMARY) is outside the scrub's reach — the summary channel needs the scrub to run before the summary step, with the summary's read gated on scrub success the same way the upload is. Observed in bump-bot's eval.yml scrub-key work (PR #172 / issue #32): the scrub covers the artifact channel, but the job summary is assembled one step earlier.
