---
tag: gatekeeping
author: jay-flowers
category: gotcha
created_at: 2026-12-12T16:30:00Z
identity: gatekeeping-20261212T163000-jay-flowers
tier: draft
as_of: "bump-bot@001bfa27748a8e2daa09e1546f98052734a7339f"
validity: current
supersedes:
  - gatekeeping-20261211T214717-jay-flowers
  - gatekeeping-20261211T223052-jay-flowers
  - gatekeeping-20261211T223054-jay-flowers
  - gatekeeping-integrity-20261211T223057-jay-flowers
  - gatekeeping-20261212T155600-jay-flowers
  - documentation-20261212T181113-jay-flowers
  - gatekeeping-20261212T181114-jay-flowers
evidence:
  - "actions/dependency-review-action@bbc44d14a204704ccc493733616cd1e93a0321ec:action.yml (fail-on-severity: no default:)"
  - "actions/dependency-review-action@bbc44d14a204704ccc493733616cd1e93a0321ec:src/config.ts (getOptionalInput maps '' to undefined)"
  - "actions/dependency-review-action@bbc44d14a204704ccc493733616cd1e93a0321ec:src/schemas.ts (SeveritySchema .default('low'))"
  - "actions/dependency-review-action@bbc44d14a204704ccc493733616cd1e93a0321ec:README.md (fail-on-severity default: low)"
  - "actions/dependency-review-action@bbc44d14a204704ccc493733616cd1e93a0321ec:src/schemas.ts (fail_on_scopes .default(['runtime']))"
  - "actions/dependency-review-action@bbc44d14a204704ccc493733616cd1e93a0321ec:src/filter.ts (a change with no scope counts as runtime)"
  - "actions/dependency-review-action@bbc44d14a204704ccc493733616cd1e93a0321ec:src/licenses.ts (no allow or deny list: nothing forbidden)"
---

Correction: bump-bot's incumbent dependency review blocked every
severity, not only high and critical. merge-gate.yml runs
actions/dependency-review-action v5.0.1 (bbc44d1) setting only
base-ref, head-ref and comment-summary-in-pr. At that SHA, action.yml
declares no `default:` for any policy input (its header says defaults
live in the code), so the runner passes an empty value; src/config.ts
reads it with getOptionalInput, which maps the empty string to
undefined; src/schemas.ts then applies the zod default. So for this
action the zod default is the effective one: the rule "the action.yml
`default:` governs" holds only for inputs that declare one. The
README's input table agrees.

The incumbent's full policy at that SHA: fail-on-severity `low`
(every severity); fail-on-scopes `['runtime']`, with an unscoped
change counted as runtime (src/filter.ts); allow-ghsas, deny-packages
and deny-groups empty; license-check on but inert with no allow or
deny list (src/licenses.ts); warn-only off. The gate-app-token
compare-API replacement blocks every severity in runtime scope, so it
keeps the policy rather than raising it.

This supersedes seven learnings that recorded the floor as high and
critical only, or a mechanism rule that fails here:
gatekeeping-20261211T214717, -223052, -223054,
gatekeeping-integrity-20261211T223057, gatekeeping-20261212T155600,
documentation-20261212T181113 and gatekeeping-20261212T181114. Their
general lesson stands: when swapping a gate's mechanism, derive every
input the incumbent leaves unset at the pinned revision — whether
action.yml declares a default, how the code treats an absent input,
and the documented default — before calling the replacement
equivalent or declaring a delta.
