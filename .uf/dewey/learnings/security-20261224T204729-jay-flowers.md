---
tag: security
author: jay-flowers
category: gotcha
created_at: 2026-12-24T20:47:29Z
identity: security-20261224T204729-jay-flowers
tier: draft
as_of: "bump-bot@04997debc3b371e5804bb9158e52be55dd5e0498"
---

perl's -p/-n/-i passes print "Can't open <path>" to stderr and still exit 0 when a file is unreadable, so a secret-scrub pass silently skips it and a verify pass over the same tree confirms nothing about that file. Any gate that re-processes a file tree (scrub, mask, verify) must fail on ANY stderr output or non-zero exit from the processing tool, not only on its own post-conditions: warn-and-exit-0 is the default per-item failure mode of many unix tools (perl @ARGV, find -exec). Capture stderr to a temp file and treat non-empty as failure; perl/find diagnostics name paths, never contents, so echoing them cannot leak the secret.
