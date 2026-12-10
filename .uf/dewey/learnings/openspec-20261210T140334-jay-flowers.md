---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-10T14:03:34Z
identity: openspec-20261210T140334-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@d6d75ea525dbfb13ba742c581ccde4fdae7d38cc"
evidence:
  - "zero-dot-force/bump-bot#41"
  - "dispatch:73b2dbbe-012b-4b4f-929e-8f9a491684a1"
---

An OpenSpec proposal can reference prior changes by name in free-form prose, but its structured "Capabilities" section names registry entries — and the delta's specs/<capability>/ directory, not the proposal text, decides where archived requirements land. In bump-bot, reviewer-shadow's proposal introduced capability `reviewer` and every delta directory uses specs/reviewer/, yet reviewer-evals' proposal declared a second "New Capability" `reviewer-evals` (its delta still landed under specs/reviewer/), and eval-jsonc-key's retroactive record then listed `reviewer-evals` under Modified Capabilities. Three changes in, the proposals describe a two-capability registry that archive time will not produce, because all three deltas merge into the single `reviewer` spec. Each new record that repeats an earlier mislabel in the structured section deepens the divergence instead of healing it. Reviewed the same fix from the other side: treat a Capabilities entry whose name differs from the delta's <capability> directory as metadata drift to correct, and treat the delta path as the authoritative capability name.
