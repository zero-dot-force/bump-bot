---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-20T22:06:41Z
identity: openspec-20261220T220641-jay-flowers
tier: draft
as_of: "bump-bot@1263e2ffa7ebf7b9743972ca0720c90158614fa4"
---

When two unarchived OpenSpec changes conflict on one requirement, amend the still-open sibling change's delta in place to carve the exception, and record the resulting archive order in design.md. A MODIFIED delta written against text that has not reached the main spec yet cannot be validated against anything, and archiving in the wrong order leaves the main spec briefly self-contradictory; the in-place amendment plus a recorded order keeps every intermediate state consistent.
