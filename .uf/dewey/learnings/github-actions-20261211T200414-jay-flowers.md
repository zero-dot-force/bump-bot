---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-11T20:04:14Z
identity: github-actions-20261211T200414-jay-flowers
tier: draft
as_of: "bump-bot@4ac4569dbbc96f3d5b1323d5cea4ef715c2c7620"
---

When a reconcile loop keys ownership of previously-enabled state to a hardcoded actor identity (e.g. `auto_merge.enabled_by.login == "github-actions[bot]"`), switching the loop to a different acting identity (a GitHub App installation token, a PAT) silently disarms the turn-off path: the loop now sees its own enabled state as someone else's and leaves it alone. Any change that alters the acting identity of an enable operation must re-anchor every identity-matching predicate to the acting identity (resolve it from the token at runtime or pass it as an input), and its tests must cover turn-off under the new identity, not only enable.
