---
tag: secret-handling
author: jay-flowers
category: gotcha
created_at: 2026-12-22T22:29:12Z
identity: secret-handling-20261222T222912-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

A fail-closed secret scrub built on line-based tools (perl -pi, grep -n, sed) cannot match a secret containing a newline, and if the verification pass uses the same line-based read it inherits the blind spot: the gate reports success while the secret stays in the artifact. Validate the secret's shape where it enters the pipeline (reject keys containing a newline before scrubbing) or slurp whole files (perl -0777) in both the scrub and the residual check, so the check is not blind to the same inputs the scrub cannot process. Seen in bump-bot's .eval/lib/scrub-key.sh (eval artifact scrubbing, PR #172): both its s/\\Q$key\\E/ replacement and its index()-based residual check are record-per-line.
