---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-04T20:27:05Z
identity: github-actions-20261204T202705-jay-flowers
tier: draft
as_of: "bump-bot@31fa9e7151788dbac06683ebc920ceef2fdb7a9c"
---

Composite actions inherit only the runner image, not the caller's CI tooling. bump-bot's ci.yml gets yq from mise-action, but its new review action (and merge-gate.yml's run steps) call bare `yq` on ubuntu-latest while installing only opencode-ai. Any tool beyond the image's default set must be installed (pinned) inside the action itself — otherwise its absence degrades silently into the same output as a genuinely negative result, and a runner-image change breaks the action with no code change to blame.
