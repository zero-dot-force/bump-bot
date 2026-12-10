---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-10T17:48:16Z
identity: openspec-20261210T174816-jay-flowers
tier: draft
as_of: "bump-bot@80ab4a3e09de621b395de5f8d858ba57e7a92ef4"
---

Tick-with-evidence: when completing OpenSpec rollout tasks that depend on events outside the repo (dependency pins, live workflow runs), append the completing evidence to the checkbox — pin PR plus commit SHA for a pin task, workflow run ID plus target PR plus head SHA for a run task (as in bump-bot's openspec/changes/reviewer-live tasks 4.1/4.2: dependency-ops#4 pinned to 80ab4a3; run 48599062233 approving #23 at 2a4c7dc). This turns a checkbox flip into an auditable change record per constitution principle III and satisfies MP-019 without trust-me assertions. Placement caveat: when the base task line already exceeds the 72-char spec-prose wrap (MP-004), put the evidence on an indented continuation line beneath the task instead of lengthening the task line — the checkbox format survives and the diff stays readable.
