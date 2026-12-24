---
tag: openspec
author: jay-flowers
category: context
created_at: 2026-12-24T20:47:32Z
identity: openspec-20261224T204732-jay-flowers
tier: draft
as_of: "bump-bot@04997debc3b371e5804bb9158e52be55dd5e0498"
---

In this repo's OpenSpec flow, each delta's Previously paragraph is written against the prior change's post-state (not the living spec on main), and a PR may archive and sync an earlier unsynced change alongside its own — so a single PR's living-spec diff can span two changes, and the archived deltas, not the PR diff, are the unit that reconstructs the history. Deltas also list only non-empty sections and use name-keyed requirements, while proposals state "None." explicitly for empty capability sections.
