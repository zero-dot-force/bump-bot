---
tag: merge-gate
author: jay-flowers
category: gotcha
created_at: 2026-12-12T20:05:44Z
identity: merge-gate-20261212T200544-jay-flowers
tier: draft
as_of: "bump-bot@19801fb93afa4e873b627ce2ab15fb18b7b3742d"
---

When logic is ported from a workflow's inline run block into a standalone script while the workflow stays live, a line-for-line drift guard comparing the old and new copies protects the transition — but it fails at the moment of switchover: the old-copy lookup comes back empty and the guard reports "drift" for what is actually the planned removal. Record the guard's own update — dropping the old-copy arm of the comparison — in the switchover task itself, so the retirement PR adjusts the guard by intent instead of debugging a misleading drift failure. Seen in bump-bot's gate-app-token change: scripts/test-review.sh compares Dependabot metadata-parse lines across review/scripts/evidence.sh, gate/scripts/facts.sh, and .github/workflows/merge-gate.yml, and task 2.3 (which turns merge-gate.yml into a delegating wrapper) had no line item for updating the guard.
