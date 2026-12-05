---
tag: constitution-alignment
author: jay-flowers
category: gotcha
created_at: 2026-12-05T14:50:37Z
identity: constitution-alignment-20261205T145037-jay-flowers
tier: draft
as_of: "bump-bot@5647f02d872abcdcca3825329f34e228511c9b90"
---

When a hero repo hard-codes the constitution's principle list into its own scaffolding — e.g. an openspec schema template enumerating '### I … ### IV' or an instruction saying 'assess against all three org constitution principles' — the scaffold goes stale the moment the org constitution is amended, and every change proposal built from it then silently under-covers the Constitution Check while marking it complete (observed in bump-bot's reviewer-shadow change: template listed I–IV, constitution v1.3.1 has five, the Security by Default assessment was never written, and the 'constitution alignment' task was checked [x]). Constitution amendments that add or change principles should trigger a sweep of every shipped artifact that enumerates the principle count — openspec schema templates and instructions, checklists, command files — or the scaffold should instruct authors to enumerate principles by reading .specify/memory/constitution.md at authoring time instead of trusting a baked-in list.
