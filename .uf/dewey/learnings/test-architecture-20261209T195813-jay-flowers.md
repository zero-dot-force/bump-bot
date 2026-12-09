---
tag: test-architecture
author: jay-flowers
category: pattern
created_at: 2026-12-09T19:58:13Z
identity: test-architecture-20261209T195813-jay-flowers
tier: draft
as_of: "bump-bot@a73c7e6b8dc6123b9dc5def4b76212eb70820596"
---

When an eval harness builds fixture inputs by running a production script at fixture-setup time, add a keyless CI lane that runs every fixture's setup and asserts the generated input carries the fixture's intended signal (the planted failure marker, the malicious line, the line-count delta). One-time manual verification of the planted signals does not survive later edits: a change to the production script's output format or to a fixture dataset silently weakens what the nightly eval measures, and the drift is discovered only in the next report-only nightly run — a day late, with model spend wasted, and easily misattributed to model quality. The check is cheap because fixture setup needs no model or API key; it only needs the same fakes the unit tests use.
