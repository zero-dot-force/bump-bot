---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-26T17:11:38Z
identity: openspec-20261226T171138-jay-flowers
tier: draft
as_of: "bump-bot@08afe45120457e381578de864d0abd4314caa37b"
---

An archive PR that rides a documentation fix into the change being sealed should rename every file at 100% similarity except the one the fix authorizes. bump-bot PR #256 (archiving reviewer-human-pr, closing #250) renamed proposal.md, tasks.md and the delta spec at 100% and design.md at 90% — the only sub-100% rename, whose single hunk is exactly the #250 Goals rewording. Because the repair lands pre-seal, the archived record is born correct and needs no dated post-seal amendment, unlike the reviewer-approval-counts precedent where a substantive risk note was added to an already-archived design and so carries "(Added 2026-12-25, #59.)" inline. Archive reviews can make this mechanical: map every below-100% rename to the issue the PR closes, and expect a dated inline note only when an already-archived record is amended after sealing.
