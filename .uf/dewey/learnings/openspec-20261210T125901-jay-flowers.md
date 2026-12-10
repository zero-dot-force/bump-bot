---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-10T12:59:01Z
identity: openspec-20261210T125901-jay-flowers
tier: draft
as_of: "bump-bot@1d72083af7664d0ec5856242b1953ddbbb6abdf1"
---

An opsx/<name> branch is itself the tier declaration: before implementing on it, openspec/changes/<name>/ must exist (MP-007 routing, MP-008 floor for secret-touching changes, MP-012 artifact set), and an urgent fix on such a branch still lands in a record — MP-008's hotfix exemption requires retroactive documentation, so the normal and hotfix paths converge on the same artifacts. Mirroring a fix from a sibling repo compounds this: the copied code's artifact citations (design.md decision numbers, FR ids like EV-FR-007) live in the sibling's change record, not locally. Carry the record into the receiving repo or re-anchor the citations, otherwise grep-clean code ships with a dangling requirement reference (observed: bump-bot PR 41, .eval/lib/key-from-opencode-config.sh:7 mirroring unbound-force@e967182 with no local eval-jsonc-key record).
