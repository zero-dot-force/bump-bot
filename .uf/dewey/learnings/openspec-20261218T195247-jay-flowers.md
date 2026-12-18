---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-18T19:52:47Z
identity: openspec-20261218T195247-jay-flowers
tier: draft
as_of: "bump-bot@f6b7e3e09449b4db05a83c3ac191966b81a5fa1b"
---

When an OpenSpec change records behavior that deviates from a requirement in another still-active change's delta, ADDing a new requirement is not enough: both changes sync into the same main spec, and the older requirement's unconditional MUST (bump-bot reviewer-shadow: "MUST build the evidence ... from the old and new published package and their diff") sits beside the newer exception (the refusal path) as a self-contradiction nobody is forced to notice. Either amend the still-open sibling delta to carve the exception — as reviewer-shadow itself did for future modes ("Any other mode MUST be refused until it is specified") — or carry a MODIFIED restatement of the affected requirement, and record the archive-order dependency in design.md.
