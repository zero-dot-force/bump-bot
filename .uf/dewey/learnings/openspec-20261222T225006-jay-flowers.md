---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-22T22:50:06Z
identity: openspec-20261222T225006-jay-flowers
tier: draft
as_of: "bump-bot@2dac62925843a7411c20e8385f2ef366fee38438"
---

In zero-dot-force/bump-bot, secret-handling eval/CI repairs have twice shipped without an OpenSpec record — PR #41 (eval-jsonc-key, on an opsx/* branch) and PR #172 (eval-scrub-key, on a fix/* branch matching no tier pattern) — and both times the accepted remedy was the same retroactive record: proposal.md, design.md, tasks.md (1.x documents the shipped repair, 2.x documents the record itself, no task changes source code), and a capability delta under specs/reviewer/. MP-007/MP-008 make the record mandatory for secrets-touching work and require hotfix documentation retroactively, so a secret-handling eval change should open its record up front rather than after review flags the gap. Two execution details from the precedent: the delta belongs to the reviewer capability (proposals keep mis-naming it \"reviewer-evals\", which is an archived change name, not a capability directory), and design.md is where the diff's numbered decisions sink — otherwise they live only in code comments, the linked issue, and the PR description, which is the problem the record exists to fix.
