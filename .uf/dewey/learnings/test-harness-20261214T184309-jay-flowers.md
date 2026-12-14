---
tag: test-harness
author: jay-flowers
category: gotcha
created_at: 2026-12-14T18:43:09Z
identity: test-harness-20261214T184309-jay-flowers
tier: draft
as_of: "bump-bot@b1e5e298df467b3a676a92ef016fc425c9344df2"
---

A shell test helper that writes a fixture with `cat >\"$f\"` corrupts the fixture when the new content is produced by reading the same file in the same pipeline (`jq ... \"$f\" | api ...`): cat truncates $f while jq may still be reading it. Write to a sibling temp file and rename atomically — `cat >\"$f.new\" && mv \"$f.new\" \"$f\"` — the same idiom the fake-gh stub in scripts/test-gate.sh already uses for its PR-7 fixture updates, so the harness helper and the stub now share one shape. The `.new` file is never read by the stub (it resolves exact `.json` paths), so a leftover on a failed write is inert and swept by the harness's `trap 'rm -rf \"$t\"' EXIT`.
