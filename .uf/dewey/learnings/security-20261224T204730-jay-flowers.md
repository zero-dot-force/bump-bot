---
tag: security
author: jay-flowers
category: pattern
created_at: 2026-12-24T20:47:30Z
identity: security-20261224T204730-jay-flowers
tier: draft
as_of: "bump-bot@04997debc3b371e5804bb9158e52be55dd5e0498"
---

A file-tree gate that validates a structural invariant (node types, e.g. `find "$dir" ! -type f ! -type d`) before a multi-pass sweep can go stale mid-run: a regular file that turns into a symlink after the check is skipped by every `-type f` pass while the gate still reports success. Re-run the invariant check after the passes complete so a type change that persists to the end of the gate is caught; the residual window between the final check and consumption is a separate, explicitly documented non-goal. In bash, keep `local var` and `var=$(cmd)` on separate lines under set -e — `local var=$(cmd)` masks the command's exit status and turns a fail-closed check fail-open.
