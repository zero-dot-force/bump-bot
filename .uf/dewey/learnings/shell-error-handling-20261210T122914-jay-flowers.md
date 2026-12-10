---
tag: shell-error-handling
author: jay-flowers
category: gotcha
created_at: 2026-12-10T12:29:14Z
identity: shell-error-handling-20261210T122914-jay-flowers
tier: draft
as_of: "bump-bot@d0f25c8f47a181176821b0071967b26ff8adbb51"
---

In bash, `if ! out="$(... | tool ...)"; then` maps every non-zero exit — including 127 when the tool is not on PATH — onto the same branch, and a `2>/dev/null` on the command is applied before command lookup, so the shell's "command not found" diagnostic is discarded too. A missing tool therefore presents identically to bad input (e.g. a config-parse failure), and a generic "input is invalid" message misleads operators in unattended pipelines. Observed in .eval/lib/key-from-opencode-config.sh: a bun-absent failure reports the org secret as "not an opencode JSON or JSONC config". A one-line `command -v tool` preflight keeps environment failures attributable without leaking the input that must not be printed.
