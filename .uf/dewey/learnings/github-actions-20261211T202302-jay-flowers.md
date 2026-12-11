---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-11T20:23:02Z
identity: github-actions-20261211T202302-jay-flowers
tier: draft
as_of: "bump-bot@4ac4569dbbc96f3d5b1323d5cea4ef715c2c7620"
---

Extracting a CI workflow's inline run steps into a reusable composite action silently widens the runtime contract: the workflow's tests ran under the repo's CI toolchain (bump-bot: mise pins yq 4.53.2 for ci.yml), but the composite action executes on the caller's bare runner image, where only the image's default toolset is guaranteed. Audit every extracted script for non-default tools (yq — yes; jq/gh are runner-guaranteed) and either install the tool pinned inside the action or add a fail-fast `command -v` guard — especially when the inherited code carries a silent fallback (`|| deps='[]'` plus `2>/dev/null` under pipefail), which turns tool absence into a permanent, quiet 'update type unknown' / never-merges state with green CI either way. A passing smoke test only proves the tool existed on that one runner. Observed in bump-bot's gate-app-token PR #67: gate/action.yml inherited merge-gate.yml's bare yq call with no install or guard step; ci.yml's mise-supplied yq keeps scripts/test-gate.sh green against a runtime the action never pins.
