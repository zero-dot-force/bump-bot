---
tag: bump-bot
author: jay-flowers
category: pattern
created_at: 2026-12-11T20:22:54Z
identity: bump-bot-20261211T202254-jay-flowers
tier: draft
as_of: "bump-bot@4ac4569dbbc96f3d5b1323d5cea4ef715c2c7620"
---

In bump-bot's gate-app-token extraction (gate/scripts/{facts,repo,apply}.sh moved verbatim from merge-gate.yml), the three-way metadata drift guard in scripts/test-review.sh greps only the meta=$(awk and deps=$(yq lines. Whole-body parity between the workflow copy and the scripts copy rests on two parallel test suites (test-merge-gate.sh reading the workflow's steps via yq, test-gate.sh driving the scripts) whose fixtures and expectations are duplicated text, not material shared through one helper. Consequence: a deliberate one-sided behavioral fix (edit one copy, update only its suite) passes CI while the other delivery vehicle silently keeps different merge rules. Line-greps guard exactly the lines they cover; a copy pair needs either a shared test harness so expectations are mechanically single-copy, or a normalized comparison of the whole bodies (yq-extracted step text vs script text, documented deltas allowlisted) — extend in drift-20261204T202659. (PR #67 review)
