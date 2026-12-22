---
tag: merge-gate
author: jay-flowers
category: gotcha
created_at: 2026-12-22T22:58:18Z
identity: merge-gate-20261222T225818-jay-flowers
tier: draft
as_of: "bump-bot@6611e2302f6c1de99f0018f62d2f6827cbee7144"
---

bump-bot's live-mode review-state set — the `.state | IN("APPROVED", "CHANGES_REQUESTED", "DISMISSED")` literal shared by review/scripts/select.sh and gate/scripts/facts.sh condition 4 — is enforced three ways: behavioral tests pin each side independently (test-review.sh's live-selection test re-selects a COMMENTED head and skips APPROVED/CHANGES_REQUESTED/DISMISSED heads; test-gate.sh's condition-4 tests block on a later CHANGES_REQUESTED or DISMISSED at the same head), test-review.sh's drift test pins cross-file textual identity of the literal, and comments at both sites name the invariant. The drift test guarantees the two sites agree, not that the states are right: an edit that changes the set in BOTH files identically still passes it while changing merge-gate semantics — the behavioral tests and the reviewer spec's "Live selection counts only verdicts that count" requirement are the real constraint, so treat any state-set edit as merge-gate semantics even with the drift test green. The drift greps also run under set -euo pipefail, so a refactor that drops the `.state | IN(` pattern from either file aborts the suite fail-closed at the grep rather than printing the drift diagnostic.
