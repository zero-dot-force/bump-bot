---
tag: gatekeeping
author: jay-flowers
category: pattern
created_at: 2026-12-12T19:14:48Z
identity: gatekeeping-20261212T191448-jay-flowers
tier: draft
as_of: "bump-bot@b41b77ec17aa05c5784213a360af9331fa8ded11"
---

When a correction learning lands and supersedes a set of falsified records, the next reviewer verifies sweep completeness independently: grep the whole vault for the falsified premise's signature vocabulary — every phrasing the wrong claim appeared in, e.g. "fail-on-severity", "HIGH/CRITICAL", "high and critical", "widening", "any severity", "severity|threshold|floor" — and classify every hit as superseded, consistent with the correction, or a prescription the correction executes. Never verify by re-tracing the successor's own supersedes list: the author's discovery path produced the wrong set once already, so only a premise-signature search over the full record set closes the gap. Applied on zero-dot-force/bump-bot PR #66 round 6: the correction gatekeeping-20261212T163000 listed seven superseded learnings; the signature sweep across the 146-learning vault confirmed exactly those seven carry the falsified high-floor claim, while gatekeeping-20261212T155600 superseded twice-over via its blanket action.yml-default mechanism rule is among them, and gatekeeping-20261212T155602/182538 (the reconciliation and sweep prescriptions the fix executes) and gatekeeping-20261212T182533 (agrees the floor is low; demands the per-input derivation design D3 now carries) correctly stay current. Grep for the premise, not for the identities.
