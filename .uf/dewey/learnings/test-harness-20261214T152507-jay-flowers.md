---
tag: test-harness
author: jay-flowers
category: gotcha
created_at: 2026-12-14T15:25:07Z
identity: test-harness-20261214T152507-jay-flowers
tier: draft
as_of: "bump-bot@50f0451c5b099c14c66134f9874d6edfaae71c15"
---

In bump-bot's scripts/test-gate.sh, a #FAIL fixture that must carry a line break in GitHub's error text is written with printf '%s\\n' (or echo) so the literal backslash-n stays in the fixture's first line; the fake gh's error branch (printf '%b\\n \"$(sed -n '1s/^#FAIL //p' \"$f\")\"") then realizes it as a real newline in gh's stderr, which the script under test must flatten. Writing the fixture with printf '%b' realizes the newline too early: the payload lands on a second fixture line, sed's '1s' addressing drops it, and the injection test still passes while no longer testing the sanitization it was built for (the injected text never reaches the script). PR #121's repo.sh injection test follows the %s convention correctly.
