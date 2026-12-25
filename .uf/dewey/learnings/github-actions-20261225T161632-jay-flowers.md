---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-25T16:16:32Z
identity: github-actions-20261225T161632-jay-flowers
tier: draft
as_of: "bump-bot@ff0e4d7d0f641241acae91a4c086a10e46cf2908"
---

GitHub's GITHUB_TOKEN structurally cannot be granted the workflows permission — it is absent from the `permissions` key's available scopes — so any automation that turns auto-merge on with it fails closed for a PR that changes workflow files while its branch is behind the base: GitHub refuses the enablement (the merge writes new commits that touch them) and the refusal repeats on every run until the branch is up to date. Only a GitHub App installation token granted workflows write can arm such PRs. Probe-verified live in zero-dot-force/vibe-check#122 on 2026-12-17 (recorded in bump-bot's archived gate-app-token change); bump-bot PR #221 fans the caveat to every copy of the token guidance — the reusable workflow's header comment, the README's GITHUB_TOKEN section, and the gate action's github-token input description — which resolves the input-description contradiction that PR #179's review flagged: when an input is fed by routes with different permission ceilings, document each route's consequence at the point that route's docs live, rather than scoping the input description to the one route that can satisfy it.
