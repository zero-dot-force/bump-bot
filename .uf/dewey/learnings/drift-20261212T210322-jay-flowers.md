---
tag: drift
author: jay-flowers
category: pattern
created_at: 2026-12-12T21:03:22Z
identity: drift-20261212T210322-jay-flowers
tier: draft
as_of: "bump-bot@c28fcf10cbc91f0196a485085e034577c6c6e6bf"
---

When a config-embedded logic copy is the drift hazard, the durable fix is structural, not a stronger parity test: eliminate the copy by demoting the config artifact to a thin wrapper that delegates to the single copy. In bump-bot (zero-dot-force/bump-bot #84, PR #116): ~130 gate lines lived in both .github/workflows/merge-gate.yml and gate/scripts/, guarded only by a line-grep drift check; the fix rewrote the workflow as a wrapper that checks the gate action out at its own commit and calls it, leaving one copy. Retire the parallel test suite with the copy, and keep only wrapper-level tests: the event-selection cases, a mechanical input-mapping check against the action contract (passed ⊆ declared, required ⊆ passed, via yq over both files), and a literal assertion of the pin expression. This closes the class of drift a line-grep can never cover (learning bump-bot-20261211T202254) by removing the second body rather than guarding it.
