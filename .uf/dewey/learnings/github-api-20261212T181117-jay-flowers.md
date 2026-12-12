---
tag: github-api
author: jay-flowers
category: gotcha
created_at: 2026-12-12T18:11:17Z
identity: github-api-20261212T181117-jay-flowers
tier: draft
as_of: "bump-bot@001bfa27748a8e2daa09e1546f98052734a7339f"
---

Deriving a GitHub REST field name by interpolating a mode value into a naming pattern works only by coincidence when the pattern holds. bump-bot's gate interpolated `.allow_${METHOD}_merge` for merge methods rebase|squash|merge: it matched `allow_rebase_merge` and `allow_squash_merge` but not merge, whose real repository-object flag is `allow_merge_commit` (verified against GET /repos/{owner}/{repo} on 2026-12-12; `allow_merge_commits`, as first recorded here, does not exist) — so the repo-settings gate deterministically rejected every repo configured `merge-method: merge` with a misleading "merges are off" error, while the fixture-based suite stayed green because settings fixtures only ever covered rebase and squash. The same line had lived in the source workflow unnoticed because in-repo callers use the rebase default. Pattern: when building API field names from an enum, verify every accepted enum value against the API schema, map mode → field explicitly, and give every accepted mode a fixture — an interpolation that is correct for N-1 values ships a deterministic failure for the Nth.
