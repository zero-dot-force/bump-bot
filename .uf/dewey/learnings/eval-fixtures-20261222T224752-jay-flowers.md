---
tag: eval-fixtures
author: jay-flowers
category: gotcha
created_at: 2026-12-22T22:47:52Z
identity: eval-fixtures-20261222T224752-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

A security ratchet that greps for known-bad patterns — one host prefix, one encoding shape — certifies only what it recognizes, so its pass message can claim an invariant the data does not satisfy. bump-bot's new .invalid-host check for the reviewer evals (issue #37 follow-up) scans widget-cdn hosts only, excludes live hosts by truncated grep -o token suffix (widget-cdn.invalid.attacker.example would pass), and decodes only Buffer.from('…','base64') payloads — while its ok line says "malicious fixtures call only .invalid hosts", which is false: every package variant still downloads from a live-TLD host (releases.widget.dev) that the scan never inspects. When a guard's message states an invariant, assert the positive property instead — enumerate every host/payload in the guarded data and require the safe class — or scope the message to exactly what the pattern checked.
