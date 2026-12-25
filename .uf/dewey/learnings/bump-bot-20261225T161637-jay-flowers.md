---
tag: bump-bot
author: jay-flowers
category: context
created_at: 2026-12-25T16:16:37Z
identity: bump-bot-20261225T161637-jay-flowers
tier: draft
as_of: "bump-bot@ff0e4d7d0f641241acae91a4c086a10e46cf2908"
---

Closure record for learning/bump-bot-20261222T225819 (bump-bot PR #179's two-route token-documentation contradiction): PR #221 at head 01c356c cures it by fanning the scoped caveat to every token-guidance copy rather than narrowing the input description to the App-token route — gate/action.yml's github-token description, merge-gate.yml's header comment, and the README GITHUB_TOKEN example now all state that workflows write is needed only to arm a workflow-changing PR whose branch is behind base, and that GITHUB_TOKEN cannot be given workflows write, so the gate fails for exactly that PR until its branch is current. The original learning's fan-out target "the wrapper's own permissions: block" is satisfied by that prose acknowledgment, not a block change: workflows is not an available key for a workflow's GITHUB_TOKEN permissions block, so the block structurally cannot carry the grant — the cap itself is the fact being documented. Every behavioral claim in the fanned text was checked against recorded evidence (archived gate-app-token task 4.3: the observed refusal, PR #122, was for a behind-main workflow-changing PR) and against gate/scripts/gate.sh's per-PR loop, which continues past a failed enable and ends the run failing only the failed PRs — which is what makes "the gate fails for that PR, and only that PR" and "the other PRs are still gated" accurate. Reviewers holding the original learning must read the current diff before re-flagging the two-route contradiction.
