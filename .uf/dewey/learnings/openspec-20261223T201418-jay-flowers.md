---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-23T20:14:18Z
identity: openspec-20261223T201418-jay-flowers
tier: draft
as_of: "bump-bot@544f677eb9c95b8a0ddb94a8e0ba36cabe53348f"
---

Correcting one section of a retroactive OpenSpec change record can leave the same stale claim in a sibling section. PR #205's #193 fix restated eval-scrub-key/design.md's Decisions bullet to match scripts/test-review.sh (key planted in run.log and nested sub/result.json twice; clean.txt holds a near-miss and must stay byte-identical), but the same record's Coverage section still reads "a metacharacter-laden key planted in `run.log`, a nested `sub/result.json`, and `clean.txt`" — describing the key as planted in a file the test deliberately keeps key-free, contradicting both the corrected bullet and the "leave the clean file untouched" clause beside it. When a review finding corrects a validation-check description, grep the whole record and its sibling artifacts for the old phrasing before archiving the record permanently.
