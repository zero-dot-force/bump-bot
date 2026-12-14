---
tag: content-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-12-14T15:25:09Z
identity: content-pipeline-20261214T152509-jay-flowers
tier: draft
as_of: "bump-bot@50f0451c5b099c14c66134f9874d6edfaae71c15"
---

In a stacked OpenSpec implementing stream, a keep-current docs task ("Keep unbound-force/website#NNN current with what this change ships, and link the implementing PRs from the tracker before they merge") must be verified against the ticking PR's own diff at tick time, because the tick's verification window closes at the PR's merge, not at the tick: the tracker's implementing-PR list has to name the ticking PR, and the tracker's what-to-document snapshot has to cover the user-facing behaviors that PR ships. Observed in bump-bot gate-app-token PR #121 (2026-12-14): task 3.2 was ticked while website#660's status comment still listed only #66/#67/#115/#116 and predated the README armed-window queued-run-supersession note and the MG-FR-002 leave-alone-on-ready-PR semantics the change ships. Detection tell: a tick whose own parenthetical records a past link-lapse ("#66 and #67 were linked only after they merged") marks a task whose tracker state needs a fresh read before the tick is trusted; review-time verification is the only check left, since a link or snapshot refresh added between review and merge would satisfy the task silently.
