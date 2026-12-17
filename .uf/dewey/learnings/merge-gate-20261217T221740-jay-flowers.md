---
tag: merge-gate
author: jay-flowers
category: gotcha
created_at: 2026-12-17T22:17:40Z
identity: merge-gate-20261217T221740-jay-flowers
tier: draft
as_of: "bump-bot@af001a6e7663a37f26ec5f7d2c495a78dd3682cb"
---

bump-bot's merge gate keys its review condition to the reviewer's identity: gate/scripts/facts.sh counts only the reviewer login's APPROVED/CHANGES_REQUESTED/DISMISSED reviews and requires the latest to be an approval of the head, so after a maintainer dismisses the bot's rejection their own approval can never re-arm auto-merge — the override procedure necessarily ends in a manual merge, and override wording that stops at "dismiss the review" reads as if the gate will then merge the PR. The override procedure is also duplicated beyond the README: the rejection lead that review/scripts/post.sh posts on every live rejection tells maintainers only to dismiss, and the dependency-ops README carries the same phrasing. When correcting gate-override documentation, verify the procedure against the gate script's identity-keyed checks and fan the corrected wording out to every copy of the guidance.
