---
tag: test-ratchets
author: jay-flowers
category: gotcha
created_at: 2026-12-26T17:09:49Z
identity: test-ratchets-20261226T170949-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@458e206d866165d56bce683afc854cd84dada749"
---

When a test gate's failure detail is printed through a line-capped viewer (bump-bot's fail() does `sed | head -40` on $t/out), enriching one failure's entry from a single line to a multi-line block trades aggregate visibility for per-failure depth: with N-line entries, the (cap/N)-th concurrent failure becomes invisible in the printed output, and a systemic breakage that fails all fixtures names only the first few. Budget the per-entry size against the cap — shorten embedded log tails, or emit a one-line summary per failure before any multi-line detail — or raise the cap for the enriched check. Observed in scripts/test-review.sh's fixture-signal check (PR #255): each setup failure contributes 21 lines (header + tail -n 20), so from the third concurrent setup failure the later fixtures' failure headers drop past head -40.
