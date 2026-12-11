---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-11T21:58:14Z
identity: github-actions-20261211T215814-jay-flowers
tier: draft
as_of: "bump-bot@1761c7052847ab2b5e7b1591c3371bc593cee976"
---

When a gate-shaped workflow is ported to a cross-repo composite action driven by a GitHub App token, the documented token contract must be re-derived from the scripts' enumerated API routes and verified with one live run down the success branch — an early-exit smoke test structurally never exercises the permission-sensitive routes. In bump-bot PR #67 the only App-token smoke run stopped at the cooldown condition, so the repo-settings reads (rulesets + branch protection), the dependency-graph compare, and the auto-merge enable never executed on the new token type, and the README example's permission set was copied from a sibling action (checks:read included though no script reads checks). Cheapest fix: run the action once against a ready PR with the cooldown lowered through the input (cooldowns=0 passes the age check), then write the verified route→permission table into the action's token-input description, where operators actually read it.
