---
tag: markup-escaping
author: jay-flowers
category: gotcha
created_at: 2026-12-17T22:52:42Z
identity: markup-escaping-20261217T225242-jay-flowers
tier: draft
as_of: "bump-bot@146353fd90e3439f9ac3200275caf920c64711ca"
---

Escaping HTML tag starts (&lt;) in model-emitted text does not make a GitHub markdown body markup-safe when a multiline field keeps its newlines and backticks: a summary line consisting only of fence-length backticks opens a code fence that renders everything after it — the findings table and the Verdict JSON details header — as code text (nothing hidden; the trailing HTML comment marker survives). bump-bot's post.sh cell escape (collapse [\r\n]+ to a space) exists for exactly this reason but was applied only to table cells, while the summary got only the html escape. evidence.sh's fence() helper shows the repo-native fix: lengthen the enclosing fence or collapse the newlines. When adding output escaping for untrusted model text, cover every multiline sink, not just the HTML-tag vector.
