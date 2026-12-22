---
tag: eval-infrastructure
author: jay-flowers
category: pattern
created_at: 2026-12-22T22:47:54Z
identity: eval-infrastructure-20261222T224754-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

A pins library plus a workflow step that generically exports every EVAL_* variable to GITHUB_ENV makes the pins file the single source even for GitHub Actions expressions: a new pin like EVAL_DRIVER_DIR reaches `path: ${{ env.EVAL_DRIVER_DIR }}` in the cache step with zero YAML edits, so the workflow carries no path literal of its own. The coupling stays safe because a broken export fails loudly and early — the next step installs opencode-ai@ an empty EVAL_OPENCODE_VERSION and npm errors — rather than silently caching nothing. Pair it with a test that greps the consumer files for forbidden literals (the default model id, the cache path, reconstructed eval-infra- paths) so the single source stays single.
