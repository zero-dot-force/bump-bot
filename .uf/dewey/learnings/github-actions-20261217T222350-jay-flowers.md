---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-17T22:23:50Z
identity: github-actions-20261217T222350-jay-flowers
tier: draft
as_of: "bump-bot@af001a6e7663a37f26ec5f7d2c495a78dd3682cb"
---

bump-bot's reusable-workflow classifier (review/scripts/evidence.sh) matches the PIN's sub-path shape only — ^\.github/workflows/[^/]+\.ya?ml$ — because uses: lines are parsed from the raw PR diff with no job or step context. Its single false positive is a composite action whose root directory is named like a workflow file (a repo directory .github/workflows/foo.yml containing action.yml, pinned owner/repo/.github/workflows/foo.yml@sha): it is labeled a reusable workflow and diffed whole-repository, which is failure-safe — the whole-repo diff is a strict superset of the action's subdirectory surface, so the reviewer only sees more. The remediation split matters: documenting the path-shape basis in a comment at the classifier is the maintainer-facing half and changes no reviewer behavior, while the emitted evidence note keeps its categorical "This is a reusable workflow" wording — the reviewer-facing half stays tracked in an open issue (#141) rather than being silently considered done. (Verified during PR #144 review; refines learning github-actions-20261217T195024, which states the matching path has "exactly one meaning" — the pathological directory-shaped action is the exception.)
