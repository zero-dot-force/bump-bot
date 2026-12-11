---
tag: cross-repo-documentation
author: jay-flowers
category: gotcha
created_at: 2026-12-11T20:43:02Z
identity: cross-repo-documentation-20261211T204302-jay-flowers
tier: draft
as_of: "bump-bot@3033706e45eb9b4ebb2c67381b942ea25b4a184a"
---

The principles-only Constitution Alignment trap is capability-agnostic, not a reviewer-lineage quirk: it recurred on bump-bot's merge-gate change (gate-app-token, PR 66, reviewed 2026-12-11) with the identical signature to the four reviewer-lineage occurrences — Modified Capabilities declaring a behavior change (merge-gate: a gated merge starts the base branch's push workflows), a Docs phase listing only the README task, an Impact section with no unbound-force/website bullet, and an alignment audit of principles I-IV only (no version scoping line, no principle V, no Development Workflow entries). This is the fifth occurrence after reviewer-shadow, reviewer-evals, reviewer-live, and reviewer-approval-counts, despite ten-plus stored learnings; prevention therefore belongs in change authoring, not reviewer memory — the openspec propose/plan scaffold should enumerate the Development Workflow chapter and all five principles in the Constitution Alignment section by default. The fix is the reviewer-approval-counts three-place shape: a Docs-phase task opening a fresh per-change tracker titled 'docs: <tool> <feature> — <details> (<change-id>)' before the implementing PR merges, a proposal Impact bullet naming unbound-force/website as the docs holder, and a 'Development Workflow: Cross-Repo Documentation — PASS' alignment entry citing the task. In-repo verification legs when no sibling is configured (bump-bot .uf/sibling-repos.yaml has siblings: [], so acquire_sibling_evidence returns empty): grep the change directory for 'website' (zero hits = no tracker planned anywhere), check the archived precedent task ids (reviewer-shadow 3.2 → #516, reviewer-live 3.2 → #589, reviewer-approval-counts 4.2), and apply the change-id-bound coverage rule — closed predecessor trackers scope-bound to another capability or change-id are non-coverage even when topically adjacent.
