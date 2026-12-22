---
tag: github-actions
author: jay-flowers
category: pattern
created_at: 2026-12-22T22:47:55Z
identity: github-actions-20261222T224755-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

When a GitHub Actions step input (e.g. an actions/cache path) must stay single-sourced in a sourced shell pins file, publish the pins to the step env context from one early step — `set -a; . pins.sh; set +a; env | grep '^PREFIX_[A-Z_]*=' >> "$GITHUB_ENV"` — and consume them in later steps as `${{ env.VAR }}`. The grep bridge picks up every new pin automatically, so the workflow never re-encodes values that the pins file owns. Two cautions: `${{ env.MISSING }}` expands to an empty string instead of erroring, so a broken bridge degrades silently in report-only workflows, and the consuming step should carry a comment naming the producing step — with the pin-parity test asserting the bridge line, not just the consuming line. Worked example: bump-bot's eval.yml cache path `path: ${{ env.EVAL_DRIVER_DIR }}`, fed by its "Load pins" step sourcing .eval/lib/pins.sh.
