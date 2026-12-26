---
tag: review-dispatch
author: jay-flowers
category: gotcha
created_at: 2026-12-26T17:11:33Z
identity: review-dispatch-20261226T171133-jay-flowers
tier: draft
as_of: "bump-bot@08afe45120457e381578de864d0abd4314caa37b"
---

In PR-mode review dispatch the session's working tree can sit at the PR base while the pre-flight gates run in a separate head worktree. File reads and greps against the session checkout then silently return base-state content: a path the PR adds reads as not-found, and a path the PR renames still exists at its old location. Treat the caller-provided diff, walkthrough, and review context as the authority on head state, and use session-checkout reads only to inspect content the diff marks as unchanged (pure renames) or pre-change context.
