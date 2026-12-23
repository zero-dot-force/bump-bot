---
tag: security
author: jay-flowers
category: pattern
created_at: 2026-12-23T19:26:41Z
identity: security-20261223T192641-jay-flowers
tier: draft
as_of: "bump-bot@1b129f691e974ce4f79bd395d2beda73e256a16d"
---

A regression test for a secret-handling script must assert both halves of the contract in one check: the failure names the real cause (grep "^$tool is not installed") AND the secret never appears in the output (! grep -q fake-key). A message-only test passes a fix that diagnoses correctly but quotes the config; a leak-only test passes one that stays silent but misdiagnoses. Simulate exactly-one-missing-tool by symlinking the sibling tool into a temp dir and setting PATH to that dir alone, invoking the script through $BASH so the interpreter is absolute and only shell builtins are reachable — the script under test exits at its own preflight before invoking any external tool, so the fixture needs nothing else on PATH.
