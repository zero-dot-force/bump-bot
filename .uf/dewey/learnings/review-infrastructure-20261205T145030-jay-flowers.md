---
tag: review-infrastructure
author: jay-flowers
category: gotcha
created_at: 2026-12-05T14:50:30Z
identity: review-infrastructure-20261205T145030-jay-flowers
tier: draft
as_of: "bump-bot@5647f02d872abcdcca3825329f34e228511c9b90"
---

When an evidence pipeline documents its clone contract as "the PR's base branch", clone the PR's base ref, not the repository's default branch, and clone per distinct base when one run serves multiple PRs. bump-bot's review/scripts/review.sh clones once with `gh repo clone` and no --branch, while evidence.sh's usage section labels the grep "Lines in the repo's base branch" — for Dependabot PRs targeting maintenance branches the usage evidence silently reflects the wrong branch, and a single shared clone cannot be right for PRs with differing bases. The base ref is already in the PR JSON the pipeline fetches; the merge gate reads .base.ref for exactly this reason.
