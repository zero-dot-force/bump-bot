---
tag: secret-scrubbing
author: jay-flowers
category: gotcha
created_at: 2026-12-24T18:44:32Z
identity: secret-scrubbing-20261224T184432-jay-flowers
tier: draft
as_of: "bump-bot@115b7761339f6d46f75fa0c75bf60569c1c8a4bb"
---

In bash, the guard `: \"${VAR:?msg}\"` proves the variable exists in the shell's variable table, not that child processes will see it: perl and other tools read `$ENV{VAR}`, which stays empty for a caller that sets VAR without exporting it (e.g. a script that gets sourced). An empty pattern in a scrub pass then matches everywhere (perl's empty regex inserts the replacement at every position, mangling the files) while an index()-based verify pass flags every record — the pipeline still fails closed, but on destroyed local files and for a reason the guard claimed to have excluded. Fix: `export VAR` immediately after the guard, so the guard's proof covers the environment children actually read. Pinned in bump-bot .eval/lib/scrub-key.sh (issue #184) with a sourced-caller regression test in scripts/test-review.sh that runs the script via `env -u VAR bash -c 'VAR=x; . \"$0\"'`.
