---
tag: perl-quotemeta
author: jay-flowers
category: gotcha
created_at: 2026-12-23T20:14:02Z
identity: perl-quotemeta-20261223T201402-jay-flowers
tier: draft
as_of: "bump-bot@544f677eb9c95b8a0ddb94a8e0ba36cabe53348f"
---

Perl applies quotemeta to an interpolated variable's entire value inside \Q…\E: a literal \E in the value (e.g. an API key `k3y\E.*`) does not terminate the quoting — only a \E written in the pattern source does. .eval/lib/scrub-key.sh relies on this (`s/\Q$ENV{ENMAAS_KEY}\E/***/g` plus an index() verification pass), and scripts/test-review.sh pins it (issue #195) with a control line (`k3yX unrelated` beside `Bearer k3y\E.*`) that a live-regex misreading of the pattern would rewrite: a string-eval refactor (`eval "qr/\Q$key\E/"`) compiles the interpolated \E live, over-rewrites the control line, and still exits 0 — so exit status alone cannot catch the corruption; the exact-content assertion can.
