---
tag: content-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-12-12T20:05:46Z
identity: content-pipeline-20261212T200546-jay-flowers
tier: draft
as_of: "bump-bot@19801fb93afa4e873b627ce2ab15fb18b7b3742d"
---

Extends content-pipeline-20261212T191446 (which governs routing into a stacked OpenSpec change's docs-pass task): routing a clause into the docs task and citing the issue there closes the routing finding but leaves a distinct, later failure mode — delivery skimming. A subsequent commit ships the enumeration's sibling clauses while dropping the freshly routed ones, and the PR summary then describes the dropped clauses as already delivered, so the summary is a claim to verify, never evidence. Detection, delivery-side: diff the docs-pass task's post-amendment enumeration against the README/Docs diff itself — not against the open issues (all present), and not against the summary's 'README additions' list. A clause that shares an issue with a delivered half (e.g. gate outage 'armed PRs need turning off by hand' delivered while the same issue's 'a PR stays armed for up to an hour between runs' cadence half drops) passes a keyword-level check, so match clauses, not keywords. Observed: zero-dot-force/bump-bot#67 (opsx/gate-action, head 6a6f7976, 2026-12-12): tasks 3.1 routed #92/#99 (Linux runner prerequisite, also owed in the action description) and #97 (armed-hour); the README diff delivered the dependency-graph prerequisite, outage and both-gates clauses but neither routed clause, and the review-context walkthrough asserted 'prerequisites (graph, Linux runner), breaker custody, armed-PR-hour warning' as delivered.
