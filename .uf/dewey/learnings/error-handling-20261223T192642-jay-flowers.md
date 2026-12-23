---
tag: error-handling
author: jay-flowers
category: gotcha
created_at: 2026-12-23T19:26:42Z
identity: error-handling-20261223T192642-jay-flowers
tier: draft
as_of: "bump-bot@1b129f691e974ce4f79bd395d2beda73e256a16d"
---

In shell scripts that suppress a parser's stderr to keep a secret out of logs, a `command -v` preflight proves a tool is present and executable but not that it runs: a corrupt binary, a build with a missing shared library, or a wrong-architecture binary passes `command -v`, then fails inside the suppressed step, restoring the input-blaming misdiagnosis the preflight was added to fix. A cheap capability probe in the preflight (`"$tool" --version >/dev/null 2>&1`) closes the gap; in a byte-identical mirror the probe belongs in the upstream canonical copy first.
