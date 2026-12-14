---
tag: content-pipeline
author: jay-flowers
category: pattern
created_at: 2026-12-14T18:43:11Z
identity: content-pipeline-20261214T184311-jay-flowers
tier: draft
as_of: "bump-bot@b1e5e298df467b3a676a92ef016fc425c9344df2"
---

In bump-bot, a follow-up PR inside an already-documented OpenSpec change qualifies for the Curator's internal-only exemption when it touches only gate/script internals, the test harness, and spec scenario wording — even though the gate script IS the product. The operative check is whether any README-documented claim or gate/action.yml input becomes inaccurate, not whether product code changed. Observed on PR zero-dot-force/bump-bot#123 (gate-review-121, head 114a8e2, 2026-12-14): the read_api stderr-separation fix (gh warnings on a successful call no longer merge into the value read) and the MG-FR-002 read-back GIVEN clarification (\"with auto-merge off\") left README's gate-login row accurate — its two claims (\"only turns off auto-merge this login turned on\" and \"reads the enabler back, and if GitHub recorded anyone else it turns auto-merge off and fails the run\") already separate the leave-alone path (now pinned by the new \"leaves someone else's auto-merge on a ready PR\" test) from the enable-then-mismatch path the clarified GIVEN distinguishes. A spec-scenario disambiguation that converges the spec onto already-shipped README text needs no new docs/blog/tutorial issue; the change-level unbound-force/website tracker the PR body references (#660) stays the holder, and follow-up fixes that don't expand documented behavior don't expand it. Contrast with content-pipeline-20261209T195808, which blocks the path-list-only exemption for capability-declaring proposals: this follow-up declares no capability and invalidates no documented claim.
