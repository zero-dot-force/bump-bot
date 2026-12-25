---
tag: test-ratchets
author: jay-flowers
category: gotcha
created_at: 2026-12-25T19:46:51Z
identity: test-ratchets-20261225T194651-jay-flowers
tier: draft
as_of: "bump-bot@8d718a1f69c70429cb1b7558818c3e3057bbb0e8"
---

A test gate that combines two failure conditions — signal violations and an exact-count ratchet — must record which condition tripped. In scripts/test-review.sh, gating on `[ -z "$signal_fail" ] && [ "$fixtures" = 8 ]` and writing only $signal_fail to the detail file yields an empty, misattributed failure message when only the count differs, which is the ratchet's primary designed maintenance trigger (adding a fixture). Recording the observed count in the failure detail (e.g., sigfail on count mismatch before the gate, or printf the count alongside the signal failures) keeps the ratchet's failure output self-explanatory.
