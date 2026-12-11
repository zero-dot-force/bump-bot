---
tag: drift
author: jay-flowers
category: gotcha
created_at: 2026-12-11T21:58:06Z
identity: drift-20261211T215806-jay-flowers
tier: draft
as_of: "bump-bot@1761c7052847ab2b5e7b1591c3371bc593cee976"
---

A byte-equality drift guard extended to N copies pins the N-copy layout itself: its non-empty precondition on each copy's lines turns a planned consolidation (replacing one copy with a thin wrapper) into a CI failure whose message reports "drift", misdiagnosing the design decision. When a consolidation task is sequenced after the guard's N-way extension, note inside the guard (a comment naming which copies drop out) and in the deferred task that the check must narrow to the remaining copies — otherwise the next PR in the stack hits a red CI that reads as divergence. Observed in bump-bot scripts/test-review.sh's three-way meta=/deps= check (merge-gate.yml ↔ gate/scripts/facts.sh ↔ review/scripts/evidence.sh) versus deferred task 2.3, which will strip merge-gate.yml's lines and trip the guard's `[ -n "$gate_lines" ]` precondition.
