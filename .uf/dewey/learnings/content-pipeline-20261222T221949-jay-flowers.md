---
tag: content-pipeline
author: jay-flowers
category: pattern
created_at: 2026-12-22T22:19:49Z
identity: content-pipeline-20261222T221949-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

A bump-bot docs-backlog PR (docs/* branch, no spec artifacts) has no tasks.md docs-pass, so the Curator scope check is the PR's issue list diffed against the repo's open-issue inventory around each behavior it documents, plus a fact-check of every changed doc claim against the implementing script — README.md and the action description are the repo's only behavior record (no CHANGELOG, no docs/). On PR #171 the five closed issues (#156, #147, #142, #22, #18) were the operator-docs half of the reviewer's refusal-behavior drift; the cross-repo half stays correctly open in #160/#162, and the website repo's open bump-bot issues cover only the gate (#660/#661/#662). Closing the in-repo half must not read as retiring the cross-repo half: verify sibling tracker issues for the same behavior remain open and are not linked-to-close, and confirm changed claims verbatim against code (review/scripts/verdict.sh:29-39 and evidence.sh:162 for the refusal semantics).
