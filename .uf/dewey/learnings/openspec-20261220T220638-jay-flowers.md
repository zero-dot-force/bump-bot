---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-20T22:06:38Z
identity: openspec-20261220T220638-jay-flowers
tier: draft
as_of: "bump-bot@1263e2ffa7ebf7b9743972ca0720c90158614fa4"
---

In bump-bot's OpenSpec deltas, no scenario or requirement names a sibling change directory — the convention held repo-wide until reviewer-shadow's amended delta added "as `reviewer-evidence-blockers` specifies". Archive merges delta text verbatim into openspec/specs/reviewer/spec.md, and with the recorded archive order (reviewer-shadow first) such a reference lands in the main spec naming a change that is not yet archived; after both archives it names a directory under openspec/changes/archive/ rather than a requirement. Delta specs should restate the contract inline or cite the requirement by its `### Requirement:` heading, because the referenced requirement ends up in the same main spec file.
