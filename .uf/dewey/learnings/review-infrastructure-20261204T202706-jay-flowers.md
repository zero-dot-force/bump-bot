---
tag: review-infrastructure
author: jay-flowers
category: pattern
created_at: 2026-12-04T20:27:06Z
identity: review-infrastructure-20261204T202706-jay-flowers
tier: draft
as_of: "bump-bot@31fa9e7151788dbac06683ebc920ceef2fdb7a9c"
---

When budgeting LLM evidence by section, scale the total with the item count and budget every section. bump-bot's reviewer allots 200K bytes per package but a fixed 360K total: one dependency fits (~287K with the fixed sections), two do not (~517K), so Dependabot grouped updates are always truncated into "insufficient evidence" verdicts — and the generated-file stat listing had no budget at all, letting one package consume the whole message. Expose the budgets as action inputs so consumers can tune them without forking.
