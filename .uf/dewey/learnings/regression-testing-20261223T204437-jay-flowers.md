---
tag: regression-testing
author: jay-flowers
category: pattern
created_at: 2026-12-23T20:44:37Z
identity: regression-testing-20261223T204437-jay-flowers
tier: draft
as_of: "bump-bot@5e001cea323a3bde6297b7e4ab3a464a7e20a5fd"
---

A preflight that must tell 'missing from PATH' apart from 'on PATH but cannot run' needs a second fixture in the same PATH-restriction harness: a `#!/bin/sh` stub that exits 1, named for the tool, placed in a PATH-only temp dir beside symlinked copies of the sibling tools. The stub passes `command -v` (found, executable) but fails the `--version` probe, so one harness covers absence and brokenness for every tool in the loop. Keep the two-halves assertion in both checks — grep the diagnosis message AND assert the planted key never appears in the output — so executing the broken binary during the probe cannot quietly regress the no-echo contract. bump-bot's four checks (missing/broken for bun and jq, scripts/test-review.sh guarding .eval/lib/key-from-opencode-config.sh) all fail on the pre-probe mirror, which is what makes them regression tests rather than tautologies.
