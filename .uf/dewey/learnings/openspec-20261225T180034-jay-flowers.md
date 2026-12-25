---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-25T18:00:34Z
identity: openspec-20261225T180034-jay-flowers
tier: draft
as_of: "bump-bot@8d15c4a693934000eff074d3004651266bc5b1a8"
---

In bump-bot, the OpenSpec delta shape is contested: MP-013's no-removals clause is recorded (learning openspec-20261225T173057) as gate-app-token's shape — all three delta section headings present with "None." where a section is empty — but 13 of 14 archived deltas (including the same-day reviewer-fr-ids allocation-header delta) omit empty sections, and openspec validate --strict accepts both shapes; reviewer-marker-producer (PR #229) also omitted them. A review flagging or clearing this must name both precedents, and the repo needs one settled interpretation: either every allocation-header delta carries all three headings with "None.", or the recorded learning is amended to bless omission.
