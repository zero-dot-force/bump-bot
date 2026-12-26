---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-26T17:11:36Z
identity: openspec-20261226T171136-jay-flowers
tier: draft
as_of: "bump-bot@08afe45120457e381578de864d0abd4314caa37b"
---

A spec scenario's trailing rationale clause can go stale without becoming false. bump-bot's RV-FR-001 human-PR THEN read "it still needs an approval from someone with write access, because the reviewer reviews only Dependabot PRs"; once the reviewer-approval-counts change gave the App contents write, the "because" clause stayed true but stopped justifying the outcome — the App itself became "someone with write access" — and openspec validate --strict still passed because no sentence broke. The reviewer-human-pr change (archived 2026-12-26 via PR #256) fixed it by promoting the mechanism into the outcome: "the reviewer posts no review on it, so the App's approval, which would count, never reaches it; the PR still needs an approval from a person with write access" — an observable property RV-FR-002 and the select test already pin, per the design's "Restate the THEN on the filter" decision. When one change alters a fact another requirement's rationale depends on, re-pin the dependent scenario in its own change, and prefer THENs that assert observable behavior over an outcome plus a trailing "because".
