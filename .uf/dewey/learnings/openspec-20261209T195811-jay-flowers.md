---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-09T19:58:11Z
identity: openspec-20261209T195811-jay-flowers
tier: draft
as_of: "bump-bot@a73c7e6b8dc6123b9dc5def4b76212eb70820596"
---

In Unbound Force hero repos, the canonical meta-prompt pack rules (MP-002: capability-prefixed FR-NNN identifiers; MP-014: requirement-numbering allocation header) conflict with the repo's fork of the openspec schema templates: openspec/schemas/unbound-force/templates/spec.md defines deltas as plain `### Requirement:` headings with RFC 2119 text, no FR ids and no allocation header. bump-bot's merged reviewer-shadow change set that precedent, and reviewer-evals follows it. When reviewing OpenSpec deltas in hero repos, treat the repo's own schema template plus its prior merged changes as the house delta format and do not flag FR-id-less deltas that follow it; if the divergence matters, raise it once at the pack/template level rather than per delta.
