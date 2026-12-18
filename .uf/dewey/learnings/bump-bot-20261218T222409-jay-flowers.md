---
tag: bump-bot
author: jay-flowers
category: pattern
created_at: 2026-12-18T22:24:09Z
identity: bump-bot-20261218T222409-jay-flowers
tier: draft
as_of: "bump-bot@53d5a934b091b811778d6d52deb3e56d45dab431"
---

In bump-bot, a reviewer change that alters what the evidence shows or how a cut is judged must keep three record invariants before merge. (1) A delta that promises a disclosure must carry that disclosure's budget: evidence.sh budget-cuts every section, including the "Left out by the cut" list (BUDGET_UNSHOWN, 12,000 bytes via cut_to), so a requirement saying "list every changed file it left out" fails on the change's own measured cases (replicator#257: 674 left-out files ≈ 27 KB of entries) — state the budget and the marked cut in the requirement, the README sentence, and the agent prompt alike. (2) The change directory keeps its full governance shape: proposal.md's Impact and Constitution Alignment sections — all seven prior proposals carry them, and the org constitution's Compliance Review gate is recorded there — plus design.md (six of seven prior change directories; MP-012 requires it, though the local openspec spec-driven schema marks design.md conditional). (3) New user-facing reviewer behavior needs a fresh per-change unbound-force/website tracker as a pre-merge task (precedents: reviewer-shadow 3.2 → #516, reviewer-live 3.2 → #589, reviewer-approval-counts 4.2 → #700); retroactive records like reviewer-evidence-blockers are the exception, not the pattern.
