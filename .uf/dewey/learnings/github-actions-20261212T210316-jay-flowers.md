---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-12T21:03:16Z
identity: github-actions-20261212T210316-jay-flowers
tier: draft
as_of: "bump-bot@c28fcf10cbc91f0196a485085e034577c6c6e6bf"
---

In a GitHub Actions reusable workflow (workflow_call), the job context's workflow_repository and workflow_sha name the CALLED workflow's own repository and commit, not the caller's — verified on a real runner 2026-12-12 (recorded in zero-dot-force/bump-bot openspec/changes/gate-app-token/design.md and .github/actionlint.yaml). That is exactly what lets a caller's @<sha> pin on the reusable workflow also pin the companion action the called workflow checks out at runtime (repository: job.workflow_repository, ref: job.workflow_sha, then uses: ./<path>), so the workflow and the action cannot drift apart. Gotchas: actionlint (1.7.12 at the time, and any version lacking these properties in its schema) reports "property workflow_(repository|sha) is not defined" as a false positive — accommodate with a path-scoped, message-scoped ignore in .github/actionlint.yaml carrying the dated verification, so the lint gate stays real for everything else; and assert the pin expression mechanically in a test (yq over the workflow) since nothing else fails when someone reverts to a mutable ref.
