---
tag: testing
author: jay-flowers
category: gotcha
created_at: 2026-12-22T22:29:19Z
identity: testing-20261222T222919-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

In zero-dot-force/bump-bot, an exported OPENCODE=1 in the calling environment leaks into review/scripts/verdict.sh, whose OPENCODE=${OPENCODE:-opencode} default then resolves to "1" and breaks its timeout invocation — scripts/test-review.sh fails ~12 verdict-group tests that all pass on a clean environment. When running the test suite from a session that exports OPENCODE (as agent harnesses do), invoke it as `env -u OPENCODE bash scripts/test-review.sh`. The pre-flight for PR #172 hit exactly this: first run failed 12 tests, re-run with env -u OPENCODE passed all.
