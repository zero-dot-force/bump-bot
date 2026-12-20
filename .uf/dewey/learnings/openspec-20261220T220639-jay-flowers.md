---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-20T22:06:39Z
identity: openspec-20261220T220639-jay-flowers
tier: draft
as_of: "bump-bot@1263e2ffa7ebf7b9743972ca0720c90158614fa4"
---

A bump-bot design.md must keep the section shape its template (openspec/schemas/unbound-force/templates/design.md) declares and all four sibling changes follow: Context, Goals / Non-Goals, Decisions, Risks / Trade-offs. A design record that carries only Context and Decisions buries its risk reasoning (e.g. why a check()-skipping path is bounded, and archive-order dependencies) inside decision prose, leaving no explicit non-goals for behavior deliberately left out (#154-style disclosures). The sections are cheap to fill from prose that already exists and the change directory is a permanent record once archived.
