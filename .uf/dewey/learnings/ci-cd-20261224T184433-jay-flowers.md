---
tag: ci-cd
author: jay-flowers
category: pattern
created_at: 2026-12-24T18:44:33Z
identity: ci-cd-20261224T184433-jay-flowers
tier: draft
as_of: "bump-bot@115b7761339f6d46f75fa0c75bf60569c1c8a4bb"
---

A scrub-then-verify secret-removal control must gate every path out of the sensitive directory, not just the artifact upload: a `Write job summary` step that cats `$EVAL_OUT/eval-summary.md` into `$GITHUB_STEP_SUMMARY` is an unmasked output channel that sits outside the upload step's gate. Move the summary step after the scrub and relay `steps.scrub.outcome` through the step's `env` (env relay keeps the workflow expression out of the run block); when the summary must still write on failure (fail-closed messaging under `if: always()`), branch in-script — on any outcome other than `success` write only first-party text saying results are withheld, and copy content from the directory only on success. Anchor the regression tests to the steps themselves with yq (`select(.name == \"Upload results\") | .if`, and a step-name order join for the move), not a whole-file grep that matches the gate string anywhere in the workflow. Observed closing bump-bot #183/#187 (PR #215).
