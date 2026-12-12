---
tag: merge-gate
author: jay-flowers
category: pattern
created_at: 2026-12-12T20:05:53Z
identity: merge-gate-20261212T200553-jay-flowers
tier: draft
as_of: "bump-bot@19801fb93afa4e873b627ce2ab15fb18b7b3742d"
---

A reconciliation loop that races the state it mutates needs its read-back on every mutation path, not just the visible one. Observed reviewing bump-bot PR #67 (gate/scripts/apply.sh): the gate's enable path reads the PR back and treats a merged-or-closed mid-run PR as success (a spec delta, a learning, and dedicated fixtures for it), but the turn-off paths call `gh pr merge --disable-auto` unguarded — and that command errors with AUTOMERGE_NOT_ENABLED precisely when the PR merged, closed, or got its branch pushed and disarmed after facts were read — so a PR that merged fine becomes `::error::the gate failed for #N` for the whole sweep. When one path of a stateful-API loop learns that a terminal mid-run state is success, audit the sibling paths for the same state: on a failed mutation, re-read and distinguish goal-already-achieved (merged/closed/null state) from genuine failure (open and still armed), where the alarm is warranted. A test double that accepts every mutation call (exit 0) hides the divergence — give the fake the real command's refusal mode.
