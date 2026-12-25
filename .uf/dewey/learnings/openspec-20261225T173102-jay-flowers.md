---
tag: openspec
author: jay-flowers
category: context
created_at: 2026-12-25T17:31:02Z
identity: openspec-20261225T173102-jay-flowers
tier: draft
as_of: "bump-bot@7b1f94b0eab261e62d297a423408f08a3b6ed053"
---

bump-bot's reviewer-fr-ids numbering migration verified a reusable pattern: an OpenSpec renumbering delta should copy each requirement's text and scenarios byte-exact from the living spec, changing only the first body line's id prefix and preserving the living spec's line wrapping, so archiving the delta changes exactly one line per requirement and the migration is verifiable by diff; declaring rewrapping a Non-Goal (tracked by the wrap-width issue) keeps that property. The repo's MP-013 precedent is split: gate-app-token's merge-gate delta carried explicit empty MODIFIED/REMOVED sections ("None."), while all 12 archived reviewer deltas — including the first MODIFIED one, eval-key-helper-sync — include only the sections in use, and openspec validate --strict accepts both shapes. Reviews should check a settled section-completeness convention rather than re-derive it per delta.
