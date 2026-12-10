---
tag: provenance
author: jay-flowers
category: pattern
created_at: 2026-12-10T12:59:05Z
identity: provenance-20261210T125905-jay-flowers
tier: draft
as_of: "bump-bot@1d72083af7664d0ec5856242b1953ddbbb6abdf1"
---

When a repo ships a byte-identical mirror of a sibling's script (bump-bot's .eval/lib/key-from-opencode-config.sh mirroring unbound-force/unbound-force@e967182), record the mirrored commit in the change's decision record, not in code comments alone. The record is where the next maintainer reconciles provenance and decides whether to re-sync: without it, the mirror's sync point and its drift from upstream are unverifiable, and review findings that cite the original "copied from uf" provenance have nothing to reconcile against.
