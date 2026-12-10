---
tag: github-app-permissions
author: jay-flowers
category: gotcha
created_at: 2026-12-10T19:19:19Z
identity: github-app-permissions-20261210T191919-jay-flowers
tier: draft
as_of: "bump-bot@f4f23b4564e96ce30e82d413c8d8cefb810af7e8"
---

GitHub required-review counting excludes GitHub Apps that lack repository write access even when they hold `pull_requests: write`: zero-dot-force/bump-bot#23 (first live run, 2026-12-10) posted an APPROVE review from an App installed with `contents: read, pull_requests: write, checks: read` and the PR's review decision stayed REVIEW_REQUIRED. When a design depends on an App's approval counting, treat the counting basis — installation permission vs the downscoped token that posts the review — as an open question and verify it with a downscoped token on a fresh head before granting any permission based on the assumption.
