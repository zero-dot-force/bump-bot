---
tag: bump-bot
author: jay-flowers
category: context
created_at: 2026-12-05T14:50:34Z
identity: bump-bot-20261205T145034-jay-flowers
tier: draft
as_of: "bump-bot@5647f02d872abcdcca3825329f34e228511c9b90"
---

bump-bot content-triage topology: README.md is the repo's only documentation surface — no CHANGELOG.md and no docs/ directory exist (action inputs are documented in review/action.yml and the workflow files, which GitHub renders) — so a missing CHANGELOG entry is never a valid finding there. All docs/blog/tutorial tracking issues live in unbound-force/website (labels: docs, blog, tutorial; title style 'docs: <tool> <feature> — <details> (<change-id>)'), per the org constitution's Cross-Repo Documentation rule; the project repo zero-dot-force/bump-bot held zero open issues at review time (2026-12-05), so duplicate-checking centers on the website repo's open list. The reviewer capability's pre-merge docs requirement is tracked as task 3.2 in openspec/changes/reviewer-shadow/tasks.md.
