---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-18T19:52:46Z
identity: openspec-20261218T195246-jay-flowers
tier: draft
as_of: "bump-bot@f6b7e3e09449b4db05a83c3ac191966b81a5fa1b"
---

A requirement's normative WHEN clause must be exactly as narrow as the trigger the code implements; the requirement's title and scenarios cannot carry precision the body lacks. bump-bot's reviewer-evidence-blockers delta says "When the evidence can't show a package completely, the reviewer SHALL post CHANGES_REQUESTED without asking the model" — a clause that also covers download-failure (MISSING) packages, which the pipeline deliberately discloses to the model instead, and which the delta's own ordinary-package scenario routes to the model. On archive the body text becomes the main spec's standing rule, so an over-broad clause is a silent order for behavior nobody specified. Scope the clause to the implemented condition (file names that can't be listed reliably), or give every case the clause names its own scenario.
