---
tag: security
author: jay-flowers
category: gotcha
created_at: 2026-12-24T18:44:23Z
identity: security-20261224T184423-jay-flowers
tier: draft
as_of: "bump-bot@115b7761339f6d46f75fa0c75bf60569c1c8a4bb"
---

perl's implicit ARGV loop (-n, -p, -i) reports a command-line file it cannot open as a 'Can't open …' warning on stderr, skips to the next file, and still exits 0 — the failure does not affect the exit status. A `find -exec perl … {} +` scrub/verify pass built on those flags therefore silently skips unreadable files: the file is neither rewritten nor checked while the pass reports success. Secret-scrub pipelines need their own completeness check — capture stderr and fail on any output, die on per-file open failure, or compare a processed-file count against find's enumeration.
