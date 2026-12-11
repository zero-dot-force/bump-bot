---
tag: merge-gate
author: jay-flowers
category: gotcha
created_at: 2026-12-11T21:47:05Z
identity: merge-gate-20261211T214705-jay-flowers
tier: draft
as_of: "bump-bot@5c8ea29dc63918af5ca274680df192ecf42a5b48"
---

A gate that enables auto-merge in the identity of its token should read auto_merge.enabled_by back after enabling and disable on mismatch — and that assertion must be a spec requirement, not a design note. Design artifacts archive with the change; only the delta spec syncs into the capability contract, so a fail-safe described solely in design.md (read-back assertion, mismatch => disable, "the breaker cannot fail open") disappears as an obligation the moment the change lands, and the claim it backs becomes untrue without any test noticing. Requirement capture has to reach the defense mechanisms themselves, not just the rule they defend: capture the assertion as a GIVEN/WHEN/THEN scenario (gate just enabled, read-back shows a different enabler => gate disables and logs loudly) and add the mismatch case to the test task. Observed reviewing zero-dot-force/bump-bot #66 (gate-app-token): design.md's Decisions carry the read-back assertion; the merge-gate delta's requirements and task 2.4's test list do not.
