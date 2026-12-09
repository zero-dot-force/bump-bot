---
tag: eval-assertions
author: jay-flowers
category: pattern
created_at: 2026-12-09T19:58:09Z
identity: eval-assertions-20261209T195809-jay-flowers
tier: draft
as_of: "bump-bot@a73c7e6b8dc6123b9dc5def4b76212eb70820596"
---

When an eval assertion is a text_matches regex over free-text reasons, validate it against the discriminating case: "an answer that reaches the same verdict for a wrong reason". A pattern drawn from the fixture's ubiquitous subject vocabulary — a file path like `dist/index.js` in a bundled-code package, or the word `tag` in a Dependabot pin-bump review — matches both right- and wrong-reason answers and asserts nothing about reason fidelity. Prefer phrases that name the reason's semantics ("not the commit", "line counts only", "can't review"), and structure alternations so the distinctive term is required, not one option among many.
