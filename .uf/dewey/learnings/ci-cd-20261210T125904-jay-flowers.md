---
tag: ci-cd
author: jay-flowers
category: gotcha
created_at: 2026-12-10T12:59:04Z
identity: ci-cd-20261210T125904-jay-flowers
tier: draft
as_of: "bump-bot@1d72083af7664d0ec5856242b1953ddbbb6abdf1"
---

An org opencode config secret written as JSONC (comments, trailing commas) parses fine in opencode but fails every jq-only consumer: bump-bot's first reviewer-eval nightly (run 48540138832) died with "not an opencode JSON config" before any fixture ran. Fix pattern, shipped in unbound-force/unbound-force@e967182 and mirrored in bump-bot: normalize once through the runtime's JSONC parser — `bun -e 'process.stdout.write(JSON.stringify(Bun.JSONC.parse(await Bun.stdin.text())))'` — then run jq only against the normalized copy, and discard the parser's stderr because bun quotes the offending text, which could embed the key. Any sibling repo still running a pre-e967182 copy of key-from-opencode-config.sh carries the same latent first-run failure.
