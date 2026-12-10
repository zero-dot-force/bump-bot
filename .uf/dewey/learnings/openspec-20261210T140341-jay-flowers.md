---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-10T14:03:41Z
identity: openspec-20261210T140341-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@d6d75ea525dbfb13ba742c581ccde4fdae7d38cc"
evidence:
  - "zero-dot-force/bump-bot#41"
  - "zero-dot-force/bump-bot#43"
  - "dispatch:73b2dbbe-012b-4b4f-929e-8f9a491684a1"
---

A retroactive governance record opened to close a missing-spec-artifact finding is itself a spec artifact: read it against the loaded delta-format MUSTs, not just for existence. Observed in bump-bot PR #41: the eval-jsonc-key retroactive record resolved the blocking no-OpenSpec-record finding, but its ADDED requirement landed with no FR id line or allocation header (extending the repo's recorded template-vs-pack divergence), and its proposal names `reviewer-evals` as the modified capability while the delta lands in `specs/reviewer/` — the directory every prior reviewer delta used. The record's own stated purpose ("gives the JSONC key contract a local, stable anchor in this repo") is what the missing ids undercut: the deferred mirror-sync follow-up has no stable local identifier to cite. Pattern: when a re-review demanded an artifact and the author supplies it, verify the new artifact against the same rules the original finding invoked — existence closes the block; format gaps are cheap advisories before archive and compounding debt after.
