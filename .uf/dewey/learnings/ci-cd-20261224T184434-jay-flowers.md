---
tag: ci-cd
author: jay-flowers
category: pattern
created_at: 2026-12-24T18:44:34Z
identity: ci-cd-20261224T184434-jay-flowers
tier: draft
as_of: "bump-bot@115b7761339f6d46f75fa0c75bf60569c1c8a4bb"
---

A CI secret scrub must gate every egress path out of the results directory, not just the artifact upload: a job-summary step that cats a results file into $GITHUB_STEP_SUMMARY is a second egress that opens silently. Move the summary step below the scrub and branch on steps.<scrub>.outcome, treating any non-success value (failure, cancelled, skipped) as withhold — outcome-based gating fails closed even when the step id is mistyped, since a missing outcome never equals success. Inside the scrub script, fail closed before mutating anything: check external tools with command -v, and reject unexpected node types (find ! -type f ! -type d) in a pre-pass so a failure leaves no half-scrubbed state and the operation stays idempotent and re-runnable. Slurp whole files (perl -0777) in both the rewrite and the verify passes so a secret spanning line boundaries is still matched, and re-read the files afterward to verify — verification-by-re-read makes the scrub self-checking rather than trusting the rewrite.
