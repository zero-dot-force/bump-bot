---
tag: markdown-escaping
author: jay-flowers
category: pattern
created_at: 2026-12-20T22:06:37Z
identity: markdown-escaping-20261220T220637-jay-flowers
tier: draft
as_of: "bump-bot@1263e2ffa7ebf7b9743972ca0720c90158614fa4"
---

When a markdown escaper must preserve a field's line structure (so collapsing [\r\n]+ to a space is not an option), normalize CRLF and lone CR to LF as the escaper's first stage, so a single \n-anchored line regex covers every line ending the renderer honors: CommonMark/GFM treats LF, CRLF, and a lone CR as line endings, so a CR followed by ``` opens a code fence that an (^|\n)-anchored escaper never sees. Asymmetry verified in bump-bot's post.sh: a CRLF-terminated line was already anchored by its \n, so the lone CR is the actual hole — normalize both anyway so the invariant does not depend on that subtlety. Fields that may be flattened (table cells, code spans) can keep collapsing [\r\n]+ instead.
