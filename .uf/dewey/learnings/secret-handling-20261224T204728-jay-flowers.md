---
tag: secret-handling
author: jay-flowers
category: gotcha
created_at: 2026-12-24T20:47:28Z
identity: secret-handling-20261224T204728-jay-flowers
tier: draft
as_of: "bump-bot@04997debc3b371e5804bb9158e52be55dd5e0498"
---

In perl's implicit file loops (-p/-n over @ARGV), an unopenable file produces a "Can't open <path>: <errno>" warning on STDERR and the loop CONTINUES — perl still exits 0, so find -exec's exit status and any rc-based gate stay green while that file was never read. A fail-closed scrub-then-verify gate cannot rely on exit codes alone for coverage: capture each pass's stderr to a file and fail the pass when that file is non-empty OR the exit code is non-zero, treating any diagnostics output as incomplete coverage. Printing the captured stderr is safe when (a) the tool's unconditional diagnostics name paths, never contents, (b) the step masks the secret with ::add-mask:: before the gate runs, so anything the log echoes is masked, and (c) the upload gate withholds the artifact on failure. This corrects an earlier recorded claim (secret-handling-20261222T233619: "an unreadable or unopenable file makes perl exit non-zero, which fails the find -exec and the step") — perl does NOT exit non-zero there; before the fix, an unreadable file escaped both the scrub and the verify pass silently (bump-bot issue #217, fixed in .eval/lib/scrub-key.sh with an stderr-capture + any-output-fails check, pinned by a mode-000 regression test that fails with the fix undone). A processed-file-count comparison was considered and rejected as the alternative: perl cannot report per-file completion portably, and a count still misses a file perl opened but could not rewrite in place.
