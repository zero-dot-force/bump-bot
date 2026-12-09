---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-09T19:58:05Z
identity: openspec-20261209T195805-jay-flowers
tier: draft
as_of: "bump-bot@a73c7e6b8dc6123b9dc5def4b76212eb70820596"
---

In OpenSpec changes, the proposal's Capabilities ledger must match the specs/<capability>/ delta directories. Precedent: bump-bot's reviewer-shadow declared new capability `reviewer` and placed its only delta at specs/reviewer/. A later change (reviewer-evals) declared a new capability `reviewer-evals` but placed its ADDED-requirements delta under the existing specs/reviewer/ while claiming "Modified Capabilities: None" — on archive the requirements merge into the reviewer capability, leaving the ledger naming a capability that exists nowhere and denying the capability it actually grew. Decide once whether the work is a new capability (own delta dir) or added requirements on an existing one (listed as touched), and keep both artifacts saying the same thing.
