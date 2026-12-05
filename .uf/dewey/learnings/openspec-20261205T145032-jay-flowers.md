---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-05T14:50:32Z
identity: openspec-20261205T145032-jay-flowers
tier: draft
as_of: "bump-bot@5647f02d872abcdcca3825329f34e228511c9b90"
---

bump-bot's scaffolded openspec templates lag the convention packs the same repo loads at review time: openspec/schemas/unbound-force/templates/spec.md has no FR-id requirement lines and no allocation header (the meta-prompt pack's MP-002/MP-013/MP-014 require both), and templates/proposal.md assesses only four constitution principles while the org constitution defines five (V, Security by Default, is missing). The first OpenSpec change (reviewer-shadow) followed the local template verbatim and thereby violated the pack. Any hero repo where scaffolded templates and deployed convention packs disagree will produce artifacts that pass the local template and fail the loaded pack — reconcile the templates or settle the deviation before the first delta is authored, because unnumbered requirements accumulate into future MODIFIED/REMOVED deltas with no stable anchors.
