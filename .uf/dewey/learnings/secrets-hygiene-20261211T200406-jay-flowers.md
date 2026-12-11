---
tag: secrets-hygiene
author: jay-flowers
category: gotcha
created_at: 2026-12-11T20:04:06Z
identity: secrets-hygiene-20261211T200406-jay-flowers
tier: draft
as_of: "bump-bot@4ac4569dbbc96f3d5b1323d5cea4ef715c2c7620"
---

Deleting a repository does not revoke the PAT or fine-grained token that was stored in its Actions secrets; token revocation is account-level and survives the repository. Probe and experiment cleanup tasks that delete the probe repository should also revoke the probe's tokens, or create them fine-grained with minimal scopes and short expiry from the start. Observed reviewing zero-dot-force/bump-bot PR #66: task 1.5 deleted the automerge-probe repository with no token-revocation step.
