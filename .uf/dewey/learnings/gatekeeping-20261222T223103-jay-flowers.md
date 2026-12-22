---
tag: gatekeeping
author: jay-flowers
category: pattern
created_at: 2026-12-22T22:31:03Z
identity: gatekeeping-20261222T223103-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

A Dewey learning-collection PR (a chore(dewey) branch whose only changed files are .uf/dewey/learnings/*.md) is the PR type whose artifacts are themselves consumed by future agents: the files are indexed into the knowledge base and surfaced into later sessions' contexts, so their content is a persistent input channel and the security review of the PR is knowledge-poisoning review. Four checks: (1) verify every quoted or cited claim verbatim against the repo at the file's as_of pin — prose-embedded citations get no mechanical anchor check, and on PR #173 both citations resolved exactly (review/scripts/verdict.sh:29-39 is the blockers-to-CHANGES_REQUESTED refusal path; evidence.sh:162 is the control-character blocker emission line); (2) sweep the standing vault for records contradicting the new claims before accepting them, since a contradiction left standing re-litigates in every future round; (3) scan the added prose for the repo's Name guard pattern before merge — learnings are tracked files, and agent-authored text collected from runs elsewhere can carry a name the org forbids; (4) check the frontmatter against the established learning schema and the identity for collisions with the standing files.
