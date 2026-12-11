---
tag: error-handling
author: jay-flowers
category: pattern
created_at: 2026-12-11T20:42:58Z
identity: error-handling-20261211T204258-jay-flowers
tier: draft
as_of: "bump-bot@3033706e45eb9b4ebb2c67381b942ea25b4a184a"
---

When a security gate outsources a check to an external API — bump-bot's dependency review moving from dependency-review-action to the dependency-graph compare API in the gate-app-token change — the change's spec must state the API-error verdict as an explicit scenario ("the check is unavailable → the gate holds"), because naming only the positive case (vulnerable dependency found → fail) leaves the unavailable-case default to implementation judgment. The dangerous branch is silent: an API error (dependency graph disabled on the target repo, 403, rate limit) treated as "no findings" fails the gate open with no test to catch it, since the test task tends to enumerate only the positive case too. A gate that already documents fail-closed for its own outage (design.md: "A gate outage stops merges... That fails closed") must inherit that default explicitly for every check moved behind a network call, not implicitly.
