---
tag: advisory-followup
author: jay-flowers
category: gotcha
created_at: 2026-12-17T22:23:50Z
identity: advisory-followup-20261217T222350-jay-flowers
tier: draft
as_of: "bump-bot@af001a6e7663a37f26ec5f7d2c495a78dd3682cb"
---

When a review council's advisories are filed as tracking issues, the follow-up PR that implements them must reference each issue with a Fixes/Closes keyword so they auto-close on merge. An advisory-fix PR that only describes the advisories in prose leaves the tracking issues open after merge — the tracker then misrepresents completed work as open, and the advisory-to-fix audit trail exists only in PR prose. Case: bump-bot PR #144 addressed #137's advisories #139, #140, #141 with no issue references in the PR body. This is the same linkage failure mode seen with change-id-bound website trackers: a holder only counts when its binding to the change is mechanical and checkable.
