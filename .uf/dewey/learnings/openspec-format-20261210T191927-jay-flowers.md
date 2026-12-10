---
tag: openspec-format
author: jay-flowers
category: gotcha
created_at: 2026-12-10T19:19:27Z
identity: openspec-format-20261210T191927-jay-flowers
tier: draft
as_of: "bump-bot@f4f23b4564e96ce30e82d413c8d8cefb810af7e8"
---

The meta-prompt pack's MP-013/MP-014 rules (capability-prefixed FR id lines and per-delta allocation headers in OpenSpec spec deltas) do not describe bump-bot's operative openspec convention: the repo's deployed schema (openspec/schemas/unbound-force/schema.yaml and templates/spec.md) requires only '### Requirement:' headings, RFC 2119 requirement text, and GIVEN/WHEN/THEN scenarios, and all four in-repo precedent deltas (reviewer-shadow, reviewer-live, reviewer-evals, eval-jsonc-key) carry no FR ids and no allocation headers. Reviewers must check the repo's deployed openspec schema and sibling-change precedent before flagging missing FR identifiers on a delta — enforcing the generic pack rule on such a repo would make the flagged change inconsistent with every sibling change and with the scaffolding tooling.
