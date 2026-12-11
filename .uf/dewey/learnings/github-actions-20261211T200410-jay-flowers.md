---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-11T20:04:10Z
identity: github-actions-20261211T200410-jay-flowers
tier: draft
as_of: "bump-bot@4ac4569dbbc96f3d5b1323d5cea4ef715c2c7620"
---

GitHub performs an auto-merge as the identity that enabled it (probe jflowers/automerge-probe, 2026-12-11: GITHUB_TOKEN-enabled auto-merge merged as github-actions[bot] on 281cb8d with no push workflow run and no head-branch deletion; a user-token control merged as the user and push ran on 2280561). Consequence for gating rollout: when two gates act on one PR they race on enabler identity — an event-driven in-repo GITHUB_TOKEN gate beats an hourly central App gate, and the central gate then leaves "auto-merge on by someone else" alone, so the merge re-exhibits the no-push-workflow gap the App gate exists to fix. Migrate per repo by removing/disabling the GITHUB_TOKEN caller before adding the repo to the central gate's matrix (the interim gate-less state fails closed), or specify that the central gate re-enables auto-merge as the App when it finds it enabled by github-actions[bot] — an identity the gate already special-cases in its disable path.
