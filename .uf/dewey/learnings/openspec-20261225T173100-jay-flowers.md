---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-25T17:31:00Z
identity: openspec-20261225T173100-jay-flowers
tier: draft
as_of: "bump-bot@7b1f94b0eab261e62d297a423408f08a3b6ed053"
---

An OpenSpec delta passing `openspec validate --all --strict` does not guarantee its verbatim archive passes. openspec enforces a 500-character requirement limit on the living spec, and MP-013 Previously paragraphs retained past archive push long requirements over it: in bump-bot's reviewer-fr-ids migration, four of the 17 reviewer requirements would overflow with their Previously paragraphs kept in, even though the delta itself validates clean. Archive steps must strip Previously paragraphs — as bump-bot's earlier archives did and reviewer-fr-ids task 1.3 plans — and validate the post-archive spec in a scratch copy (task 1.2's method) rather than trusting the delta's green validation.
