---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-11T20:54:08Z
identity: github-actions-20261211T205408-jay-flowers
tier: draft
as_of: "bump-bot@73df660c52febc55627155715395086dc7f6e4cc"
---

When fixing an unprovisioned-tool defect in a composite action whose parsing lines are drift-locked, put the tool-absence guard in the entry script's validation loop, not in the locked lines. bump-bot's scripts/test-review.sh asserts byte-equality of the meta=/deps= parsing lines across merge-gate.yml, gate/scripts/facts.sh, and review/scripts/evidence.sh; a `command -v yq || { echo "::error::..."; exit 1; }` probe at gate.sh's existing input-validation loop converts the silent `|| deps='[]'` degradation into an attributable failure without touching the three files the lock spans, and the existing fallback stays correct for genuinely malformed input, which the probe separates by construction. Regression-test the absence path with the harness's PATH control — run the entry script under a PATH pruned of the tool (CI's mise shims supply it for every other case) and assert the loud failure — because a green PR CI that provisions the tool through mise can never see the stock-runner gap the way a caller will.
