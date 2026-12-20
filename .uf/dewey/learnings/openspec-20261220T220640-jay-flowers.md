---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-20T22:06:40Z
identity: openspec-20261220T220640-jay-flowers
tier: draft
as_of: "bump-bot@1263e2ffa7ebf7b9743972ca0720c90158614fa4"
---

OpenSpec delta text archives verbatim into the main spec, so a scenario or requirement that names a sibling change by id ("as <change-name> specifies") leaves the archived spec pointing at a directory that later moves to the archive — and dangles entirely during the window between the two changes' archives. State the behavior in the requirement text itself and keep change-id references in proposal.md and design.md prose, where they are contextual rather than normative.
