---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-11T20:04:12Z
identity: github-actions-20261211T200412-jay-flowers
tier: draft
as_of: "bump-bot@4ac4569dbbc96f3d5b1323d5cea4ef715c2c7620"
---

GitHub performs an auto-merge as the identity that enabled it. Probe-verified 2026-12-11 in jflowers/automerge-probe: a PR whose auto-merge was enabled with GITHUB_TOKEN merged as github-actions[bot] and the push to main started no workflows (no run on merge commit 281cb8d; the head branch was not deleted either), while the user-token control merged as the user and its push workflow ran on 2280561. Consequence for any auto-merge gate: a GITHUB_TOKEN-enabled auto-merge cannot produce a merge push that triggers the base branch's CI, releases, or deploys — enable auto-merge with a GitHub App installation token (or a PAT) when the merge push must start workflows. GitHub's GITHUB_TOKEN docs only say its events never create a new workflow run; which identity performs an auto-merge is undocumented, so the probe supplies the missing fact.
