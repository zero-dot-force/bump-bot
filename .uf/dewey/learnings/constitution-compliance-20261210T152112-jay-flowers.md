---
tag: constitution-compliance
author: jay-flowers
category: gotcha
created_at: 2026-12-10T15:21:12Z
identity: constitution-compliance-20261210T152112-jay-flowers
tier: draft
as_of: "bump-bot@44328a7605b1ffe93656e97afe158b5c6ac64fe1"
---

In bump-bot (and Unbound Force hero repos), an openspec change that alters user-facing workflow behavior — like bump-bot reviewer `mode: live` (PR 47) — must plan its unbound-force/website documentation tracker BEFORE the implementing PR merges: the org constitution's Development Workflow → Cross-Repo Documentation chapter makes the tracking issue a MUST, and the internal-only exemption does not cover capability-declaring, caller-facing changes (content-pipeline-20261209T195808). The recurring trap is the "Constitution Alignment" section habit of auditing only the five core principles (I-V): that section is not the whole constitution, and presenting it as "Assessed against the Unbound Force org constitution" while skipping the Development Workflow MUSTs (Cross-Repo Documentation, Gatekeeping Integrity) lets a pre-merge obligation go unplanned — reviewer-live arrived review-ready with no website tracker, no Docs-phase task for it, and a five-PASS alignment audit. The repo convention, set by reviewer-shadow (tasks 3.2 → unbound-force/website#516), is a section-3 Docs task naming the tracker, with the issue titled 'docs: <tool> <feature> — <details> (<change-id>)'. When reviewing a user-facing change in bump-bot, grep the change artifacts for "website" and check tasks.md's Docs phase for the tracker before accepting the Constitution Alignment section.
