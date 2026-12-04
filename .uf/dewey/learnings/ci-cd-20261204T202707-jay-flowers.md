---
tag: ci-cd
author: jay-flowers
category: pattern
created_at: 2026-12-04T20:27:07Z
identity: ci-cd-20261204T202707-jay-flowers
tier: draft
as_of: "bump-bot@31fa9e7151788dbac06683ebc920ceef2fdb7a9c"
---

Validate composite-action inputs at orchestration entry, not at the step that consumes them. bump-bot's reviewer accepted any `mode` value at entry, checked it only in the posting script, and burned a paid model run per PR (up to two, with the in-session retry) before failing. Fail-fast validation next to the existing `: "${MODE:?}"` costs one line and turns minutes of model spend into a one-second error.
