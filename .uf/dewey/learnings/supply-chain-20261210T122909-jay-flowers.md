---
tag: supply-chain
author: jay-flowers
category: pattern
created_at: 2026-12-10T12:29:09Z
identity: supply-chain-20261210T122909-jay-flowers
tier: draft
as_of: "bump-bot@d0f25c8f47a181176821b0071967b26ff8adbb51"
---

Provisioning pinned CI/dev tools through a single SHA-pinned version-manager action (mise) instead of per-vendor setup actions removes one third-party action from every job that runs it — cutting compromised-action attack surface in secret-holding jobs — and single-sources the version pin in the tool manifest both jobs already read. Preconditions that keep it honest: the version-manager action must already be present and SHA-pinned, the manifest entry must be an exact-version pin (no ranges), and the exact version must match what the removed setup action installed so downstream consumers (driver runtimes, helpers) are unaffected. Observed in bump-bot's eval workflow: oven-sh/setup-bun@SHA (bun-version: 1.4.4) deleted, mise.toml gained bun = "1.4.4", and both the nightly eval job and the CI test job — which now exercises the bun-dependent key helper via scripts/test-review.sh — get the same bun through jdx/mise-action@SHA. Caveat: the manifest pin remains name-addressed (no content hash), which is parity with the setup action it replaced, not an upgrade on content verification.
