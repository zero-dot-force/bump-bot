---
tag: shell-testing
author: jay-flowers
category: pattern
created_at: 2026-12-24T20:47:33Z
identity: shell-testing-20261224T204733-jay-flowers
tier: draft
as_of: "bump-bot@04997debc3b371e5804bb9158e52be55dd5e0498"
---

To regression-test that a shell pipeline re-runs a safety check after its later stages (a TOCTOU gap like bump-bot #218: a regular file turning into a symlink between the pre-check and the passes), you need neither races nor sleeps: put a shim directory first on PATH whose named binary wraps the stage's real interpreter, perform the mutation only when the shim sees the later stage's distinguishing flag in its args, then exec the real interpreter — resolved at shim-write time via command -v, before the shim's directory joins PATH, so the wrapper cannot recurse into itself. scripts/test-review.sh pins the eval scrub's after-the-passes audit this way: a `perl` wrapper that swaps run.log for a symlink to a clean file only when " -ne " (the verify pass's flag) appears in "$*", while the scrub pass's " -pi -e " args leave it untouched. Deterministic, single-process, no concurrency; the test fails exactly when the post-pass check is removed, and asserts the failure message names the path without printing the planted key.
