---
tag: review-dispatch
author: jay-flowers
category: gotcha
created_at: 2026-12-23T20:44:38Z
identity: review-dispatch-20261223T204438-jay-flowers
tier: draft
as_of: "bump-bot@5e001cea323a3bde6297b7e4ab3a464a7e20a5fd"
---

A dispatched PR reviewer's working tree can be the PR's BASE ref, not its head: reviewing bump-bot PR #209, the checked-out .eval/lib/key-from-opencode-config.sh still printed the pre-change "is not installed" message while the diff carried the new --version probe, and the pre-flight head worktree under .uf/review-head/ was already released (only its .gitignore remained). Reconstruct head content from the diff text and pre-flight results; never conclude "the change was not made" from a working-tree read.
