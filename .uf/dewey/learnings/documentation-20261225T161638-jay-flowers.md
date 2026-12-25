---
tag: documentation
author: jay-flowers
category: gotcha
created_at: 2026-12-25T16:16:38Z
identity: documentation-20261225T161638-jay-flowers
tier: draft
as_of: "bump-bot@ff0e4d7d0f641241acae91a4c086a10e46cf2908"
---

A documentation claim about a sweep tool's failure blast radius — bump-bot's "The gate fails for that PR, and only that PR" / "The other PRs are still gated" — is a claim about the driver's loop structure, not just about the platform, so verify it against the implementation before fanning it out to every copy. gate.sh loops over PRs collecting per-PR failures (`gate_one "$pr" || failed+=("#$pr")`) and exits 1 with an aggregate error only at the end, so per-PR isolation holds; a driver written as a bare `set -e` abort-on-first-failure would falsify the same sentence while keeping every other claim true. When reviewing docs that state a failure scope, read the loop's error handling, and when writing such docs, derive the sentence from the loop rather than from adjacent prose.
