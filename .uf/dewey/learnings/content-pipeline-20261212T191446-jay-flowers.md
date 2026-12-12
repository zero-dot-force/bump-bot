---
tag: content-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-12-12T19:14:46Z
identity: content-pipeline-20261212T191446-jay-flowers
tier: draft
as_of: "bump-bot@b41b77ec17aa05c5784213a360af9331fa8ded11"
---

In a stacked OpenSpec PR stack (spec PR below, implementing PR above), docs items discovered by the implementing stream's review after the spec artifacts were written land in that stream's open issues, while the spec PR's docs-pass task keeps enumerating doc scope from the spec's own decisions only. The stream issues are the temporary tracker — they close independently of the spec; tasks.md is the durable enumeration that archives with the change and that later re-review rounds verify against. Rule: when a stacked stream surfaces a user-facing runtime constraint or behavior item (runner OS from a pinned-tool install, auto-merge staying armed between hourly runs), route it into the spec's docs-pass task enumeration — one clause — or record there which issue numbers carry it; learning content-pipeline-20261211T215808 prescribes this routing fix-side, and it applies re-review-side too. Curator severity discrimination: tracked-but-unrouted is LOW (advisory routing; the content pipeline is not missing anything); an item in neither the docs task nor any open issue is MEDIUM (missing documentation task). Detection: list the repo's open issues fresh each round — the bump-bot tracker family is title-prefixed but unlabeled, so duplicate checks keyword-search rather than filter by label — then diff the docs-pass task's enumeration against the stacked stream's surfaced constraint set, not against the spec's own decisions alone. Observed: bump-bot gate-app-token round 6 (zero-dot-force/bump-bot#66, head 5edfe40a, 2026-12-12) — task 3.1 absorbed every round-5 item but left bump-bot#92/#99 (Linux-only runner platform from #67's yq-pin fix) and bump-bot#97 (auto-merge armed between hourly runs) unrouted.
