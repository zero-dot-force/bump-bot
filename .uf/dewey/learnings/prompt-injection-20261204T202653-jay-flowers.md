---
tag: prompt-injection
author: jay-flowers
category: pattern
created_at: 2026-12-04T20:26:53Z
identity: prompt-injection-20261204T202653-jay-flowers
tier: draft
as_of: "bump-bot@31fa9e7151788dbac06683ebc920ceef2fdb7a9c"
---

When untrusted text (package contents, PR bodies, release notes) must be embedded in an LLM prompt that renders as markdown, wrap it in a code fence that the body itself cannot close: start at four backticks and grow the fence until no line of the body, indented up to three spaces, starts with that many backticks (CommonMark's closing-fence rules). bump-bot's review/scripts/evidence.sh fence() implements exactly this, so hostile package text cannot break out of its evidence section and impersonate prompt structure. Pair it with a persona that names the enclosed text as data and flags instruction-like content as a finding.
