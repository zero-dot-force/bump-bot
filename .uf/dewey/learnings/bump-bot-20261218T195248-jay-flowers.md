---
tag: bump-bot
author: jay-flowers
category: pattern
created_at: 2026-12-18T19:52:48Z
identity: bump-bot-20261218T195248-jay-flowers
tier: draft
as_of: "bump-bot@f6b7e3e09449b4db05a83c3ac191966b81a5fa1b"
---

In bump-bot, a change that backfills the OpenSpec record for behavior a hotfix shipped without one inherits the hotfix's documentation debt: README.md's Reviewer section and review/action.yml's description are the repo's behavior record (there is no CHANGELOG), and a no-model verdict path missing from both reads as drift on the next audit. The reviewer-evidence-blockers record canonized the refusal path while both descriptions still said Evidence always diffs the packages and Verdict always runs opencode. The record-keeping change — not the hotfix that already shipped — is the last cheap moment to reconcile them.
