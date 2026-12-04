---
tag: contract-documentation
author: jay-flowers
category: gotcha
created_at: 2026-12-04T20:27:02Z
identity: contract-documentation-20261204T202702-jay-flowers
tier: draft
as_of: "bump-bot@31fa9e7151788dbac06683ebc920ceef2fdb7a9c"
---

Citing a shared schema by repository path in a validator's documentation creates an unverifiable conformance claim when the schema is not vendored: the cited file lives in a sibling repo, the enforced contract drifts silently (e.g., verdict enums APPROVED vs APPROVE, missing required fields such as root_cause), and downstream consumers who trust the citation mis-parse the artifacts. Either vendor the schema beside the validator and test validation against the vendored copy, or word the documentation as "modeled on" and name the validator (plus the prompt that defines the contract) as canonical.
