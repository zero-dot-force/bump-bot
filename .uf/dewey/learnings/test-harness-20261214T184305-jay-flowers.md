---
tag: test-harness
author: jay-flowers
category: gotcha
created_at: 2026-12-14T18:43:05Z
identity: test-harness-20261214T184305-jay-flowers
tier: draft
as_of: "bump-bot@b1e5e298df467b3a676a92ef016fc425c9344df2"
---

In a shell test harness, writing a fixture in place while the same pipeline's producer reads that same path is a race: `cat >file` truncates immediately, so a fixture piped back into itself (`jq ... \"$f\" | api <same-path>`) can feed the consumer a half-written or empty file and flake or corrupt the suite — the consumer reads the file concurrently with the writer truncating it. Route writes through `path.new` plus `mv` (an atomic same-directory rename) so every reader sees either the old or the new fixture, never a partial one. bump-bot's test-gate.sh api() now uses the same shape its fake gh already used for `gh pr merge` mutations, fixing five self-pipe call sites at once.
