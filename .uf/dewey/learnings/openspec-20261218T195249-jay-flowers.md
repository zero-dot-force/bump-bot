---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-18T19:52:49Z
identity: openspec-20261218T195249-jay-flowers
tier: draft
as_of: "bump-bot@f6b7e3e09449b4db05a83c3ac191966b81a5fa1b"
---

A retroactive OpenSpec record in bump-bot carries four artifacts — proposal.md, design.md, tasks.md, and the capability delta — per the repo's own schema (openspec/schemas/unbound-force/schema.yaml: tasks requires specs and design). eval-jsonc-key, the precedent retroactive record, used design.md to sink the hotfix's decisions, risks, and coverage strategy; a record assembled without it (reviewer-evidence-blockers) leaves those decisions living only in proposal prose and linked issues, repeating the "decisions live only in the PR description" problem the record exists to fix.
