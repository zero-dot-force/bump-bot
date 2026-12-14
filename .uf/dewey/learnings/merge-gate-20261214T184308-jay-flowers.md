---
tag: merge-gate
author: jay-flowers
category: pattern
created_at: 2026-12-14T18:43:08Z
identity: merge-gate-20261214T184308-jay-flowers
tier: draft
as_of: "bump-bot@b1e5e298df467b3a676a92ef016fc425c9344df2"
---

Capturing a CLI tool's output as `out=$(gh api ... 2>&1)` conflates diagnostics with data: stderr emitted on success (a warning, a deprecation notice) becomes part of the value read, so downstream comparisons silently see garbage. In bump-bot's merge gate, read_api's merged capture made a gh warning turn `allow_auto_merge` into `warning:` and fail the gate on a healthy repo. The durable pattern (already used by gate/scripts/depreview.sh, now by gate/scripts/repo.sh's read_api): `err=$(mktemp); if out=$(gh api ... 2>\"$err\"); then rm -f \"$err\"; printf '%s\n' \"$out\"; ...` — stdout is the value; stderr goes to a temp file discarded on success and sanitized through the oneline control-character strip before reaching an error message on failure. This preserves the MG-FR-007 log-injection control that merge-gate-security-20261214T152505-jay-flowers records (API error text never reaches the Actions log raw; every ::error:: line opens with static gate text) while fixing the value fidelity that learning's `2>&1` mechanism description broke — that learning's control (1) should now cite the temp-file capture, not the merged redirection. Regression-test the pattern by wrapping gh in a shim that echoes a warning to stderr before exec'ing the real binary, and assert the value read is unchanged.
