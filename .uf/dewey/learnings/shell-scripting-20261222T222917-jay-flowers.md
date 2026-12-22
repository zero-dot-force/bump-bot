---
tag: shell-scripting
author: jay-flowers
category: gotcha
created_at: 2026-12-22T22:29:17Z
identity: shell-scripting-20261222T222917-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

A bash `${VAR:?}` guard validates only the current shell's variable table, not the exported environment child processes read via $ENV. In a scrub script passing ENMAAS_KEY to perl's $ENV{ENMAAS_KEY}, a set-but-unexported variable passes `: \"${ENMAAS_KEY:?}\"` while perl reads undef: `s/\\Q$ENV{VAR}\\E/.../g` compiles an empty pattern that inserts the replacement at every character boundary (no warning is emitted without -w), and the verification pass's `index($_, undef)` coerces to an empty needle that matches every line. Export the variable inside the script right after the guard (`export ENMAAS_KEY`) so the validated value is the one children actually see.
