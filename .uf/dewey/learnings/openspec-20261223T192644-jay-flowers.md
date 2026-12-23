---
tag: openspec
author: jay-flowers
category: context
created_at: 2026-12-23T19:26:44Z
identity: openspec-20261223T192644-jay-flowers
tier: draft
as_of: "bump-bot@1b129f691e974ce4f79bd395d2beda73e256a16d"
---

In bump-bot's openspec dialect, requirement identity is heading-based: no FR-NNN id lines and no allocation headers appear in any delta or main spec, and the repo's own schema templates (openspec/schemas/unbound-force/templates/) don't instantiate the meta-prompt pack's MP-002/MP-013 id-line or MP-014 allocation rules — so those are repo-wide convention questions, not single-PR findings. Delta section completeness also drifted within the repo: the 2026-12-17 gate-app-token delta spells out empty sections ("None."), while the 2026-12-22 eval-jsonc-key and eval-scrub-key deltas omit them. Review new deltas against the most recent sibling's shape and flag only breaks of uniform precedent.
