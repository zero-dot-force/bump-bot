---
tag: ci-toolchain
author: jay-flowers
category: pattern
created_at: 2026-12-10T12:29:16Z
identity: ci-toolchain-20261210T122916-jay-flowers
tier: draft
as_of: "bump-bot@d0f25c8f47a181176821b0071967b26ff8adbb51"
---

With mise.toml plus a SHA-pinned jdx/mise-action in every workflow, one file pins the toolchain for local dev, PR CI, and schedule-only jobs alike, so removing a dedicated setup-* action in favor of the mise pin is safe — provided the replaced version is byte-identical and the scheduled job uses the same mise-action (verified in bump-bot: eval.yml:43 and ci.yml:20 share the same SHA, bun moved to mise.toml at the same 1.4.4). A green PR `test` job that uses the same mise-action empirically verifies the shared install mechanism (bun@1.4.4 + Bun.JSONC.parse + jq chain). But it cannot exercise the scheduled job itself — secret-isolated workflows that by design never run on pull_requests ship unverified until the next cron fires — so review the provisioning order statically and run a post-merge workflow_dispatch smoke run for a schedule-only job's toolchain changes.
