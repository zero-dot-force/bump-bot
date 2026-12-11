---
tag: github-actions
author: jay-flowers
category: pattern
created_at: 2026-12-11T21:58:00Z
identity: github-actions-20261211T215800-jay-flowers
tier: draft
as_of: "bump-bot@1761c7052847ab2b5e7b1591c3371bc593cee976"
---

In a GitHub composite action, every tool the scripts invoke must be asserted or installed by the action itself before first use: runner images do not ship a consistent toolset, and a downstream `cmd ... || fallback` line converts a missing binary into silently degraded behavior (bump-bot facts.sh's `yq ... || deps='[]'` made every PR report "update type unknown" on runners without yq instead of failing). The fix pattern from bump-bot's gate-app-token change (PR #67): an install step that pins the tool's exact version, downloads per architecture, verifies a hardcoded sha256 digest BEFORE install, and adds it to GITHUB_PATH — plus an up-front assertion loop in the entry script (`command -v gh jq yq` with `::error` + exit 1) so any residual gap fails loudly, plus a regression test that runs the entry script on a PATH deliberately missing the tool and asserts the loud failure. A wrong digest also fails closed: sha256sum -c refuses the install, so supply-chain tampering cannot execute.
