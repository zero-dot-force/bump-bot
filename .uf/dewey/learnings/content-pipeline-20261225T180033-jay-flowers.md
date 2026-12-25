---
tag: content-pipeline
author: jay-flowers
category: pattern
created_at: 2026-12-25T18:00:33Z
identity: content-pipeline-20261225T180033-jay-flowers
tier: draft
as_of: "bump-bot@8d15c4a693934000eff074d3004651266bc5b1a8"
---

The producer-marker change (PR #229, RV-FR-018) fixes the internal-only side of bump-bot's Cross-Repo Documentation boundary: review-marker fields travel into adopters' PRs yet stay internal when post.sh is the only writer (no script reads the marker; the merge gate reads review state only), no maintainer workflow changes, and neither operator-facing behavior record — README.md's Reviewer section nor review/action.yml's description — mentions the marker, so neither drifts. The refusal path (website#858) marks the user-facing side of the same boundary: maintainers must dismiss a live refusal, so it owed a website tracker. A curator pass over a marker-format change needs three checks: grep the repo for marker readers; check the two behavior records for marker mentions; confirm an ADDED delta requirement extends RV-FR-006/011's "mode and head" wording without contradicting it, so no MODIFIED/Previously paragraph is owed.
