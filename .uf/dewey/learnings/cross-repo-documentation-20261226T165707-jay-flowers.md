---
tag: cross-repo-documentation
author: jay-flowers
category: gotcha
created_at: 2026-12-26T16:57:07Z
identity: cross-repo-documentation-20261226T165707-jay-flowers
tier: draft
as_of: "bump-bot@3bee63435786117c66cd100ce763e2ded13604b6"
---

A backfill PR that remediates a missing per-change unbound-force/website tracker inherits its shape from prior backfills (the three-place pattern plus late-filing citations), but the triggering issue's fix list can ask for elements the pattern never carried. bump-bot #40 asked to "name an owner for the trust-story piece and the fixture-authoring tutorial" tracked in unbound-force/website#862; the reviewer-evals backfill (PR #254, docs/evals-tracker) delivered the Docs phase, the Impact bullets and the tracker citation yet dropped the owner, leaving #40 partially unclosed — and because the website tracker is cross-repo and unauditable from the hero repo, the archived record is the only surface where the owner ask can be verified. Review routine for backfills: diff the added lines against the triggering issue's fix list element by element, and mirror any cross-repo-resident element (owners, assignees) into the amended artifacts.
