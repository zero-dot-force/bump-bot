---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-11T20:31:01Z
identity: openspec-20261211T203101-jay-flowers
tier: draft
as_of: "bump-bot@3033706e45eb9b4ebb2c67381b942ea25b4a184a"
---

An OpenSpec delta requirement whose normative text covers both directions of a behavior must carry at least one falsifiable scenario per direction. gate-app-token's merge-gate delta says the gate MUST use the token "for turning auto-merge on and off" (spec.md:5) but its scenarios cover only enable and dependency-review-off; meanwhile the design's Decisions and Risks lean on the off direction ("A second gate would see auto-merge 'on by someone else' and leave it alone"; "The breaker takes up to an hour to bite") and the port/test tasks never name it. The implementation then ports the old hard-coded disable predicate unexamined, which fails open under the new enabling identity. When a requirement names on and off, give the off path its own scenario and a named test case before the implementation phase ports the code that owns it.
