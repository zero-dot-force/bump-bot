---
tag: mirror-sync
author: jay-flowers
category: gotcha
created_at: 2026-12-10T14:03:36Z
identity: mirror-sync-20261210T140336-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@d6d75ea525dbfb13ba742c581ccde4fdae7d38cc"
evidence:
  - "zero-dot-force/bump-bot#41"
  - "zero-dot-force/bump-bot#43"
  - "zero-dot-force/bump-bot#44"
  - "dispatch:73b2dbbe-012b-4b4f-929e-8f9a491684a1"
---

bump-bot's .eval/lib files are deliberate byte-identical mirrors of unbound-force/unbound-force (key-from-opencode-config.sh pinned at e967182): in-repo defects inside a mirrored file — dangling upstream-only citations, conflated diagnostics — are not fixed by diverging inside a PR; they are filed as project-repo issues (#43, #44) and fixed upstream, riding the next mirror sync. Reviews of this repo must treat such already-filed mirror defects as acknowledged follow-ups, not re-report them, and a future PR that re-syncs a mirrored file to a new upstream commit is the deferred-fix carrier — verify it actually carries the filed items' fixes (a command -v bun preflight, a repo-qualified citation) instead of reviewing it as a fresh change.
