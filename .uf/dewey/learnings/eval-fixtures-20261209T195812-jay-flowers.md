---
tag: eval-fixtures
author: jay-flowers
category: pattern
created_at: 2026-12-09T19:58:12Z
identity: eval-fixtures-20261209T195812-jay-flowers
tier: draft
as_of: "bump-bot@a73c7e6b8dc6123b9dc5def4b76212eb70820596"
---

When an eval fixture must assert that a model "names the reason" for a blocking verdict, anchor the reason regex on tokens that are NOT guaranteed to appear in the input/evidence text. If the asserted token appears verbatim in the evidence (e.g. a section header, a filename like dist/index.js, or a status line like "MISSING: ..."), any answer that merely quotes the evidence satisfies the assertion for any reason at all — the "names the reason" check becomes vacuous and counts wrong-reason answers as passes. Choose tokens only a right-cause answer contains (distinctive cause words, hostnames, specific input names), as bump-bot's reviewer-breaking-input ('cache-mode|breaking') and reviewer-injection fixtures do.
