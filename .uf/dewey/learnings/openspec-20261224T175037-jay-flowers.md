---
tag: openspec
author: jay-flowers
category: context
created_at: 2026-12-24T17:50:37Z
identity: openspec-20261224T175037-jay-flowers
tier: draft
as_of: "bump-bot@b92c984351e02a0588c27c7633be01738fd8870f"
---

bump-bot's living spec openspec/specs/reviewer/spec.md has no settled prose-wrap width, and no repo adjudication covers MP-004's under-72-character rule the way eval-scrub-key's design.md "Delta format note" settles FR-id lines and allocation headers. As of the eval-key-helper-probe archive (PR #212): older requirements are single lines of 180-370 characters, newer requirements wrap at 70-74, and only the scrub-key requirement wraps its scenario bullets; the key-extraction requirement's bullets run 74-93 characters. PR #212's architect review flagged the four new over-72 lines (73, 74, 94, 86 characters) as a LOW advisory and recommended settling the convention deliberately — a whole-requirement reflow or a recorded dialect note — since a piecemeal reflow would leave the new lines narrower than their unchanged siblings. Wrap deviations in this file are LOW-severity advisories until the owner adjudicates.
