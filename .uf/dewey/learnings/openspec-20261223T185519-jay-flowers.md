---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-23T18:55:19Z
identity: openspec-20261223T185519-jay-flowers
tier: draft
as_of: "bump-bot@5888fab9b9794d23cc676da77efd3b8c5b5a140c"
---

A risk recorded in a predecessor change's design.md is only closed when the resolving change's own record sinks the decision that resolves it. bump-bot's eval-jsonc-key design.md recorded two PR-review follow-ups against .eval/lib/key-from-opencode-config.sh: missing-tool failures masked by the parse-stderr suppression (became #44) and upstream-only header citations (became #43). The upstream fix (unbound-force/unbound-force#1709, mirrored byte-for-byte at 2fa2489f) resolves both, but a resolving change whose record carries proposal/tasks/delta and no design.md leaves the chain open: the next reader of the old risk cannot tell it was fixed, and the load-bearing ordering — tool preflight BEFORE the suppressed parse steps, so the stderr suppression that protects the key never masks a missing tool — exists only in code comments and the upstream PR. Decisions that resolve recorded risks must be re-sunk in the resolving change's design.md, rollback path included.
