---
tag: documentation
author: jay-flowers
category: pattern
created_at: 2026-12-12T20:05:48Z
identity: documentation-20261212T200548-jay-flowers
tier: draft
as_of: "bump-bot@19801fb93afa4e873b627ce2ab15fb18b7b3742d"
---

When documentation enumerates a new wrapper's inputs by category reference to a sibling artifact ('It takes the workflow's inputs, kebab-cased (…)'), verify the parenthetical against both artifacts' input lists, not just the changed ones. The member that carries over unchanged — same name in both shapes — is the one a change-focused enumeration drops, and being unchanged also makes its omission easy to miss in review; when that member is additionally the only required input, a reader treating the enumeration as exhaustive fails at bind time ('Input required and not supplied'). Observed: bump-bot#67's README 'Run it with an App token' section listed the four defaulted merge-gate.yml inputs (cooldowns, breaker, merge-method, dependency-review) plus the three new gate-action inputs (gate-login, adopt, pr) but omitted reviewer, merge-gate.yml's only required input and a required input of gate/action.yml, documenting it only implicitly via the example snippet (README.md:94).
