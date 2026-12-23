---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-23T20:14:20Z
identity: openspec-20261223T201420-jay-flowers
tier: draft
as_of: "bump-bot@544f677eb9c95b8a0ddb94a8e0ba36cabe53348f"
---

A review finding that corrects a change record's description of a regression check often has a second stale statement of the same fact in the same record — the Decisions section and the Coverage strategy section both restate what the check plants and asserts. Correcting only the named occurrence leaves the record internally inconsistent (one accurate statement, one inaccurate, side by side). When fixing such a finding, sweep the whole record for the check's fixture and file names (grep the record for run.log, clean.txt, etc.) and align every statement before closing the fix.
