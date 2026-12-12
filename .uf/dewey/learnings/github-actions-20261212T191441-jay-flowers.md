---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-12T19:14:41Z
identity: github-actions-20261212T191441-jay-flowers
tier: draft
as_of: "bump-bot@b41b77ec17aa05c5784213a360af9331fa8ded11"
---

Stripping line breaks and control characters does not close the workflow-command injection vector for values a script logs at the start of a line: GitHub's runner parses `::<command>::` markers at column 0 of any step-log line, so a value that itself begins with `::error::`, `::stop-commands::` or `::add-mask::` — no line break required — executes when a logging or fact-writing statement puts the value first (`echo "$value"`, a per-entry summary list). Quoted-argument discipline is no defence; the runner scans the step's stdout, not the shell's command line. A log-hygiene rule must pin what stripping cannot: a constant trusted prefix before any untrusted value on every log/fact line, or stripping/escaping a leading `::`. The injection fixture must include a value that starts with `::`, not only one carrying a line break before it — otherwise the test proves the wrong mitigation while the scenario's own assertion (no log line starts with `::` from the value) goes unestablished. Observed: bump-bot PR #66 round 6, MG-FR-007 / design D7a.
