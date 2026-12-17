---
tag: github-actions
author: jay-flowers
category: pattern
created_at: 2026-12-17T19:50:25Z
identity: github-actions-20261217T195025-jay-flowers
tier: draft
as_of: "bump-bot@eca9e9080dc0dc6f9c65f31fe26212fbabf150e5"
---

When reviewing Dependabot pin bumps by diffing the pinned artifact, scope the diff to the pin's executable surface, not to the pinned path. A composite action pinned by directory (owner/repo/path@sha) executes only that subdirectory, so a subdirectory diff is complete. A reusable workflow pinned by file (owner/repo/.github/workflows/name.yml@sha) can run anything in its own repository — referenced actions, scripts, a checkout of itself — so only a whole-repository diff is complete; diffing the pinned file alone hides script changes the workflow invokes, and diffing the file path as if it were a subdirectory crashes (cd into a file). State the chosen scope in the evidence itself so the reviewer knows what the diff covers and why. (bump-bot PR #137, review/scripts/evidence.sh)
