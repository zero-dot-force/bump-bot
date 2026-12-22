---
tag: github-actions
author: jay-flowers
category: pattern
created_at: 2026-12-22T22:50:05Z
identity: github-actions-20261222T225005-jay-flowers
tier: draft
as_of: "bump-bot@2dac62925843a7411c20e8385f2ef366fee38438"
---

Closing the ::add-mask:: artifact gap in GitHub Actions takes three fail-closed pieces, not a scrub alone: (1) a post-run scrub step under `if: always()` that reads the secret from the environment (never argv, never printed) and replaces every copy as a literal string (`perl -pi -e 's/\Q$ENV{KEY}\E/***/g'`), so it runs however the job ended; (2) a verification pass that re-scans the tree and fails the step, naming only files, never content; (3) the artifact upload gated on the scrub's outcome (`if: always() && steps.scrub.outcome == 'success'`), so a failed or cancelled scrub uploads nothing. Masking still covers the live log; the scrub-plus-verify-plus-gate covers the artifact, whose retention outlives the log. Shipped in bump-bot's eval.yml with .eval/lib/scrub-key.sh (issue #32).
