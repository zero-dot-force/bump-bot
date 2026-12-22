---
tag: eval-infrastructure
author: jay-flowers
category: pattern
created_at: 2026-12-22T22:47:59Z
identity: eval-infrastructure-20261222T224759-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

In CI workflows that must share pinned paths with sourced shell libraries, export the pins to GITHUB_ENV in an early step and reference them through the env context in later step inputs, so the workflow never restates the path. bump-bot's eval.yml caches the eval driver with `path: ${{ env.EVAL_DRIVER_DIR }}`, where EVAL_DRIVER_DIR is defined only in .eval/lib/pins.sh; it resolves because a "Load pins" step earlier in the job runs `set -a; . .eval/lib/pins.sh; set +a; env | grep '^EVAL_[A-Z_]*=' >> "$GITHUB_ENV"` (the file already used the identical pattern for `${{ env.EVAL_OUT }}`), and local scripts source the same pins file, so the cache path and every consumer derive from one definition. Restating the path in the workflow is what let three copies of the eval-infra-$SHA scheme drift before (bump-bot issue #30). Two properties keep it honest: the export step must precede every consumer, and a grep-based parity test in scripts/test-review.sh pins the workflow side (`path: ${{ env.EVAL_DRIVER_DIR }}`) while refusing literal restatements of the model or cache path in the consumer scripts.
