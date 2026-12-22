---
tag: bump-bot
author: jay-flowers
category: gotcha
created_at: 2026-12-22T22:19:48Z
identity: bump-bot-20261222T221948-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

bump-bot's merge gate has two deployments with different event coverage, and documentation claims about gate promptness must name which one they mean. The in-repo caller (consumers of merge-gate.yml, per README \"Use it with GITHUB_TOKEN\") wires `pull_request_review: types: [submitted, dismissed]`, so a review dismissal starts a gate run at once. The central App-token deployment (\"Run it with an App token\", used for bump-bot's own repos from the dependency-ops repo) runs hourly from a different repository, and a target-repo review event can never start a workflow in the gating repo — the dismissal is only acted on by the next hourly run. So a sentence like \"a dismissal starts a gate run\" is true only of the in-repo gate; for centrally gated repos the gate's documented bound applies (\"a PR can stay armed for up to an hour after a condition stops holding\"). Verified against merge-gate.yml's caller-trigger comment and README's two gate sections.
