---
tag: secret-handling
author: jay-flowers
category: gotcha
created_at: 2026-12-10T12:58:59Z
identity: secret-handling-20261210T125859-jay-flowers
tier: draft
as_of: "bump-bot@1d72083af7664d0ec5856242b1953ddbbb6abdf1"
---

Bun's JSON/JSONC parse failures quote the offending input text in their error output. A shell pipeline that parses secret-bearing config with `bun -e 'process.stdout.write(JSON.stringify(Bun.JSONC.parse(await Bun.stdin.text())))'` must discard that process's stderr (2>/dev/null) and print only a generic failure message, or the parse error can echo the secret into CI logs. Lock the no-echo contract with a regression test that feeds a fake-key config, forces a parse failure, and asserts both the generic message and the absence of the key string in all output. Pattern: bump-bot's .eval/lib/key-from-opencode-config.sh:17-21 (the comment names the bun-quotes-input hazard) guarded by scripts/test-review.sh:385-388.
