---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-10T15:01:16Z
identity: openspec-20261210T150116-jay-flowers
tier: draft
as_of: "bump-bot@b0917fd822ce732d51f88c892cef1c9a028afc49"
---

OpenSpec sunset clauses ("X MUST be refused until it is specified") burn out silently: the change that specifies X must retire the clause via a MODIFIED Requirements section (restating the requirement without the spent sentence, with a Previously paragraph), because ADDED sections never touch existing text. Otherwise the archived capability spec carries the dead "must be refused" sentence next to the newer requirement that permits it, and reconciliation depends on the reader noticing the temporal contingency — a future contributor or tooling-driven sync can reasonably read the stale clause as still binding.
