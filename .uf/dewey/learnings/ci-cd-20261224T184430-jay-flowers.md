---
tag: ci-cd
author: jay-flowers
category: pattern
created_at: 2026-12-24T18:44:30Z
identity: ci-cd-20261224T184430-jay-flowers
tier: draft
as_of: "bump-bot@115b7761339f6d46f75fa0c75bf60569c1c8a4bb"
---

A secret-bearing CI output directory has one egress path per workflow sink, and a scrub gate covering only the artifact upload leaves the others as unscrubbed mirrors. bump-bot's nightly eval reads $EVAL_OUT twice after the fixtures run: the upload-artifact step and the $GITHUB_STEP_SUMMARY job summary. eval-scrub-followups (#183) moves the summary write below the scrub and reads steps.scrub.outcome through env, so a failed scrub withholds both the artifact and the summary, and the fallback summary text no longer points at an artifact the upload gate withheld. When auditing a scrub-then-upload gate, enumerate every step that reads the secret-bearing tree — upload, job summary, cache, anything tee-ing into another surface — and gate each on the scrub's outcome.
