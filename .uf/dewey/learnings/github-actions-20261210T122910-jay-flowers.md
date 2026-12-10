---
tag: github-actions
author: jay-flowers
category: pattern
created_at: 2026-12-10T12:29:10Z
identity: github-actions-20261210T122910-jay-flowers
tier: draft
as_of: "bump-bot@d0f25c8f47a181176821b0071967b26ff8adbb51"
---

When every CI workflow already runs the same SHA-pinned jdx/mise-action, pin tool versions in mise.toml instead of per-workflow setup actions: the CI test job, nightly jobs, and local mise users then share one pin, and removing the setup action removes a duplicate pin. bump-bot's eval job carried bun twice (oven-sh/setup-bun@sha with bun-version: 1.4.4); moving the pin to mise.toml's bun = "1.4.4" let both workflows provision bun through the mise step they already ran, before any step needing the tool (PR #41) — while a repo's own stored learning shows the inverse failure mode when a tool is assumed but never provisioned.
