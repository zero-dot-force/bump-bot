---
tag: mirror-sync
author: jay-flowers
category: pattern
created_at: 2026-12-23T20:44:38Z
identity: mirror-sync-20261223T204438-jay-flowers
tier: draft
as_of: "bump-bot@5e001cea323a3bde6297b7e4ab3a464a7e20a5fd"
---

Verify a byte-for-byte re-mirror PR as the deferred-fix carrier, not as fresh work: (1) check each issue filed against the previous mirror against the diff's changed lines; (2) corroborate the record's blob-hash claims without a shell — the diff's `index <old>..<new>` line must extend the previous mirror's recorded full hash (pre-image) and the new record's claimed full hash (post-image); (3) diff the delta's "Previously" paragraph against the live openspec/specs/<capability>/spec.md verbatim. The upstream half of a byte-identity claim stays recorded-not-verified in bump-bot: .uf/sibling-repos.yaml declares no siblings, so acquire_sibling_evidence returns empty and the repo@commit pin in design.md is the durable provenance.
