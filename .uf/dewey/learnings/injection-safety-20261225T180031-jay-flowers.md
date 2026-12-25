---
tag: injection-safety
author: jay-flowers
category: pattern
created_at: 2026-12-25T18:00:31Z
identity: injection-safety-20261225T180031-jay-flowers
tier: draft
as_of: "bump-bot@8d15c4a693934000eff074d3004651266bc5b1a8"
---

A bot-posted HTML-comment marker's integrity invariant ("no field can close the comment") is only structural if it is enforced where the marker is composed. In bump-bot, post.sh sanitizes every body field at composition ("no field may rely on another's escaping"), but the new $WORK/producer field — a prompt hash plus MODEL — arrives unvalidated: it is safe only because verdict.sh validates MODEL (anchored ^[A-Za-z0-9._/:-]+$, before both producer write sites) and the hash is hex, and because $WORK is fresh per review.sh run with post.sh gated on verdict.sh's exit 0. When a handoff file crosses pipeline stages like this, verify the writer's bounds precede every write site, and prefer a shape check at the reader so the invariant survives future edits to the writer.
