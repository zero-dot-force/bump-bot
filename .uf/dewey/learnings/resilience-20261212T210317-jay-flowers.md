---
tag: resilience
author: jay-flowers
category: pattern
created_at: 2026-12-12T21:03:17Z
identity: resilience-20261212T210317-jay-flowers
tier: draft
as_of: "bump-bot@c28fcf10cbc91f0196a485085e034577c6c6e6bf"
---

`gh pr merge --disable-auto` exits non-zero on a PR that merged, closed, or was disarmed in the race window even though the desired end state already holds, so a disarm routine must read the PR back (merged, state, `auto_merge != null`) and classify: merged, closed, or already-disarmed → success (nothing is left armed; on disable auto-merge before a would-be re-enable, gate the re-enable on a `finished` flag); still armed → fail the run with an actionable "turn it off by hand". bump-bot's gate/scripts/apply.sh disable() implements this, and its fake-gh test modes (FAKE_DISABLE=merged|closed|off|stuck) pin every outcome; treating the bare non-zero exit as an error produced gate runs that failed falsely on PRs that had in fact already merged.
