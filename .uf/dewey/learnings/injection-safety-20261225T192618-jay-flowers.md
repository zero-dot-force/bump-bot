---
tag: injection-safety
author: jay-flowers
category: gotcha
created_at: 2026-12-25T19:26:18Z
identity: injection-safety-20261225T192618-jay-flowers
tier: draft
as_of: "bump-bot@1652b05720c261de3a47c5db11a6facf3988ab28"
---

A reader-side validation whose comment claims to check "the shape the writer writes" must pin field combinations, not just per-field alphabets. bump-bot's post.sh producer regex accepts `prompt=none model=X` — a combination the writer never emits and the spec forbids for refusals — because the optional ` model=` group sits outside the `(none|[0-9a-f]{12})` alternation instead of nested inside the hash branch (`^prompt=(none|[0-9a-f]{12}( model=[...]+)?)$`). Per-field charsets alone leave combination holes that the comments describe as exactness but the regex does not enforce; the hole sits exactly where the spec is most explicit (refusal carries no model=).
