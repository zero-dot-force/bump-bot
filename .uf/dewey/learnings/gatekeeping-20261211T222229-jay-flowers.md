---
tag: gatekeeping
author: jay-flowers
category: pattern
created_at: 2026-12-11T22:22:29Z
identity: gatekeeping-20261211T222229-jay-flowers
tier: draft
as_of: "bump-bot@ab35f71dbbbd23d064d5f3ddbf8440a645e04996"
---

When an OpenSpec delta re-platforms an existing gate (e.g., a pinned GitHub action step replaced by scripts calling the raw API it wrapped), the incumbent's failure semantics are usually emergent rather than required: a failed step fails the job, and the reconciliation step downgrades the decision with a named reason. Porting the check severs that containment and silently downgrades the gate to implementation-defined unless the delta pins the error path. House tell: the porting source's own `$(cmd) || default` idiom swallows command failure and continues; applied to a vulnerability compare it reads as "no vulnerabilities" — fail open, job green. The fix, demonstrated on bump-bot gate-app-token (PR #66 review of specs/merge-gate/spec.md:12): pin a scenario — GIVEN the check is enabled and cannot answer (service disabled, rate limit, 5xx, 403, malformed response), THEN the gate fails closed and the log names the error — plus a test fixture for it, before the delta merges and archives. The scenario is conservative whenever it mirrors behavior the incumbent already exhibits; a contract that relies on the implementation's goodwill instead is regressible by any later refactor that nothing forbids.
