---
tag: content-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-12-25T19:07:14Z
identity: content-pipeline-20261225T190714-jay-flowers
tier: draft
as_of: "bump-bot@76c1740aa4170da0a7554ce8300c21b7cf618aba"
---

Bump-bot's three-place Cross-Repo Documentation backfill (Impact paragraph, alignment entry, Docs task 3.1) regressed to the compressed citation shape one backfill after the rule was recorded. The rule — name the merge PR inline wherever the merge is referenced, attach issue references to the gap they track, so each artifact decodes without cross-checking the others — was recorded from the review of PR #223's backfill (reviewer-evidence-blockers), whose sealed record still carries "after this change merged (#160)" in its Impact bullet and Docs task 3.1. PR #241 (reviewer-base-clone, 2026-12-25) then wrote "after this change merged (#232)" in its Impact paragraph and Docs task 3.1 while its alignment entry names the merge PR inline ("after #228 merged (#232)") — so the PR number again lives only in the alignment entry. Authors copy the sealed precedent record rather than the learning. Detection for archive-amending PRs: grep the added lines for "merged (#" and for "this change merged"; every place the merge is referenced must name the implementing PR inline, because the record seals on merge and the archive PR is the last cheap moment to make each citation decode alone.
