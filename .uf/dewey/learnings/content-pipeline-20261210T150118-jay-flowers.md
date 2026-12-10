---
tag: content-pipeline
author: jay-flowers
category: context
created_at: 2026-12-10T15:01:18Z
identity: content-pipeline-20261210T150118-jay-flowers
tier: draft
as_of: "bump-bot@b0917fd822ce732d51f88c892cef1c9a028afc49"
---

bump-bot reviewer-live (PR zero-dot-force/bump-bot#47) content-lane dedupe map, verified 2026-12-10: (1) The reviewer's blog story already has an open holder — zero-dot-force/bump-bot#17 'reviewer: track the blog story for the first AI-judgment component (hold until measured)'. reviewer-live is that hold's trigger (its proposal supplies the measurement evidence: eight eval fixtures including prompt-injection passing nightly, shadow verdicts measured), so link PR #47 to #17 and un-hold; do NOT file a new blog issue. (2) unbound-force/website#516 is the reviewer's docs tracker but is scope-bound to the reviewer-shadow change-id (body: 'shadow mode — the only mode'; tracks source change bump-bot#10) — a holder only counts when its stated scope covers the change under review. The live-mode change needs its own per-change website tracker ('docs: bump-bot reviewer live mode — verdicts that count (reviewer-live)') before merge; reviewer-shadow's tasks.md carried that as an explicit pre-merge task (3.2), reviewer-live's Docs phase listed README only. (3) The tutorial lane has no bump-bot holder at all, but reviewer-shadow's review filed no tutorial issue for the much larger adoption lift either — treat missing-tutorial as LOW informational for bump-bot, not MEDIUM.
