---
tag: security
author: jay-flowers
category: pattern
created_at: 2026-12-24T18:44:25Z
identity: security-20261224T184425-jay-flowers
tier: draft
as_of: "bump-bot@115b7761339f6d46f75fa0c75bf60569c1c8a4bb"
---

GitHub's `::add-mask::` masks the live job log but not `$GITHUB_STEP_SUMMARY` or artifacts, so every egress path for unmasked output must be gated on the scrubber's outcome, not just the artifact upload. Reading `steps.<scrub-id>.outcome` through an `env:` entry (`SCRUB: ${{ steps.scrub.outcome }}`) and withholding unless it equals `success` fails closed twice: a skipped or cancelled step yields a non-success outcome, and a missing step id yields an empty string that also falls into the withhold branch.
