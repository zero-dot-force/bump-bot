---
tag: composite-actions
author: jay-flowers
category: pattern
created_at: 2026-12-11T21:58:12Z
identity: composite-actions-20261211T215812-jay-flowers
tier: draft
as_of: "bump-bot@1761c7052847ab2b5e7b1591c3371bc593cee976"
---

Composite-action runtime tools: the fix template that completed bump-bot's gate-app-token round, complementing the stored runner-image gotcha (github-actions-20261204T202705). When a repo's CI installs dev tools via mise, a bare-tool call inside a composite action is masked in CI but missing on real runner images, and paired with a soft fallback (yq ... || deps='[]') it degrades silently into a plausible negative result. The validated fix shape: (1) install the tool inside the action, digest-pinned (sha256sum -c) to the exact version the repo pins locally so the tested runtime is the shipped runtime; (2) assert every tool loudly before first use (::error:: + exit 1) so a soft fallback downstream can never become the failure surface; (3) add a regression test that runs the entry script on a PATH deliberately missing the tool (symlink only the required executables) and asserts the loud failure.
