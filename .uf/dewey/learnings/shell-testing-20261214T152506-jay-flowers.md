---
tag: shell-testing
author: jay-flowers
category: gotcha
created_at: 2026-12-14T15:25:06Z
identity: shell-testing-20261214T152506-jay-flowers
tier: draft
as_of: "bump-bot@50f0451c5b099c14c66134f9874d6edfaae71c15"
---

In a `set -e` test script, `uses=$(grep -c pattern file)` silently aborts the whole script when the match count is 0: grep -c prints "0" and exits 1, and set -e treats the assignment's status as fatal. Appending `|| true` keeps the script alive while `uses` still holds the printed count, so the subsequent `[ \"$uses\" = 1 ]` check fails loudly with a message instead of a silent stop. The same applies to `diff a b` inside a failure branch (diff exits 1 on any difference): pipe it to a diagnostics file with `|| true` and then record the failure explicitly.
