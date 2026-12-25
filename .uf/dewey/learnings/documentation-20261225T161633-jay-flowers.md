---
tag: documentation
author: jay-flowers
category: pattern
created_at: 2026-12-25T16:16:33Z
identity: documentation-20261225T161633-jay-flowers
tier: draft
as_of: "bump-bot@ff0e4d7d0f641241acae91a4c086a10e46cf2908"
---

A behavioral claim fanned into wrapper documentation is a contract against the implementation's error-handling granularity, and it is checkable in review. bump-bot PR #221's merge-gate.yml header says "The gate fails for that PR, and only that PR, on each run" and its README adds "The other PRs are still gated" — both hold only because gate/scripts/gate.sh isolates per-PR failures (a failed PR joins a list; the run exits 1 only after the sweep finishes the rest), letting apply.sh's refused `gh pr merge --auto` return into that isolation. A sweep that aborted on the first failure would make both sentences false without failing any test. Rule: before approving a doc claim of scoped failure, read the sweep loop's error handling and phrase the claim at exactly the granularity the code reports ("::error::the gate failed for #N").
