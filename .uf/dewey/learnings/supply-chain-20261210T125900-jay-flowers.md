---
tag: supply-chain
author: jay-flowers
category: pattern
created_at: 2026-12-10T12:59:00Z
identity: supply-chain-20261210T125900-jay-flowers
tier: draft
as_of: "bump-bot@1d72083af7664d0ec5856242b1953ddbbb6abdf1"
---

When a repo mirrors a sibling's helper script, pin the provenance as repo@commit in a durable artifact, not as 'copied from <sibling>' prose. bump-bot's reviewer-evals recorded its key-from-opencode-config.sh as 'copied from uf' (proposal.md:11) with no commit; the shared org secret is JSONC, upstream unbound-force fixed its own copy at e967182 after the mirror was taken, and bump-bot learned of the gap only when its first nightly eval run (48540138832) failed — the fix then had to be re-mirrored PR-side (zero-dot-force/bump-bot#41, byte-for-byte). A repo@commit pin in the change's design record lets upstream security fixes to mirrored secret-handling code be found by diffing the pin deliberately, instead of discovered through a CI failure.
