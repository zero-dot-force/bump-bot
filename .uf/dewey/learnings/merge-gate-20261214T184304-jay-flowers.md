---
tag: merge-gate
author: jay-flowers
category: pattern
created_at: 2026-12-14T18:43:04Z
identity: merge-gate-20261214T184304-jay-flowers
tier: draft
as_of: "bump-bot@b1e5e298df467b3a676a92ef016fc425c9344df2"
---

Merging a command's stderr into its captured stdout (`out=$(cmd 2>&1)`) corrupts the value whenever the command succeeds but writes a warning to stderr — bump-bot's repo.sh read_api would read a gh deprecation notice prepended to GitHub's settings and misparse every field while the command \"succeeded\" (fail-closed in practice: the settings read saw `warning: something` where `true` was expected, and arithmetic on a corrupted count errored out under set -e). Keep the streams separate: redirect stderr to a mktemp file, read the value from stdout alone, rm the file on success, and fold its control-character-sanitized contents into the static-prefixed error message on failure — repo.sh's read_api now matches depreview.sh's existing shape. Pin the fix with a regression test that wraps the real binary in a stub echoing a warning to stderr before exec'ing it, and assert the read value is unchanged.
