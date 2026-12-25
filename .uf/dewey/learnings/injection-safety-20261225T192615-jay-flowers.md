---
tag: injection-safety
author: jay-flowers
category: pattern
created_at: 2026-12-25T19:26:15Z
identity: injection-safety-20261225T192615-jay-flowers
tier: draft
as_of: "bump-bot@1652b05720c261de3a47c5db11a6facf3988ab28"
---

A reader-side shape check whose reason to exist is surviving writer drift should accept exactly the writer's output language, not a superset. bump-bot's post.sh (PR #243, following the injection-safety-20261225 learning) validates $WORK/producer with `^prompt=(none|[0-9a-f]{12})(\ model=[A-Za-z0-9._/:-]+)?$` before it enters the review's HTML-comment marker: the charset half of the invariant holds (no accepted string can close the comment), but the optional model group applies to the `none` alternative too, so `prompt=none model=m` — a shape verdict.sh never writes and RV-FR-018 forbids for refusals — passes. If the writer ever drifts onto that shape, the misshapen marker posts silently, defeating the check's own stated purpose ("however verdict.sh changes"). Pairing constraints (refusal ⇒ no model field) belong in the same regex as charset constraints whenever the check is the drift defense: `^prompt=(none|[0-9a-f]{12}( model=[A-Za-z0-9._/:-]+)?)$`.
