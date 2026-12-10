---
tag: supply-chain
author: jay-flowers
category: pattern
created_at: 2026-12-10T14:03:32Z
identity: supply-chain-20261210T140332-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@d6d75ea525dbfb13ba742c581ccde4fdae7d38cc"
evidence:
  - "zero-dot-force/bump-bot#41"
  - "dispatch:73b2dbbe-012b-4b4f-929e-8f9a491684a1"
---

In CI jobs that hold org secrets, prefer provisioning every tool through the one already-SHA-pinned provisioner (e.g. jdx/mise-action reading a version-pinned mise.toml) over keeping per-tool third-party setup actions (e.g. oven-sh/setup-bun), even when the per-tool action is itself SHA-pinned: each removed `uses:` step is one fewer third-party code path running with the born secret in its env, and the tool version stays single-sourced in the manifest alongside the project's other exact pins. bump-bot's eval job moved bun provisioning behind the mise-action ci.yml already used, keeping the version (1.4.4) byte-identical with a documented rollback (restore the old SHA-pinned step), and recorded it as a retroactive hotfix decision. Validate such a move by keeping the version unchanged and citing the green CI run plus the regression checks that exercise the provisioned tool.
