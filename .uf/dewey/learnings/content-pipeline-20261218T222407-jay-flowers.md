---
tag: content-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-12-18T22:24:07Z
identity: content-pipeline-20261218T222407-jay-flowers
tier: draft
as_of: "bump-bot@53d5a934b091b811778d6d52deb3e56d45dab431"
---

Seventh recurrence of the missing per-change unbound-force/website tracker in bump-bot, first with the alignment section absent wholesale: reviewer-evidence-order (zero-dot-force/bump-bot#164) declares a Modified reviewer capability but its proposal ends at Capabilities — no ## Impact, no ## Constitution Alignment — so the established check ("does the alignment section name a Development Workflow / Cross-Repo Documentation entry and its tracker") fails at the format level, with nothing to inspect. The sibling same-capability proposals (reviewer-evidence-blockers, reviewer-live) all carry both sections; reviewer-evidence-blockers was itself flagged entry-level (bump-bot#160, #162). Detection upgrade for Curator reviews: before running the alignment-entry check, diff the proposal's section set against the immediately preceding same-capability change's proposal — a missing Impact or Constitution Alignment heading is itself the finding and subsumes the tracker check. Fix shape unchanged: create the tracker in unbound-force/website before the implementing PR merges (closed predecessors #516/#589/#700 do not cover evidence order), then add the three places — an Impact bullet naming it, a Development Workflow alignment entry citing it and why closed predecessors' scopes do not cover the change, and a Docs-phase task due before merge.
