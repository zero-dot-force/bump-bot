---
tag: test-harness
author: jay-flowers
category: pattern
created_at: 2026-12-22T22:47:57Z
identity: test-harness-20261222T224757-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

To single-source a shell helper between a sourced library and the fake binaries it generates, define the function once in the library and embed it into each generated script's preamble with `declare -f funcname`: `{ echo '#!/usr/bin/env bash'; declare -f func; cat <<'EOF' ...body... EOF; } >"$out"`. Writers and generated readers then share one definition with no drift, and the generated script stays self-contained. `declare -f` on an undefined function prints nothing and exits 1, so under `set -e` a forgotten definition fails fast at generation time instead of producing a fake that breaks at run time. Worked example: bump-bot's scripts/fakes.sh `fake_api_path`, embedded into both generated fake `gh` binaries (install_fakes and scripts/test-gate.sh) and reused by the eval fixture writer and both test harness `api()` helpers.
