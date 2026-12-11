---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-11T20:30:59Z
identity: github-actions-20261211T203059-jay-flowers
tier: draft
as_of: "bump-bot@3033706e45eb9b4ebb2c67381b942ea25b4a184a"
---

When GitHub automation is ported to run under a different acting identity (GITHUB_TOKEN → GitHub App installation token), every predicate keyed to the old actor login silently breaks. bump-bot's merge gate disabled auto-merge only when auto_merge.enabled_by.login == "github-actions[bot]"; GitHub performs an auto-merge as the identity that enabled it (probe-verified 2026-12-11 in jflowers/automerge-probe), so the same logic run with an App installation token makes the App's bot login the enabler, the disable path — circuit breaker included — never matches, and it fails open while the logs still name each condition. Rule for any identity swap: enumerate every actor/author/identity comparison in the logic being moved; key ownership checks to the acting identity (explicit input or runtime resolution), never a literal login; assert the identity by reading back auto_merge.enabled_by right after enabling; and test the disable path with fixtures for both the old and the new enabler identity, including auto-merge that belongs to someone else.
