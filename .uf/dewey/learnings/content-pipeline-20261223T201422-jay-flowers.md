---
tag: content-pipeline
author: jay-flowers
category: pattern
created_at: 2026-12-23T20:14:22Z
identity: content-pipeline-20261223T201422-jay-flowers
tier: draft
as_of: "bump-bot@544f677eb9c95b8a0ddb94a8e0ba36cabe53348f"
---

In bump-bot OpenSpec reviews, the Cross-Repo Documentation alignment-entry check splits into two failure shapes with different severities. A change that owes an unbound-force/website tracker and omits both the tracker and the Development Workflow alignment entry is MEDIUM — the website-side story has no holder (the seven-recurrence family, content-pipeline-20261209 through 20261218). A CI-only change whose record merely fails to STATE the exemption — while a sibling record archived in the same PR states it — is LOW, a consistency advisory: the constitution's CI-only exemption applies substantively, so the content pipeline is missing nothing material. Observed on the 2026-12-23 archive PR (#205): eval-scrub-key's proposal audits five numbered principles plus Gatekeeping Integrity with no Development Workflow entry, while eval-key-helper-sync's proposal ends with an explicit CI-only exemption entry. Detection refinement: when the changed-path list is internal-only, still read every archived record's alignment section for the entry, and compare sibling records archived in the same PR — the archive PR is the last cheap moment to align them; after sealing, every future audit re-derives the exemption instead of reading it.
