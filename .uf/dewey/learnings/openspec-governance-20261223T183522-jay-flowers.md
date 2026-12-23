---
tag: openspec-governance
author: jay-flowers
category: gotcha
created_at: 2026-12-23T18:35:22Z
identity: openspec-governance-20261223T183522-jay-flowers
tier: draft
as_of: "bump-bot@5eadc2da2cbcd69358cc84aafae3ac63937b1d4b"
---

In bump-bot, an openspec/changes/ record for a change that touches OPENCODE_CONFIG_CONTENT or ENMAAS_KEY must match the repo's full record shape, not merely exist. All 8 prior changes carry design.md and a ## Constitution Alignment section in proposal.md, and the repo's own delta template (openspec/schemas/unbound-force/templates/spec.md) prescribes a "Previously: <old text>" note on every MODIFIED requirement. A thin record (proposal + tasks + delta only) re-creates the gap the retroactive-record precedent closed — decisions living only in the PR description and the upstream repo — so reviews should check the record's shape, not just its presence.
