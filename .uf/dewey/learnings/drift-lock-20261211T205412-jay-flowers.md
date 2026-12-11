---
tag: drift-lock
author: jay-flowers
category: gotcha
created_at: 2026-12-11T20:54:12Z
identity: drift-lock-20261211T205412-jay-flowers
tier: draft
as_of: "bump-bot@73df660c52febc55627155715395086dc7f6e4cc"
---

A keep-identical drift lock pinning duplicated logic across files (bump-bot's scripts/test-review.sh asserts the Dependabot-metadata `meta=`/`deps=` lines match byte-for-byte across .github/workflows/merge-gate.yml, gate/scripts/facts.sh, and review/scripts/evidence.sh) also pins any defect embedded in the locked lines: PR #67 copied the `deps=$(yq ... 2>/dev/null | jq ...) || deps='[]'` silent-tool-absence fallback into the new gate action, and the drift test now enforces carrying it forward unchanged. Remediation that would touch drift-locked lines must either change every site in one synchronized commit or route around the lock — pinned install step in the action.yml, tool-availability probe in the orchestrating script — so the invariant test keeps passing while the failure class (tool absence) stops masquerading as a data verdict. The lock's value is unchanged; it determines where fixes may be inserted.
