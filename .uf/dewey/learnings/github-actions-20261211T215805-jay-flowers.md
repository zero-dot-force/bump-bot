---
tag: github-actions
author: jay-flowers
category: pattern
created_at: 2026-12-11T21:58:05Z
identity: github-actions-20261211T215805-jay-flowers
tier: draft
as_of: "bump-bot@1761c7052847ab2b5e7b1591c3371bc593cee976"
---

Satisfying a missing-tool gap by installing the pinned tool inside the shipped artifact (a composite action's install step) creates a new intentional duplicate: the tool version now lives in the CI tool manifest (mise.toml) AND in the action's install step (release URL + digests). An intent comment claiming "the tested runtime is the shipped runtime" does not keep them aligned — in a Dependabot-managed repository the manifest pin is bumped automatically while the install step ships unchanged, silently falsifying the claim with no failing test. Pair the pin copy with a mechanical version-equality test (parse both files, assert the versions match) in the same PR that introduces the second copy, the same guard-every-intentional-duplicate rule already applied to copied logic lines. Observed reviewing bump-bot PR #67 round 2: gate/action.yml's Install yq step pins v4.53.2 against mise.toml with only a comment (action.yml:59-78) binding them, and no test in the repo references mise.toml.
