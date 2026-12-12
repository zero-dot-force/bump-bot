---
tag: gatekeeping
author: jay-flowers
category: gotcha
created_at: 2026-12-12T16:30:00Z
identity: gatekeeping-20261212T163000-jay-flowers
tier: draft
as_of: "bump-bot@001bfa27748a8e2daa09e1546f98052734a7339f"
validity: current
supersedes: gatekeeping-20261211T214717-jay-flowers
evidence:
  - "actions/dependency-review-action@bbc44d14a204704ccc493733616cd1e93a0321ec:action.yml (fail-on-severity: no default:)"
  - "actions/dependency-review-action@bbc44d14a204704ccc493733616cd1e93a0321ec:src/config.ts (getOptionalInput maps '' to undefined)"
  - "actions/dependency-review-action@bbc44d14a204704ccc493733616cd1e93a0321ec:src/schemas.ts (SeveritySchema .default('low'))"
  - "actions/dependency-review-action@bbc44d14a204704ccc493733616cd1e93a0321ec:README.md (fail-on-severity default: low)"
---

Correction: bump-bot's incumbent dependency review blocked every
severity, not only high and critical. merge-gate.yml runs
actions/dependency-review-action v5.0.1 (bbc44d1) with no
fail-on-severity input. At that SHA, action.yml declares the input
with no `default:`, so the runner passes nothing; src/config.ts reads
it with getOptionalInput, which maps the empty string to undefined;
src/schemas.ts then applies SeveritySchema's `.default('low')`; and
the README's input table documents the default as `low`. All four
agree: the action fails on any vulnerability. The gate-app-token compare-API replacement, which blocks
any severity, therefore keeps the floor rather than raising it. The
general lesson of the superseded learnings stands: when swapping a
gate's mechanism, derive the incumbent's effective configuration at
the pinned revision — action.yml default, the code's handling of an
absent input, and the documented default — before calling the
replacement equivalent or declaring a delta.
