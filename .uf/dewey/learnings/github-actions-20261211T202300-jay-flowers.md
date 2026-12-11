---
tag: github-actions
author: jay-flowers
category: context
created_at: 2026-12-11T20:23:00Z
identity: github-actions-20261211T202300-jay-flowers
tier: draft
as_of: "bump-bot@4ac4569dbbc96f3d5b1323d5cea4ef715c2c7620"
---

bump-bot's gate-app-token change (PRs #66/#67) ships the fix for the gap reviewer-live recorded as a non-goal: merges performed with GITHUB_TOKEN push to the base branch but start no workflows (GitHub starts no workflows for github-actions[bot]-authored pushes), so any per-repo auto-merge gate running on GITHUB_TOKEN silently skips post-merge CI, release and deploy. The fix is a reusable composite action (zero-dot-force/bump-bot/gate, gate/action.yml) driving the same deterministic gate with a per-run GitHub App installation token minted via actions/create-github-app-token (contents write, pull requests write, checks read), taking the target repository as an input so one scheduled central repo can gate many repos. Two portable mechanics: the gate only turns off auto-merge that its own gate-login enabled (two gates on one repo cannot fight), and dependency review moves from actions/dependency-review-action to the dependency-graph compare API, which works on any repo the token can read and fails closed when the graph cannot answer.
