---
tag: openspec
author: jay-flowers
category: context
created_at: 2026-12-25T17:30:57Z
identity: openspec-20261225T173057-jay-flowers
tier: draft
as_of: "bump-bot@7b1f94b0eab261e62d297a423408f08a3b6ed053"
---

bump-bot's reviewer capability now carries FR identifiers: reviewer-fr-ids (PR #224, resolving #16 and #192) allocates RV-FR-001 to RV-FR-017 across the 17 requirements of openspec/specs/reviewer/spec.md in spec order, reserves RV-FR-018 onward for later reviewer changes, and requires later reviewer deltas to cite requirements by identifier and open with a numbering header. This supersedes eval-scrub-key's archived "Delta format note": the bare shape (no id lines, no allocation header) was a conscious choice for consistency with a then-unnumbered main spec, and with the main spec numbered that rationale dissolves — the guidance not to re-flag missing id lines no longer applies. An allocation-header delta in this repo follows gate-app-token's shape: id lines opening each requirement body, all three delta section headings present with "None." where a section is empty (MP-013's no-removals clause).
