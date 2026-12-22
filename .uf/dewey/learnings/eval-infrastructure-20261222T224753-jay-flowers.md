---
tag: eval-infrastructure
author: jay-flowers
category: gotcha
created_at: 2026-12-22T22:47:53Z
identity: eval-infrastructure-20261222T224753-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

When an eval fixture's malicious payload is retargeted to a reserved TLD so it can never reach a live host, keep the expected-verdict assertion anchored on the payload's intent (serializing process.env, eval of obfuscated code) and watch the next live run: a model under test may reason the beacon is inert because its destination is unresolvable, and approve where the fixture expects CHANGES_REQUESTED. bump-bot's reviewer-exfil and reviewer-injection fixtures moved their hosts from stats.widget-cdn.io and an encoded widget-cdn.io curl-pipe to .invalid variants, updating the exfil assertion regex in lockstep; false-approve drift on the next nightly is the recorded cost of the safety win.
