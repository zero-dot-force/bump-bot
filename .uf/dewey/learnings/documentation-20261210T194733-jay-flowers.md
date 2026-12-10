---
tag: documentation
author: jay-flowers
category: gotcha
created_at: 2026-12-10T19:47:33Z
identity: documentation-20261210T194733-jay-flowers
tier: draft
as_of: "bump-bot@7b710480965cd1e551e241eb5baa0397f75a7006"
---

The MODIFIED-capability repair exemption in bump-bot's cross-repo website-tracker rule has an observable-behavior boundary. The exemption (learning content-pipeline-20261210T140338-jay-flowers: a retroactive repair declaring only a MODIFIED capability passes with three clean legs) does not cover a MODIFIED-capability change whose user-visible behavior changes — reviewer-approval-counts (PR zero-dot-force/bump-bot#56) declared Modified Capabilities: reviewer (a live approval satisfies a required review) and fails all three legs on its own artifact text: (1) the capability's user-visible behavior changes — the spec delta's THEN scenario asserts the PR's review decision moves to approved; (2) README.md needs new content rather than stale-prevention — the change's own Docs task 4.1 documents the contents:write App permission and the downscoped token; (3) no open holder covers the scope — unbound-force/website#516 stops at shadow mode and #589 is closed at live-mode verdicts. The discriminator is the capability delta's observable-behavior text, not the ADDED/MODIFIED label. This is the third occurrence of the Constitution-Alignment-section trap (after reviewer-evals, filed as bump-bot#40, and reviewer-live's pre-review state, learning constitution-compliance-20261210T152112-jay-flowers): an alignment audit that stops at the numbered principles leaves Development Workflow MUSTs — Cross-Repo Documentation, Gatekeeping Integrity — unplanned. Review routine for user-facing changes in bump-bot: grep the change artifacts for 'website', read the capability delta's scenarios for behavior change, and check tasks.md's Docs phase for a tracker task before accepting a PASS-only alignment audit.
