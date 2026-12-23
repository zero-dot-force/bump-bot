---
tag: secret-handling
author: jay-flowers
category: pattern
created_at: 2026-12-23T18:35:13Z
identity: secret-handling-20261223T183513-jay-flowers
tier: draft
as_of: "bump-bot@5eadc2da2cbcd69358cc84aafae3ac63937b1d4b"
---

Suppressing a parser's stderr to keep a secret out of logs (lenient parsers like Bun.JSONC quote the offending input, which can hold the key) also hides "command not found", so a missing tool gets misreported as bad input — the exact misattribution the suppression was meant to prevent. In secret-handling scripts, preflight every external tool with `command -v` before the first suppressed-stderr step and fail with a message naming the tool, never the input. Regression-test it with a restricted-PATH directory holding only the other tools, asserting both the tool-naming message and that a planted fake key value never appears in the output. When the script is a byte-identical mirror of a canonical copy, fix the wording upstream first and re-mirror. (Extends learning/ci-secrets-20261210T122913-jay-flowers.)
