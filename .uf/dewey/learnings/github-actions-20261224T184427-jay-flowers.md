---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-24T18:44:27Z
identity: github-actions-20261224T184427-jay-flowers
tier: draft
as_of: "bump-bot@115b7761339f6d46f75fa0c75bf60569c1c8a4bb"
---

In a GitHub Actions regression test that pins workflow wiring, the dependent step's `if:` condition is part of the wiring. Moving a consumer step after a fail-closed producer (Write job summary after Scrub the key, bump-bot PR #215) satisfies the spec scenario only while the consumer keeps `if: always()`, because a failed step skips subsequent steps by default. A test that pins only step order and the env bridge (steps.scrub.outcome read through env) stays green when `if: always()` is dropped from the consumer, while the runtime behavior — the summary saying the results are withheld after a failed scrub — silently disappears. Pin all three properties in the assertion: the step order, the env read, and the consumer step's `if: always()`.
