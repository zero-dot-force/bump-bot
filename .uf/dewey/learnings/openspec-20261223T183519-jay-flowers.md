---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-23T18:35:19Z
identity: openspec-20261223T183519-jay-flowers
tier: draft
as_of: "bump-bot@5eadc2da2cbcd69358cc84aafae3ac63937b1d4b"
---

bump-bot's first substantive '## MODIFIED Requirements' entry (eval-key-helper-sync's reviewer delta, PR #196) shipped without a Previously paragraph, though the deployed delta template prescribes it (openspec/schemas/unbound-force/templates/spec.md:16, 'note: "Previously: <old text>"') and MP-013 MUSTs it; the repo's only prior MODIFIED section was gate-app-token's explicit 'None.'. FR-id lines and MP-014 allocation headers are a recorded conscious deviation (the eval-scrub-key design.md delta-format note), but no recorded deviation covers the Previously paragraph — until a change records one, every MODIFIED delta must carry it, and the conscious-deviation note in design.md is the mechanism for opting out. The paragraph matters most at archive time: the archived delta is the only place a reader sees both the new contract and the one it replaced without diffing the main spec.
