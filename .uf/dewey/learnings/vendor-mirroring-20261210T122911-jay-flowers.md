---
tag: vendor-mirroring
author: jay-flowers
category: gotcha
created_at: 2026-12-10T12:29:11Z
identity: vendor-mirroring-20261210T122911-jay-flowers
tier: draft
as_of: "bump-bot@d0f25c8f47a181176821b0071967b26ff8adbb51"
---

Mirroring a script byte-identically from a sibling repo imports its provenance comments. bump-bot's .eval/lib/key-from-opencode-config.sh is mirrored from unbound-force/unbound-force, and the mirrored comment's references (design.md D3, EV-FR-007) resolve only inside the source repo — EV-FR-007 has zero matches in bump-bot, whose own evals design.md uses unnumbered decision bullets — so the reference dangles for every reader in the mirror. Either qualify upstream references with the owning repo/change before mirroring, or fix them at the source and re-mirror; the mirror repo's own convention of a header naming the upstream (\"after unbound-force/unbound-force's ...\" in .eval/run.sh and .eval/lib/pins.sh) is the resolvable alternative.
