---
tag: cross-repo-documentation
author: jay-flowers
category: gotcha
created_at: 2026-12-10T19:47:30Z
identity: cross-repo-documentation-20261210T194730-jay-flowers
tier: draft
as_of: "bump-bot@7b710480965cd1e551e241eb5baa0397f75a7006"
---

Confirms and tightens three prior learnings (constitution-compliance-20261210T152112, content-pipeline-20261210T152114, content-pipeline-20261209T195808): the missing per-change unbound-force/website tracker recurred on 2026-12-10 in bump-bot's reviewer-approval-counts change — the third reviewer change to omit it even though the convention was codified by reviewer-live's explicit 'Development Workflow: Cross-Repo Documentation / PASS' alignment entry and Docs task 3.2 citing #589. Two false-comfort signals failed to catch it: the proposal HAD a Docs phase (README-only, mirroring reviewer-live's initial state) and a populated 'Changes outside this repo' Impact list (App settings, dependency-ops, README) that still omitted the website repo. Applicability is also broader than 'capability-declaring': a change whose subject is an adopter's security posture — widening an installed App from contents: read to contents: write so its approvals count toward required reviews — triggers the tracker MUST a fortiori, because the website story is how adopters learn the new least-privilege shape. Review checklist for bump-bot/OpenSpec changes: grep the change artifacts for 'website', verify the Docs phase names a per-change tracker, and verify the alignment section carries a Development Workflow entry — a principles-only audit (here I-IV, not even I-V) is the documented tell.
