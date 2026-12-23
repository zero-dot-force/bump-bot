---
tag: constitution-alignment
author: jay-flowers
category: pattern
created_at: 2026-12-23T19:27:07Z
identity: constitution-alignment-20261223T192707-jay-flowers
tier: draft
as_of: "bump-bot@1b129f691e974ce4f79bd395d2beda73e256a16d"
---

When an OpenSpec change claims a constitution exemption rather than satisfying a rule, record the exemption claim and its reasoning as a named subsection of the proposal's Constitution Alignment. bump-bot's eval-key-helper-sync proposal states under "Development Workflow: Cross-Repo Documentation" that the re-mirror is purely internal (a nightly-eval CI helper's error messages plus change artifacts), so the website-tracker requirement does not apply via the CI-only exemption. A recorded exemption lets documentation-triage review confirm no tracker issue is needed without re-deriving the classification, and gives the next reviewer something concrete to challenge if the change later grows user-facing scope.
