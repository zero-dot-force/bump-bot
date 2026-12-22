---
tag: eval-infrastructure
author: jay-flowers
category: pattern
created_at: 2026-12-22T22:47:58Z
identity: eval-infrastructure-20261222T224758-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

Bind an eval harness's per-fixture time budget to the production default by extracting the value from the production entrypoint at test time, so parity self-maintains. bump-bot issue #36's regression test (scripts/test-review.sh) awk-extracts the composite action's `timeout-seconds` input default from review/action.yml and greps every fixture task.yaml for `timeout_seconds: <that value>`, failing the suite when either side drifts — the same bind-to-production pattern as the repo's opencode pin-parity test (which compares pins.sh's EVAL_OPENCODE_VERSION to action.yml via yq). When a fixture knob must mirror a production number, derive the expected value from the production file inside the test instead of hardcoding it; a hardcoded copy would need a second edit on every production change and silently rot.
