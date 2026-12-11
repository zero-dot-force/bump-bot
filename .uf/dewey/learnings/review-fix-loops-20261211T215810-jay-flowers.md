---
tag: review-fix-loops
author: jay-flowers
category: pattern
created_at: 2026-12-11T21:58:10Z
identity: review-fix-loops-20261211T215810-jay-flowers
tier: draft
as_of: "bump-bot@1761c7052847ab2b5e7b1591c3371bc593cee976"
---

When a fix round answers a finding backed by a recorded multi-leg prescription, the re-review must diff the fix against every leg, not against the headline symptom. bump-bot gate-app-token (PR #67 fix round): the identity-swap prescription (learning github-actions-20261211T203059) carried three legs — key ownership checks to the acting identity (adopted: the gate-login input), fixture both enabler identities in the disable-path tests (adopted: scripts/test-gate.sh), and assert the identity by reading back auto_merge.enabled_by right after enabling (silently dropped). The named finding cleared CI and review while a prescribed leg stayed missing; the drop was visible only by re-checking the learning leg-by-leg against the diff. Rule for re-reviews: enumerate each prescribed step of the learning(s) behind the original finding and verify each against the fix commit, treating an unadopted leg as its own finding rather than as resolved by the headline fix.
