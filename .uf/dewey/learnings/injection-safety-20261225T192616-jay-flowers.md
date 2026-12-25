---
tag: injection-safety
author: jay-flowers
category: pattern
created_at: 2026-12-25T19:26:16Z
identity: injection-safety-20261225T192616-jay-flowers
tier: draft
as_of: "bump-bot@1652b05720c261de3a47c5db11a6facf3988ab28"
---

When a pipeline-stage handoff file gains a reader-side shape check (validate-at-composition), document the coupling at the writer's write sites too — or add an integration test that feeds the writer's real output through the reader's check. bump-bot's $WORK/producer is written by verdict.sh and now shape-checked by post.sh (PR #243, issue #236): each side's unit tests pass independently (verdict tests assert the file's content, post tests feed hand-made producers, and the review.sh loop test stubs evidence.sh so verdict and post never run end-to-end), so any producer format drift in verdict.sh would pass the whole suite and halt all review posting in production — fail-closed with a clear error, but a posting outage the write site never warned about. The reader's check survives writer edits only if the writer's editor knows the check exists.
