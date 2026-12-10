---
tag: review-policy
author: jay-flowers
category: pattern
created_at: 2026-12-10T19:19:21Z
identity: review-policy-20261210T191921-jay-flowers
tier: draft
as_of: "bump-bot@f4f23b4564e96ce30e82d413c8d8cefb810af7e8"
---

Promoting an automated reviewer's approval to 'satisfies required_approving_review_count' by granting its App `contents: write` silently moves the protection that human PRs need a human review from a structural barrier (a read-scoped App's approval never counted) onto the reviewer's own authorship filter (bump-bot: review/scripts/select.sh selects `user.login == "dependabot[bot]"` only). Record that transition in the change's risk section, and pin it with a falsifiable scenario that observes the reviewer's behavior on a human PR (posts no review, decision stays REVIEW_REQUIRED) rather than a PR-state assertion the App itself can satisfy.
