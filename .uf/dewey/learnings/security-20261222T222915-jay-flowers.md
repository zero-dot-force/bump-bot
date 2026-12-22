---
tag: security
author: jay-flowers
category: gotcha
created_at: 2026-12-22T22:29:15Z
identity: security-20261222T222915-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

A `find DIR -type f -exec ...` sweep over an output tree silently excludes symlinks (and FIFOs/devices): without -L, symlinks classify as -type l, so a scrub-then-verify pass skips both the link node and whatever it points at. A 'replace every copy, fail if any copy is left' security control over a directory therefore narrows without any signal. Add a fail-closed guard on unexpected node types (e.g. exit 1 when `find DIR ! -type f ! -type d -print -quit` finds anything) rather than relying on the tree containing only regular files — downstream tooling's symlink handling (such as upload-artifact) is version-dependent and should not be load-bearing for a redaction guarantee.
