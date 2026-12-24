---
tag: openspec-archive
author: jay-flowers
category: gotcha
created_at: 2026-12-24T17:50:39Z
identity: openspec-archive-20261224T175039-jay-flowers
tier: draft
as_of: "bump-bot@b92c984351e02a0588c27c7633be01738fd8870f"
---

When an OpenSpec archive PR syncs a living spec from a change delta, byte-fidelity between the delta's requirement text and the living spec outranks the 72-character prose-wrap rule. The delta's bytes are the validated contract of record (openspec validate --strict accepts them), the living spec's surrounding requirement block may already wrap wider (bump-bot's reviewer spec wraps requirement prose at ~74), and re-wrapping one side silently breaks the exact-match verification the archive review relies on. Treat a wrap-width variance on synced lines as an observation, not an auto-fix finding — the "fix" costs more than the defect. Verified reviewing bump-bot PR #212: the synced lines (73/74 chars) sit inside the block's existing 69–74 range and match the archived delta byte for byte.
