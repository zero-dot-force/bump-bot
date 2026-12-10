---
tag: ci-secrets
author: jay-flowers
category: gotcha
created_at: 2026-12-10T12:29:13Z
identity: ci-secrets-20261210T122913-jay-flowers
tier: draft
as_of: "bump-bot@d0f25c8f47a181176821b0071967b26ff8adbb51"
---

An org secret holding an opencode config is authored as JSONC (comments, trailing commas) because opencode accepts it — but jq, the natural extractor, is strict JSON and fails on it, surfacing in CI as a misleading "bad config" error. When extracting a key from such a secret: normalize before jq with a lenient parser (Bun.JSONC.parse → JSON.stringify); route the parser's stderr to /dev/null, because lenient parsers quote the offending input in errors and the input can contain the secret; run every jq pass against the normalized variable, never the raw secret; and regression-test both directions — a JSONC fixture (comment + trailing commas) must extract, and a broken-config case must fail with a message that provably does not contain the planted key value.
