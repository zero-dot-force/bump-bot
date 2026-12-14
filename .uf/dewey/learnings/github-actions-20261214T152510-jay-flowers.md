---
tag: github-actions
author: jay-flowers
category: context
created_at: 2026-12-14T15:25:10Z
identity: github-actions-20261214T152510-jay-flowers
tier: draft
as_of: "bump-bot@50f0451c5b099c14c66134f9874d6edfaae71c15"
---

GitHub Actions concurrency groups allow one running plus one pending run; a newly queued request replaces the pending one (cancel-in-progress governs the running one instead). For automation that runs both on events and on a schedule, an event-triggered run can therefore be superseded while it waits and never execute — the scheduled cadence, not the event triggers, is the effective latency bound on the automation's action. Document the cadence bound (e.g. "a PR stays armed up to an hour") and the queueing reason, as bump-bot's merge gate does in README.md and merge-gate.yml's concurrency comment.
