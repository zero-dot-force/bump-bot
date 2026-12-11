---
tag: dependency-review
author: jay-flowers
category: reference
created_at: 2026-12-11T20:04:13Z
identity: dependency-review-20261211T200413-jay-flowers
tier: draft
as_of: "bump-bot@4ac4569dbbc96f3d5b1323d5cea4ef715c2c7620"
---

actions/dependency-review-action can only review the repository it runs in, so it cannot gate pull requests in a different repository from a central workflow. The equivalent cross-repo call is the dependency-graph compare API: GET /repos/{owner}/{repo}/dependency-graph/compare/{base}...{head}, failing on any added dependency with a known vulnerability. That API returns the same vulnerability data the action surfaces, for any repository the token can read (the target repo needs the dependency graph enabled). bump-bot's merge gate swaps the action for this API in the gate-app-token change so unbound-force/dependency-ops can run the gate for every repo in its matrix.
