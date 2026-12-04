---
tag: input-validation
author: jay-flowers
category: gotcha
created_at: 2026-12-04T20:26:56Z
identity: input-validation-20261204T202656-jay-flowers
tier: draft
as_of: "bump-bot@31fa9e7151788dbac06683ebc920ceef2fdb7a9c"
---

Composite-action inputs interpolated into jq programs via string interpolation (e.g. --jq "[.[] | select(.user.login == \"$REVIEWER\")]") break or redirect the program on any quote or backslash in the input. jq's --arg exists for exactly this: pass the value as a parameter and reference it as $name inside the program. When a script already validates one input with a strict regex (bump-bot's verdict.sh validates MODEL against ^[A-Za-z0-9._/:-]+$ before use), apply the same hygiene to every sibling input that reaches jq, shell arguments, or API paths — the validated one is the precedent, not the exception.
