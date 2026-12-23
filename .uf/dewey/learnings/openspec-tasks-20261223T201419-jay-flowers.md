---
tag: openspec-tasks
author: jay-flowers
category: gotcha
created_at: 2026-12-23T20:14:19Z
identity: openspec-tasks-20261223T201419-jay-flowers
tier: draft
as_of: "bump-bot@544f677eb9c95b8a0ddb94a8e0ba36cabe53348f"
---

In this repo's OpenSpec tasks.md convention, unmarked tasks run sequentially first and [P] tasks run after them, within a group. Dropping [P] from dependent tasks while leaving it on the task they depend on declares the reverse order — the root [P] task is sequenced after the sequential tasks that consume its output. When a fix removes [P] markers for dependency reasons, re-check the implied ordering of every remaining marker in the group; a lone [P] on the first task of a dependency chain should also lose its marker.
