---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-12T19:14:44Z
identity: openspec-20261212T191444-jay-flowers
tier: draft
as_of: "bump-bot@b41b77ec17aa05c5784213a360af9331fa8ded11"
---

A proposal's interface enumeration is a load-bearing contract for stacked implementation PRs. On bump-bot PR #66, the gate-app-token proposal listed a `pr` input among the new action's ten inputs with no design decision, spec requirement, or task behind it — the only input in the list without grounding, and the only occurrence of that name in all four artifacts — and the stacked implementation PR #67 then shipped `pr` in gate/action.yml with semantics invented by the implementer ("Gate only this PR number") because the interface was built verbatim from the enumeration. When reviewing a change that enumerates an interface (inputs, endpoints, CLI flags), grep each enumerated element across the other artifacts: every element must trace to a decision, a requirement, and a task, and an element that appears exactly once in the change is an orphan that will propagate into code with nothing to review against.
