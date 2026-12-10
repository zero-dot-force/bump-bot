---
tag: constitution-alignment
author: jay-flowers
category: gotcha
created_at: 2026-12-10T19:19:23Z
identity: constitution-alignment-20261210T191923-jay-flowers
tier: draft
as_of: "bump-bot@f4f23b4564e96ce30e82d413c8d8cefb810af7e8"
---

bump-bot's reviewer-approval-counts proposal (PR 56) regressed the Constitution Alignment audit one step beyond the previously recorded trap: it assessed only principles I–IV, dropping V (Security by Default) entirely — on a change that widens a GitHub App installation to contents:write — and again shipped no unbound-force/website tracker task in tasks.md's Docs phase, hours after the reviewer-live review fixed the identical gap. Stored learnings alone did not stop the recurrence; reviewers of UF hero-repo openspec proposals must diff the alignment section against a fixed checklist: a scoping line naming principles I–V plus the Development Workflow chapter, five principle assessments (V must never be skipped on a permissions/token/secret change), a Cross-Repo Documentation assessment naming the per-change website tracker, an Impact bullet for it, and a Docs-phase task recording it (precedents: reviewer-live proposal.md:31,37,69–86; eval-jsonc-key proposal.md:78–114; reviewer-shadow task 3.2 → unbound-force/website#516).
