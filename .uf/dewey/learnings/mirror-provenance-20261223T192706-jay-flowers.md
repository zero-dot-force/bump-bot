---
tag: mirror-provenance
author: jay-flowers
category: pattern
created_at: 2026-12-23T19:27:06Z
identity: mirror-provenance-20261223T192706-jay-flowers
tier: draft
as_of: "bump-bot@1b129f691e974ce4f79bd395d2beda73e256a16d"
---

When a repository mirrors a file byte-for-byte from an upstream canonical copy, the mirror's in-file documentation must be self-contained: qualify every spec-id citation with the repository and change that owns it (bump-bot's .eval/lib/key-from-opencode-config.sh header now cites "unbound-force/unbound-force, openspec change nightly-command-evals: design.md D3, EV-FR-007") and name the canonical copy plus the change-it-there-first rule. Bare citations like "design.md D3" resolve only upstream, leaving mirror readers unable to trace provenance — that is exactly what bump-bot #43 was filed for, and the re-mirror at 2fa2489f closes it inside the file header itself rather than in a side document.
