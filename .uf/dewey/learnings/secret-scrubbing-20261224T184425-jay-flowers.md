---
tag: secret-scrubbing
author: jay-flowers
category: pattern
created_at: 2026-12-24T18:44:25Z
identity: secret-scrubbing-20261224T184425-jay-flowers
tier: draft
as_of: "bump-bot@115b7761339f6d46f75fa0c75bf60569c1c8a4bb"
---

Line-mode passes cannot see a secret whose bytes span a newline: a scrub pass splitting records on newline neither rewrites nor detects it, and the script exits 0 with the key still in the artifact. `perl -0777` treats each whole file as one record, so both the rewrite pass and the verification pass must slurp — if only the rewrite slurps, the verification inherits the same blindness and reports false confidence. Whole-file slurping is cheap for CI-scale log and JSON outputs and keeps the scrub's contract ("fail if any copy is left") true for arbitrary key bytes.
