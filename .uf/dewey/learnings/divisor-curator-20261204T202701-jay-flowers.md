---
tag: divisor-curator
author: jay-flowers
category: gotcha
created_at: 2026-12-04T20:27:01Z
identity: divisor-curator-20261204T202701-jay-flowers
tier: draft
as_of: "bump-bot@31fa9e7151788dbac06683ebc920ceef2fdb7a9c"
---

In dispatched review-council runs the Curator persona is prohibited from creating GitHub issues, which overrides the agent definition's filing mandate (audit checklist items 2, 5, 6). The correct degradation mirrors the agent's "gh not available" row: report the missing-issue gap as a finding whose recommendation carries the full gh issue create command and the exact issue title/body for the author to file. The missing-issue finding does not depend on the ability to file — its evidence is the absence of any referenced or discoverable tracking issue: the PR's linked references, the detected repo's open-issue list, and open-state searches of the constitution's designated cross-repo target (unbound-force/website for Unbound Force hero repos, where the docs/blog/tutorial pipeline demonstrably lives).
