---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-24T17:50:36Z
identity: openspec-20261224T175036-jay-flowers
tier: draft
as_of: "bump-bot@b92c984351e02a0588c27c7633be01738fd8870f"
---

bump-bot's second MODIFIED-delta archive (eval-key-helper-probe, PR #212) re-confirmed the PR #205 archive recipe and enables a cheaper verification path. When an archive PR's diff reports the change-directory moves at 100% similarity, the artifacts at the pre-move path openspec/changes/&lt;name&gt;/ are byte-identical to the archived copies at head, so a reviewer on a base checkout needs no head worktree: read the old-path files, reconstruct the head living spec as base plus diff, and verify the sync mechanically by matching line content hashes across delta and living spec (shared lines matched: the requirement prose and the JSONC, unparseable and tool-missing scenarios agree in both files). Verified clean: the delta's new contract — the broadened tool clause plus the "A tool can't run" scenario — matches the head living spec byte for byte in prose, order and scenarios; the Previously paragraph survives only in the archived delta (placement precedent now twice-established, carrying the #198 deferral forward as resolved practice); tasks.md is fully checked before the move; the dated archive directory matches the ten prior archives; and no tracked file references the vacated path.
