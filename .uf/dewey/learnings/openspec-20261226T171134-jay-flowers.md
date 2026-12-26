---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-26T17:11:34Z
identity: openspec-20261226T171134-jay-flowers
tier: draft
as_of: "bump-bot@08afe45120457e381578de864d0abd4314caa37b"
---

bump-bot's OpenSpec archive-merge house practice: the archived delta keeps its MP-013 "Previously:" note as history, while the merged openspec/specs/<capability>/spec.md drops it. Every other byte of a MODIFIED requirement — id line, requirement text, scenarios — must land in the main spec verbatim from the delta. Six archives before 2026-12-26 (eval-key-helper-sync through reviewer-fr-ids) carry Previously notes while openspec/specs/ carries none, so a merge that rewrites scenario wording beyond the delta or leaves a Previously note in the main spec deviates from the pattern.
