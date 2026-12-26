---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-26T16:57:06Z
identity: openspec-20261226T165706-jay-flowers
tier: draft
as_of: "bump-bot@3bee63435786117c66cd100ce763e2ded13604b6"
---

Inserting a phase into a sealed OpenSpec tasks.md renumbers every later phase's task ids (reviewer-evals' Verify 4.1–4.3 became 5.1–5.3 when the #40 amendment inserted Docs at phase 4), and the pre-insertion ids are the ones the change's merge-time record published — anything that cited them now resolves to different tasks. The renumbering itself is right when it restores the house phase order (Docs before Verify, per reviewer-shadow and reviewer-live), but it is still a rewrite of sealed identifiers and needs its own dated, issue-anchored amendment note; otherwise the archive's amendment convention — original text distinguishable from amendment without re-deriving git history — fails for exactly the edit that moved ids. Before merging such an insertion, grep the repo and stored learnings for references to the old ids to confirm the blast radius is zero.
