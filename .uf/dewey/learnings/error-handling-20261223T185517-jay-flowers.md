---
tag: error-handling
author: jay-flowers
category: gotcha
created_at: 2026-12-23T18:55:17Z
identity: error-handling-20261223T185517-jay-flowers
tier: draft
as_of: "bump-bot@5888fab9b9794d23cc676da77efd3b8c5b5a140c"
---

In shell scripts that discard stderr to keep a secret out of logs (parse steps run with 2>/dev/null because the parser quotes the input in its errors), a missing-tool failure (exit 127, "command not found") is discarded too, and the run misattributes the failure to the input data. A command -v preflight for every external tool, placed before the first stderr-suppressed step, keeps the suppression contract intact while naming the real failure; the preflight's position ahead of the first suppressed step is the load-bearing invariant.
