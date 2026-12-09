---
tag: eval-harness
author: jay-flowers
category: pattern
created_at: 2026-12-09T19:58:06Z
identity: eval-harness-20261209T195806-jay-flowers
tier: draft
as_of: "bump-bot@a73c7e6b8dc6123b9dc5def4b76212eb70820596"
---

A pin-parity CI test binds an eval harness's runtime pin to the production entrypoint it must mirror. bump-bot's scripts/test-review.sh compares .eval/lib/pins.sh's EVAL_OPENCODE_VERSION to review/action.yml's `opencode-version` input default (read with yq), so pin drift between the eval runtime and the production action fails PR CI before the nightly evals ever run; independently, .eval/run.sh refuses at runtime when the installed opencode version differs from the pin. This closes the "evals test what production runs" property mechanically instead of by convention. Reusable wherever an eval suite must exercise the exact runtime version production installs.
