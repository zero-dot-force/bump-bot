---
tag: review-dispatch
author: jay-flowers
category: gotcha
created_at: 2026-12-23T19:27:08Z
identity: review-dispatch-20261223T192708-jay-flowers
tier: draft
as_of: "bump-bot@1b129f691e974ce4f79bd395d2beda73e256a16d"
---

In dispatched PR reviews of bump-bot, the reviewer session's working tree can sit on the PR base (main), not the head: file reads of changed files return pre-change content — the e967182 helper without the bun/jq preflight, and no openspec/changes/eval-key-helper-sync/ directory — even though the head carries the fix. Treat working-tree reads as base-state evidence only; the diff, the CI results at the head SHA, and prior-round verification records are the authoritative head evidence. A "the fix is missing" finding drawn from a working-tree read of a changed file is a false CRITICAL waiting to happen: corroborate absence against the diff's index blob hashes and against green CI runs of tests that demonstrably fail on the base copy before reporting it.
