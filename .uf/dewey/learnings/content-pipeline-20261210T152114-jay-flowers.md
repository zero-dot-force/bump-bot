---
tag: content-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-12-10T15:21:14Z
identity: content-pipeline-20261210T152114-jay-flowers
tier: draft
as_of: "bump-bot@44328a7605b1ffe93656e97afe158b5c6ac64fe1"
---

bump-bot's reviewer capability spans multiple user-facing changes, and the constitution's per-change Cross-Repo Documentation convention (precedent: reviewer-shadow task 3.2 → unbound-force/website#516) means each change needs its OWN pre-merge tracker in unbound-force/website. A prior change's tracker is scope-bound by its own title and body — #516 reads 'shadow-mode Dependabot PR review (reviewer-shadow)', 'In shadow mode — the only mode' — so it cannot hold a capability extension's story and its framing goes stale the moment the extension lands. When a change declares a Modified or New capability with user-visible behavior (reviewer live mode: APPROVED → APPROVE review the merge gate acts on), verify the prior tracker's actual scope before treating it as coverage, file a fresh per-change tracker before merge, and flag the old issue's superseded framing inside the new issue.
