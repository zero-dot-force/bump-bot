---
tag: tier-routing
author: jay-flowers
category: pattern
created_at: 2026-12-22T22:50:03Z
identity: tier-routing-20261222T225003-jay-flowers
tier: draft
as_of: "bump-bot@2dac62925843a7411c20e8385f2ef366fee38438"
---

A secrets-touching CI change shipped on a branch that matches no workflow-tier pattern still owes its OpenSpec record: the MP-008 floor follows the change's content — secret re-derivation, artifact scrubbing, fail-closed upload gating — not its branch name, and the hotfix exemption mandates retroactive documentation rather than waiving it, so the normal and hotfix paths converge on the same artifacts. The accepted remedy (PR #41 precedent, openspec/changes/archive/2026-12-22-eval-jsonc-key/) is a retroactive four-artifact record — proposal, design, tasks, capability delta — with no code change. It must sink the concrete design decisions in design.md (scrub scope, fail-closed upload gate, literal key matching, env-only key handling), name secrets by reference and never by value, and give each delta requirement an FR id line with the MP-014 allocation header — the format gaps the precedent's own delta shipped with.
