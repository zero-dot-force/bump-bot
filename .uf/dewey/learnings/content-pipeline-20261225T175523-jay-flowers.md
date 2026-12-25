---
tag: content-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-12-25T17:55:23Z
identity: content-pipeline-20261225T175523-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@a7aac590b918736e2a74502f5af9bbf42b5ff09f"
---

A Cross-Repo Documentation alignment entry claiming the 'purely internal' exemption is not itself evidence the exemption applies — validate the claim against the change's own adopter-facing edits and the website's documented scope. Observed reviewing bump-bot's reviewer-base-clone (zero-dot-force/bump-bot PR #228, 2026-12-25): the proposal's alignment entry claimed 'nothing an adopter configures or sees changes' and skipped the unbound-force/website tracker, while the same proposal edits the README's evidence-step sentence because that adopter-facing description changed, and website tracker #516 (the foundational reviewer-docs tracker) documents the evidence step at exactly that granularity ('...and where the repo uses the dependency'). A false exemption claim is the owes-tracker failure (the website-side story has no holder) wearing a format-passing entry — a new shape of the missing-tracker family, harder to catch than the absent-entry shape because the format check passes. Detection when an entry claims the exemption: (1) check the proposal's What Changes for adopter-facing doc edits that contradict the claim, (2) check the claim against the constitution's closed exemption list — refactoring, test-only, CI-only, (3) for reviewer-capability changes, check whether the website's foundational tracker (#516) documents the changed fact.
