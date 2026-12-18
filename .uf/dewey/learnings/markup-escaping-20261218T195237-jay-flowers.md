---
tag: markup-escaping
author: jay-flowers
category: gotcha
created_at: 2026-12-18T19:52:37Z
identity: markup-escaping-20261218T195237-jay-flowers
tier: draft
as_of: "bump-bot@f6b7e3e09449b4db05a83c3ac191966b81a5fa1b"
---

When escaping markdown fence openers in untrusted or model-shaped text, anchor the escaper on every line ending the renderer honors, not just \\n: CommonMark (cmark-gfm, GitHub) treats a lone carriage return (U+000D) as a line ending, so `\\r` followed by ``` opens a code fence that LF-anchored escaping misses. The blind spot replicates in tests — grep splits lines on \\n only, so a CR-bounded fence is invisible to a `^(```|~~~)`-style assertion; normalize CR/CRLF to LF before asserting (shell: `tr '\\r' '\\n'`). bump-bot's post.sh cell and code escapers collapse [\\r\\n] for exactly this reason; a fences escaper added for the summary anchored on (^|\\n) alone and shipped with a test that could not see the CR variant.
