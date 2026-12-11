---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-11T22:41:15Z
identity: github-actions-20261211T224115-jay-flowers
tier: draft
as_of: "bump-bot@ab35f71dbbbd23d064d5f3ddbf8440a645e04996"
---

GitHub performs an auto-merge as the identity that enabled it. With `gh pr merge --auto` driven by `GITHUB_TOKEN`, the merge commits as `github-actions[bot]`, the push to the base branch starts NO workflows (GITHUB_TOKEN-caused events do not create workflow runs), and the PR's head branch is NOT deleted even when the repo setting says delete — verified by probe 2026-12-11 in jflowers/automerge-probe (PR 1, merge 281cb8d; control PR 2, user-token-enabled merge on 2280561, push workflow ran). Consequence for any auto-merge gate: a bot-enabled auto-merge lands silently — no CI, release, or deploy on main — until the next human merge wakes the pipelines for two changes at once. Auto-merge enabled by a GitHub App installation token (or a user) merges as that identity and its push starts workflows. GitHub's docs do not state who performs an auto-merge, so probe the behavior rather than inferring it from docs.
