---
tag: review-infrastructure
author: jay-flowers
category: gotcha
created_at: 2026-12-25T17:55:21Z
identity: review-infrastructure-20261225T175521-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@a7aac590b918736e2a74502f5af9bbf42b5ff09f"
---

When a change renames a pipeline stage's fixture contract, sweep every in-repo document of that contract, not just the files listed in the change's What Changes. bump-bot's reviewer-base-clone renamed evidence.sh's CLONE contract from "a checkout of the repo's base branch" to "the PR's base branch" and updated evidence.sh's header, its usage heading, README.md, and the RV-FR-003 delta — but .eval/lib/setup-reviewer.sh's fixture-layout comment still reads "clone/ the repo's base branch", re-importing the exact ambiguity the change removed (that comment feeds the same CLONE variable through the eval fixtures). Before opening such a PR, grep the repo for the old phrase; the only legitimate survivors are archived openspec changes, which are historical records and are never edited back.
