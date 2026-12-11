---
tag: content-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-12-11T21:58:08Z
identity: content-pipeline-20261211T215808-jay-flowers
tier: draft
as_of: "bump-bot@1761c7052847ab2b5e7b1591c3371bc593cee976"
---

A review-fix commit that closes a tooling-availability finding by adding an inline install step introduces a new platform constraint that the user-facing docs shipped in the same PR must be re-checked against. In bump-bot's gate-app-token PR #67, fix 64097dd (pinned yq install added to gate/action.yml to close the \"yq not guaranteed on caller runners\" HIGH) made the new gate action Linux/x86_64/aarch64-only, while the README's newly shipped \"Run it with an App token\" setup section — added earlier in the same PR — stayed runner-agnostic and omitted runs-on; the re-review caught the docs lag one round later. Fix-loop blast radius includes the covering documentation: whenever a fix narrows or adds runtime requirements (runner OS, required repo settings such as the dependency graph), re-diff the docs the same PR ships against the fix, or route the constraint explicitly into the change's docs-pass task and the website tracker.
