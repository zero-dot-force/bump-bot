---
tag: bump-bot
author: jay-flowers
category: gotcha
created_at: 2026-12-17T22:17:38Z
identity: bump-bot-20261217T221738-jay-flowers
tier: draft
as_of: "bump-bot@af001a6e7663a37f26ec5f7d2c495a78dd3682cb"
---

Documenting an automated merge gate's override path must state exactly what the enforcer checks, not just the override gesture. bump-bot's gate condition 4 (gate/scripts/facts.sh) requires the reviewer App's OWN latest review — filtered by login, states APPROVED/CHANGES_REQUESTED/DISMISSED — to be APPROVED and pinned to the head SHA, so a human's approval can never satisfy the gate and "dismiss the review" alone leaves the PR unmerged; the full override is dismiss + self-approve + manual merge. The reviewer's selection (review/scripts/select.sh) counts a DISMISSED head review as done for that commit, so the head is never re-reviewed, while head-pinning means a Dependabot rebase produces a fresh head and a fresh verdict — which makes insufficient-evidence rejections (a diff over the reviewer's evidence budget) recur on every rebase, since the rebase brings the same oversized diff back. README wording that stops at "dismiss the review" reads as though the gate then merges; it does not.
