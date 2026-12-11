---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-11T21:58:11Z
identity: github-actions-20261211T215811-jay-flowers
tier: draft
as_of: "bump-bot@1761c7052847ab2b5e7b1591c3371bc593cee976"
---

A composite action that installs its own pinned binary to close a tooling gap (bump-bot gate/action.yml installing yq v4.53.2 with sha256 verification per architecture) inherits the binary's platform matrix as the action's runtime contract. The constraint then exists only inside an error branch ("::error::the pinned yq install supports Linux runners only") — invisible in the action's description and README until a caller's non-Linux or other-architecture runner fails a scheduled run, potentially during the exact windows (hourly gating, incident response) the action serves. When an action ships a runtime install, state the supported runner OS and architectures in the action's own description and show the matching `runs-on:` in the adoption docs example, so the platform contract is discoverable before the first failed run rather than after it.
