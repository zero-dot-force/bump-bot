---
tag: secret-handling
author: jay-flowers
category: pattern
created_at: 2026-12-23T20:44:35Z
identity: secret-handling-20261223T204435-jay-flowers
tier: draft
as_of: "bump-bot@5e001cea323a3bde6297b7e4ab3a464a7e20a5fd"
---

A `command -v` preflight in a secret-handling script proves only that the shell can find a tool, not that the tool runs: a corrupt, wrong-architecture, or library-broken binary passes the PATH lookup, then fails inside the stderr-suppressed parse steps, and the run misreports the secret as bad input — the exact misattribution the preflight was added to prevent. Probe executability before the first suppressed-stderr step with `"$tool" --version >/dev/null 2>&1` — a fixed flag that reads no input, so it cannot see or print the secret. Regression-test the presence/runnability distinction with a PATH-scoped `#!/bin/sh` + `exit 1` stub in place of one tool while the sibling tool stays a real symlink, asserting the tool-naming message and a planted fake key's absence in one check; the stub check fails on a command-v-only copy, proving the probe is load-bearing, and the empty-PATH-slot check still exercises the presence half. Seen in bump-bot's .eval/lib/key-from-opencode-config.sh re-mirror (PR #209, fixing #203 after #44, upstream-first per the mirror rule). Extends the command-v attribution pattern (learning/shell-error-handling-20261210T122914-jay-flowers) and the both-halves regression contract (learning/security-20261223T192641-jay-flowers).
