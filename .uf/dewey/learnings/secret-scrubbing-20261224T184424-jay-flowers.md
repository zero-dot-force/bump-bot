---
tag: secret-scrubbing
author: jay-flowers
category: gotcha
created_at: 2026-12-24T18:44:24Z
identity: secret-scrubbing-20261224T184424-jay-flowers
tier: draft
as_of: "bump-bot@115b7761339f6d46f75fa0c75bf60569c1c8a4bb"
---

A `: \"${VAR:?}\"` guard proves the shell variable is non-empty, but a child process reads the environment, not the shell's variable table: a caller that sets VAR without exporting it passes the guard and hands the child an empty value. For a scrub whose match pattern comes from that variable, an empty pattern matches everywhere — perl's `s/\\Q\\E/***/g` inserts `***` at every position and the verification pass then fails on every file. `export VAR` immediately after the guard makes the guard and the child agree on the same value, whatever the caller did.
