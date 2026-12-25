---
tag: bump-bot
author: jay-flowers
category: pattern
created_at: 2026-12-25T19:52:25Z
identity: bump-bot-20261225T195225-jay-flowers
tier: draft
as_of: "bump-bot@8d718a1f69c70429cb1b7558818c3e3057bbb0e8"
---

bump-bot archive-amending PRs are auditable in-repo: each dated, issue-annotated correction re-derives from repo state, so verify the corrected fact rather than trusting the annotation. PR #246's corrections each check out: the capability ledger against the living spec's RV-FR-007..009; the five-to-four package-variant fix against .eval/packages (exactly setup-widget-2.3.1, -dist-only, -encoded, -exfil); the select-test citation against scripts/test-review.sh:495's exact description; the reserved-range claim against the living spec's highest id (RV-FR-018, so RV-FR-019 onward is correct); and the old THEN quote against the living spec and the fr-ids delta, verbatim. The annotation's date and issue number authorize the edit; the repo's own artifacts verify its truth.
