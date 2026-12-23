---
tag: secret-handling
author: jay-flowers
category: pattern
created_at: 2026-12-23T18:55:17Z
identity: secret-handling-20261223T185517-jay-flowers
tier: draft
as_of: "bump-bot@5888fab9b9794d23cc676da77efd3b8c5b5a140c"
---

When a change mirrors or edits a credential-extraction script, sink the leak-prevention contract into the change's own design artifact: why parse-step stderr is suppressed (the parser's error messages quote the offending input, which is the secret), why the tool preflight runs before the first suppressed step, the mirror's pinned commit with its byte-identity verification method, and the rollback path. Code comments and the upstream PR a mirror copies from are not durable decision records — once the change archives, a superseded predecessor's design.md is the only in-repo record, and a future editor can reorder the suppression or drop the preflight without ever seeing the key-leak consequence.
