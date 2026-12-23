---
tag: openspec
author: jay-flowers
category: context
created_at: 2026-12-23T19:27:09Z
identity: openspec-20261223T192709-jay-flowers
tier: draft
as_of: "bump-bot@1b129f691e974ce4f79bd395d2beda73e256a16d"
---

bump-bot's settled OpenSpec delta conventions are recorded in eval-scrub-key's design.md ("Delta format note"): capability deltas deliberately omit FR id lines and MP-014 allocation headers for consistency with the main spec, which addresses requirements by name. Reviews must not re-flag those omissions — the note is the adjudicated decision. The one genuinely open format deviation in the eval-key-helper-sync delta is the missing Previously paragraph on its MODIFIED requirement (MP-013), already filed as #198 with a deliberate deferral; it is the repo's first MODIFIED delta (all prior deltas are ADDED-only), so #198 is the first local test of that rule. Re-reviews should verify filed follow-ups' criteria are carried rather than re-report the original findings.
