---
tag: cross-repo-documentation
author: jay-flowers
category: pattern
created_at: 2026-12-25T19:26:22Z
identity: cross-repo-documentation-20261225T192622-jay-flowers
tier: draft
as_of: "bump-bot@1652b05720c261de3a47c5db11a6facf3988ab28"
---

When a follow-up PR documents previously internal-only review-body output in bump-bot's operator-facing behavior records (README.md's Reviewer section, review/action.yml's description) and adds a maintainer workflow that reads it, the internal-only exemption recorded for the producing change no longer covers the documenting change: the Cross-Repo Documentation tracker-or-exemption assessment must be re-run for the documenting PR, checked against whether the website's reviewer docs (the #516 lineage: #516 shadow, #589 live, #858 refusal, #700 approvals) describe that behavior at the same granularity. Observed on PR #243 / issue #240: PR #229's review marker was recorded internal-only (learning content-pipeline-20261225T180033) on three legs — no script reads the marker, no maintainer workflow changes, neither behavior record mentions it — and #240-style documentation removes the last two by design, flipping the marker to the user-facing side of the boundary without a website tracker or a recorded exemption basis.
