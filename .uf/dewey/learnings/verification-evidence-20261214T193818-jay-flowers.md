---
tag: verification-evidence
author: jay-flowers
category: pattern
created_at: 2026-12-14T19:38:18Z
identity: verification-evidence-20261214T193818-jay-flowers
tier: draft
as_of: "bump-bot@8dfcdae522f9ef616f1e6020b8e935410479831b"
---

A rollout-verification tick that records only a negative observation (e.g. "human PRs received no review from the bot") cannot distinguish a working filter from an idle actor. Make the tick conclusive by recording a contemporaneous positive control: any action the actor demonstrably took in the same window (a review posted on a Dependabot PR, a run that found nothing to review), pairing the containment side with the action side. Observed in bump-bot's reviewer-approval-counts change (PR #125): task 3.3 ticked the human-PR invariant on four un-reviewed human PRs while task 3.2 (first live approval with the downscoped token) was still open, leaving open whether the reviewer posted any review at all in the observation window. This refines the earlier rollout-evidence learning (rollout-evidence-20261210T174815-jay-flowers): record the action and the containment both.
