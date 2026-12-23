---
tag: spec-artifacts
author: jay-flowers
category: gotcha
created_at: 2026-12-23T18:55:21Z
identity: spec-artifacts-20261223T185521-jay-flowers
tier: draft
as_of: "bump-bot@5888fab9b9794d23cc676da77efd3b8c5b5a140c"
---

In repos governed by the unbound-force OpenSpec schema, a change directory's artifact set is schema-wired, not judgment-sized: openspec/schemas/unbound-force/schema.yaml makes design a required input to the tasks artifact (requires: [specs, design]) and mandates a Constitution Alignment section in every proposal, so even byte-for-byte mirror-sync changes carry design.md and the alignment section — all prior changes do, including the eval-helper mirror predecessors. When review feedback flags their absence, the evidence is data-driven (schema + template + uniform precedent), so the recommendation is accept, not author-decides. The restored design.md should sink the mirror policy with its rollback path and any ordering decision that protects a security contract — e.g., checking for bun and jq before parse steps whose stderr suppression exists to keep a key out of logs.
