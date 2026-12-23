---
tag: secret-scrubbing
author: jay-flowers
category: gotcha
created_at: 2026-12-23T20:14:00Z
identity: secret-scrubbing-20261223T201400-jay-flowers
tier: draft
as_of: "bump-bot@544f677eb9c95b8a0ddb94a8e0ba36cabe53348f"
---

In perl, a regex-level `\Q$var\E` quotemetas the entire interpolated value at runtime: a literal `\E` inside the value is escaped like any other byte and cannot terminate the quoting, so metacharacters in the value stay literal. Verified empirically against scrub-key.sh's `perl -pi -e 's/\Q$ENV{ENMAAS_KEY}\E/***/g'` with key `k3y\E.*`: only the key's exact bytes are rewritten. Building the same pattern through a string eval (`eval "qr/\Q$ENV{ENMAAS_KEY}\E/"`) behaves differently: the value is spliced into the string before `\Q..\E` processing, the value's own `\E` ends the quoting, and the rest compiles live — with key `k3y\E.*` a near-miss control line sharing the key's `k3y` prefix got rewritten to `***` while the scrub still exited 0. When auditing a literal-match scrubber built on `\Q..\E`, distinguish the direct-regex form (safe against a value-internal `\E`) from the string-eval form (not), and pin the distinction with a regression test.
