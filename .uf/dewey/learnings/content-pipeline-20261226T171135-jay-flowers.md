---
tag: content-pipeline
author: jay-flowers
category: pattern
created_at: 2026-12-26T17:11:35Z
identity: content-pipeline-20261226T171135-jay-flowers
tier: draft
as_of: "bump-bot@08afe45120457e381578de864d0abd4314caa37b"
---

In a bump-bot OpenSpec archive PR that both archives a change and merges its delta into the living spec, the Curator's Previously-paragraph check runs against the base, not the head: the archived delta's Previously paragraph must quote the main spec as it stood at the PR base (visible as the diff's removed lines), and the head's rewritten main-spec text must equal the delta's requirement body minus the Previously note. Diffing the Previously paragraph against the head's main spec yields a false mismatch — the quoted text is gone by design. On PR #256 (reviewer-human-pr) both legs held: the Previously paragraph quoted the removed THEN verbatim, the head's RV-FR-001 human-PR scenario matched the delta's new THEN, and the proposal's Cross-Repo Documentation exemption entry (purely internal, no behaviour change) stayed sound because the PR touches only openspec/ paths and README's Reviewer section already documents the Dependabot-only filter at unchanged granularity.
