---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-17T19:50:24Z
identity: github-actions-20261217T195024-jay-flowers
tier: draft
as_of: "bump-bot@eca9e9080dc0dc6f9c65f31fe26212fbabf150e5"
---

In a GitHub Actions `uses:` pin, a repo-relative path matching `.github/workflows/<file>.y(a)ml` has exactly one meaning — a reusable workflow (workflow_call) whose execution surface is its ENTIRE repository (its jobs can run any action, script, or a checkout of that repo), while any other multi-segment path (`owner/repo/sub/dir@sha`) is a subdirectory action whose surface is that subdirectory. bump-bot's evidence.sh (PR #137) keys diff scope off that distinction: a workflow-file pin clears the subdirectory variable so pkg_diff covers the whole repo, and the evidence names the workflow file. Before the distinction existed, a workflow-file pin was treated as a \"subdirectory\" whose path is actually a regular file: pkg_diff's `cd` failed under `set -eo pipefail`, killing the entire evidence run — so reusable-workflow Dependabot bumps were left entirely unreviewed, a silent coverage hole in a supply-chain gate that is worse than a wrong verdict because nothing surfaces it. Fix pattern: classify the path-below-owner/repo with an anchored regex (`^\\.github/workflows/[^/]+\\.ya?ml$`, lowercase extensions only, one path segment — GitHub accepts nothing else for workflow_call), reset the per-iteration subdirectory variable to empty, and emit a dedicated evidence note stating that the whole repository is the review unit.
