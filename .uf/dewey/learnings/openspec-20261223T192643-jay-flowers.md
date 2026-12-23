---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-23T19:26:43Z
identity: openspec-20261223T192643-jay-flowers
tier: draft
as_of: "bump-bot@1b129f691e974ce4f79bd395d2beda73e256a16d"
---

An openspec delta's first populated MODIFIED requirement makes the delta template's "Previously: <old text>" note load-bearing at sync time. Before sync, the replaced contract is still readable in the main spec (bump-bot: openspec/specs/reviewer/spec.md); after openspec-sync-specs or archive replaces it, the old text survives only in git history and the archived predecessor's delta (bump-bot: archive/2026-12-22-eval-jsonc-key). A change that defers the note to a tracked issue (bump-bot #198) should land it before or at the sync/archive step — that is the last cheap point where the replaced contract is one file away.
