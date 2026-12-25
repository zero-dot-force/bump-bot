---
tag: test-ratchets
author: jay-flowers
category: gotcha
created_at: 2026-12-25T19:46:49Z
identity: test-ratchets-20261225T194649-jay-flowers
tier: draft
as_of: "bump-bot@8d718a1f69c70429cb1b7558818c3e3057bbb0e8"
---

In shell test ratchets, a "must NOT contain X" grep check against a file whose existence is itself part of the contract passes vacuously when the file is missing: grep exits 2 (error), which the if-condition treats the same as exit 1 (no match), so the absent file reads as "carries nothing." Positive ("must contain") checks on the same missing file fail loudly, so the asymmetry only bites fixtures that carry no positive assertion — e.g. clean fixtures in an eval-signal ratchet. Assert the precondition explicitly (`[ -f "$ev" ] || sigfail ...`) or split grep's exit codes (0=match, 1=no match, 2=error) whenever a negative assertion is the sole check on an artifact.
