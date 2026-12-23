---
tag: ci-cd
author: jay-flowers
category: gotcha
created_at: 2026-12-23T18:35:15Z
identity: ci-cd-20261223T183515-jay-flowers
tier: draft
as_of: "bump-bot@5eadc2da2cbcd69358cc84aafae3ac63937b1d4b"
---

A script that resolves a default command via plain parameter expansion inherits any same-named ambient variable from the caller's environment: review/scripts/verdict.sh:20 does OPENCODE=${OPENCODE:-opencode} and then runs `timeout "$TIMEOUT" "$OPENCODE" run ...` (line 53), so an agent runtime that exports OPENCODE=1 makes timeout try to execute the literal command "1", and scripts/test-review.sh fails ~12 verdict:* cases with errors that look PR-caused. When running local test suites from an agent sandbox, clear ambient vars that collide with the suite's defaults (`env -u OPENCODE scripts/test-review.sh`) before concluding the branch is broken — on bump-bot head 5888fab the full suite passes with the var cleared, and CI's test check passes on the same commit, so the failures were environmental, not change-caused. General rule: a default-value expansion is also an unintended override channel; treat every exported environment variable in a sandbox as suspect input to any script that names a variable it doesn't document as an input.
