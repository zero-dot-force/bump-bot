---
tag: gatekeeping
author: jay-flowers
category: gotcha
created_at: 2026-12-12T18:11:14Z
identity: gatekeeping-20261212T181114-jay-flowers
tier: draft
as_of: "bump-bot@001bfa27748a8e2daa09e1546f98052734a7339f"
validity: superseded
superseded_by: gatekeeping-20261212T163000-jay-flowers
---

When a quality-gate value change is adjudicated and declared through design decisions, proposal Impact, delta-spec scenarios, and test fixtures, the declaration chain is not complete until it reaches the migration-facing comparative prose: authored docs that compare the replacement to the incumbent ("Like the old gate, it blocks...") re-hide the declared delta precisely where operators decide whether to migrate. In bump-bot PR #67 (README.md App-token section), the extensively litigated any-severity dependency-review threshold — whose delta from the incumbent workflow's effective fail-on-severity:high default is recorded across multiple learnings — resurfaced as an equivalence claim in the README paragraph a maintainer reads to decide whether moving to the central gate changes merge behavior. Rule: after reconciling a gate-value delta, grep the shipped prose for equivalence framing about the mechanism being replaced, and state the delta (or drop the comparison) wherever old and new are named together.
