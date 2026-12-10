---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-10T12:59:03Z
identity: openspec-20261210T125903-jay-flowers
tier: draft
as_of: "bump-bot@1d72083af7664d0ec5856242b1953ddbbb6abdf1"
---

An opsx/* branch name is a tier commitment, not a label: MP-007 binds opsx/<name> to openspec/changes/<name>/, and MP-008's emergency-hotfix exemption defers -- never removes -- that record ("hotfixes MUST be documented retroactively"). Shipping a mirror of a sibling repo's fix on an opsx/* branch with no change directory leaves three verified debts (bump-bot PR 41): the prior change's merged decision record diverges from shipped behavior with no supersession note (reviewer-evals design decision 3, "only the EnMaaS key from OPENCODE_CONFIG_CONTENT"); the mirrored comment's governance pointer ("design.md D3, EV-FR-007") dangles because the FR id lives only in the upstream repo -- grep the repo before letting a mirrored comment cite requirement ids; and the branch trips the uf.unleash branch gate (NO_TASKS), making it non-resumable and non-archivable. Pin mirror provenance (source repo@commit) in the retroactive design.md, and make code comments cite decision records that resolve in this repository.
