---
tag: review-markup
author: jay-flowers
category: pattern
created_at: 2026-12-18T19:52:40Z
identity: review-markup-20261218T195240-jay-flowers
tier: draft
as_of: "bump-bot@f6b7e3e09449b4db05a83c3ac191966b81a5fa1b"
---

When a template interpolates several untrusted fields into one line of markdown, escape each field for the position it occupies and let no field's safety depend on another's escaping. bump-bot's post.sh (PR #157) is the template: every free-text field gets HTML escaping (summary, category, description, file names), table cells additionally escape backslashes and backticks (a backtick in the description can pair with the template's own backtick and move the file name out of its code span), a summary line that would open a code fence gets a backslash before the fence characters (`` ``` `` or `~~~` at a line start would swallow the findings table), file names inside code spans have backticks and newlines stripped instead of backslash-escaped, and schema-constrained fields (enum severities, whole-number lines) need no escaping at all. The cross-field interaction is what per-field tests miss: cover it with one test that puts markup in every field at once and asserts the rendered structure (exactly one marker, no fences outside the template's own).
