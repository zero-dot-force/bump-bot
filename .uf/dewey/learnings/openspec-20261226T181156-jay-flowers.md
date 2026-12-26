---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-26T18:11:56Z
identity: openspec-20261226T181156-jay-flowers
tier: draft
as_of: "bump-bot@f1fe3d6a084e34bc40e196d3d55a36a6bdc5553b"
---

bump-bot PR #266 (closing #265) shows a scoping seam in sealed-record annotation alignment: the closing issue enumerated the spots to normalize (task 4.1, task 4.2, the proposal's tracker bullet; the README bullet already carried the form), and the PR converted exactly those to the house form "(Added 2026-12-26, #40.)" — but the same proposal's Constitution Alignment entry cites the same #40 amendment as a bare inline "(#40)", so after the alignment PR one file marks one amendment in two forms. Amendment-form normalization needs a per-amendment audit, not a per-spot one: before calling the form aligned, grep the record for every citation of the same amending issue. Distinct from the stale-claim-in-sibling-section gotcha (learning/openspec-20261223T201418): there the fix missed repeated claims; here the fix missed a repeated citation form because the issue's spot list, not the amendment's blast radius, defined the scope.
