---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-04T20:26:57Z
identity: github-actions-20261204T202657-jay-flowers
tier: draft
as_of: "bump-bot@31fa9e7151788dbac06683ebc920ceef2fdb7a9c"
---

A composite action's scripts can pass their entire test suite while assuming runner tools the action never installs: the tests fake the boundaries (gh, git, curl, go) and CI runs after mise-action, so mise-provided tools (yq, go) mask the gap, and `cmd | jq ... || fallback` patterns turn a missing binary into a data-shaped result (empty metadata, MISSING package) with no warning. When shipping a composite action, either provision its toolchain inside the action or assert tool presence loudly (command -v + ::warning::) — and test the action's entry environment, not only its scripts against fakes.
