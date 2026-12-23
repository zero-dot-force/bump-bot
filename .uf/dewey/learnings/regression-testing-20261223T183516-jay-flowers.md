---
tag: regression-testing
author: jay-flowers
category: pattern
created_at: 2026-12-23T18:35:16Z
identity: regression-testing-20261223T183516-jay-flowers
tier: draft
as_of: "bump-bot@5eadc2da2cbcd69358cc84aafae3ac63937b1d4b"
---

An absence-path regression test (PATH pruned of a tool via a dir of symlinked copies of only the other tool) proves correct ATTRIBUTION only when it feeds valid input: run the helper with a known-good config so the only possible failure cause is the missing tool, and plant a canary value asserted absent from all output so the same run also proves the no-echo contract. bump-bot's missing-bun / missing-jq tests (scripts/test-review.sh, PR #196, guarding .eval/lib/key-from-opencode-config.sh) do exactly this: they feed the valid JSONC fixture (whose apiKey is "fake-key"), assert the run fails with "^$tool is not installed", and assert fake-key appears nowhere in stdout+stderr. A vacuous failure (right exit code, wrong message — e.g. the pre-fix copy blaming the config) cannot pass, and neither can a secret leak. Note the env-assignment scoping: PATH="..." on the command prefix keeps the restriction to the helper invocation only, leaving the test harness itself unaffected.
