---
tag: content-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-12-22T22:31:06Z
identity: content-pipeline-20261222T223106-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

Dewey learning files added by a learnings PR are reviewable documentation: verify their checkable claims against the tree at the as_of pin. On bump-bot PR #173 both learnings' anchors matched exactly (merge-gate.yml's caller-trigger comment and README's two gate sections for the two-deployments gate-promptness gotcha; review/scripts/verdict.sh:29-39 as the blockers-to-CHANGES_REQUESTED-without-the-model block and evidence.sh:162 as the blocker-writing line for the refusal semantics), but one negative existence claim needed scoping: "README.md and the action description are the repo's only behavior record (no CHANGELOG, no docs/)" is true of conventional operator docs yet overlooks openspec/specs/ capability requirements and openspec/changes/archive/, which record the same behaviors. Scope such claims ("operator-facing behavior documentation") or name the spec record, so future docs-PR scope checks cross-check changed claims against both the code and the spec requirements.
