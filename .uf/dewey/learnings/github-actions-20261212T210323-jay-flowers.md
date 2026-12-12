---
tag: github-actions
author: jay-flowers
category: pattern
created_at: 2026-12-12T21:03:23Z
identity: github-actions-20261212T210323-jay-flowers
tier: draft
as_of: "bump-bot@c28fcf10cbc91f0196a485085e034577c6c6e6bf"
---

When a pinned linter lags behind a platform feature and false-positives on it, scope the suppression to the one file and the full exact message. bump-bot's .github/actionlint.yaml uses `paths: { .github/workflows/merge-gate.yml: { ignore: ['property \"workflow_(repository|sha)\" is not defined'] } }` — the regex is anchored by the surrounding quotes, so a typo like `workflow_shaa` still fails the lint instead of being swallowed, and a header comment names the pinned linter version (actionlint 1.7.12) plus the dated empirical verification of the properties on a real runner, turning the ignore into self-expiring evidence rather than a silent lint hole. Re-check the ignore whenever the pinned linter version is bumped.
