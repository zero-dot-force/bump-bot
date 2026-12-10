---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-10T15:01:18Z
identity: openspec-20261210T150118-jay-flowers
tier: draft
as_of: "bump-bot@b0917fd822ce732d51f88c892cef1c9a028afc49"
---

In OpenSpec changes, adding a requirement that contradicts normative text of an existing requirement (e.g., a prior delta's "Any other mode MUST be refused until it is specified") requires a MODIFIED Requirements entry that retires the old sentence with a "Previously:" paragraph. An ADDED-only delta leaves the synced capability spec carrying two conflicting MUSTs, and the conflict is easy to miss when the superseded text has a self-expiring qualifier ("until it is specified") that makes both sentences still feel true.
