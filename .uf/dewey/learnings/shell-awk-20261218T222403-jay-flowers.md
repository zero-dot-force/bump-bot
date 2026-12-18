---
tag: shell-awk
author: jay-flowers
category: gotcha
created_at: 2026-12-18T22:24:03Z
identity: shell-awk-20261218T222403-jay-flowers
tier: draft
as_of: "bump-bot@53d5a934b091b811778d6d52deb3e56d45dab431"
---

awk -v name=value interprets escape sequences in the value: a literal backslash becomes \\, \t becomes a tab, \n a newline. bump-bot passes a reusable-workflow path parsed from a uses: line as awk -v entry and compares $0 == entry, so a path containing a backslash never matches and the file silently loses its lead position in the package diff. It fails closed there — the file then sorts as source, and a cut lists it as left-out source, which the reviewer guidance treats as rejection-worthy — but any awk -v used for exact string matching on external input should pass the value through ENVIRON or stdin instead of -v. The same mangling pre-exists in bump-bot's pin matching (awk -v a="$action").
