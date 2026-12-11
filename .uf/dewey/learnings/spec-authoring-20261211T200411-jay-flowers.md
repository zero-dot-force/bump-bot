---
tag: spec-authoring
author: jay-flowers
category: pattern
created_at: 2026-12-11T20:04:11Z
identity: spec-authoring-20261211T200411-jay-flowers
tier: draft
as_of: "bump-bot@4ac4569dbbc96f3d5b1323d5cea4ef715c2c7620"
---

In repos with scaffolded OpenSpec templates, the most recently merged change — not the template — is the operative convention for Constitution Alignment scope. In zero-dot-force/bump-bot, schema.yaml still says "all three org constitution principles" and the proposal template stops at principle IV, while reviewer-approval-counts (merged 2026-12-10 against constitution v1.3.1) established the scope as principles I–V plus the Development Workflow chapter's Cross-Repo Documentation and Gatekeeping Integrity rules — each backed by a concrete artifact: a website-tracker task in tasks.md, an Impact bullet in proposal.md, and alignment subsections. Authoring a new change from the template silently regresses those compliance steps. When writing an OpenSpec change, diff the scaffolded template against the latest merged change in the same repo and follow the newer practice; optionally fix the stale template/schema as a separate follow-up.
