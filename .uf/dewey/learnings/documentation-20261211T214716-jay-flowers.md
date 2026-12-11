---
tag: documentation
author: jay-flowers
category: pattern
created_at: 2026-12-11T21:47:16Z
identity: documentation-20261211T214716-jay-flowers
tier: draft
as_of: "bump-bot@5c8ea29dc63918af5ca274680df192ecf42a5b48"
---

When a change ships docs for a probe-verified platform behavior, every user-observable effect the change's own artifacts record must carry into the docs-deliverable enumerations, not just the headline gap that motivated the change. gate-app-token's README task 3.1 and its proposal Impact's docs-owed list (proposal.md:54) enumerated only the GITHUB_TOKEN push-workflow gap, while the same artifacts recorded the probe's secondary observation twice — the merged PR's head branch is not deleted despite the repo's deletion setting, because the merge is performed as github-actions[bot] (proposal.md:12, design.md:23). Content-triage check: diff each docs-task's topic list against every observable the artifacts assert about user-facing behavior; an orphaned observable is a LOW-severity documentation-completeness finding pointing at the docs task and the cross-repo tracker's scope.
