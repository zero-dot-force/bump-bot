---
tag: secret-scrubbing
author: jay-flowers
category: pattern
created_at: 2026-12-24T18:44:26Z
identity: secret-scrubbing-20261224T184426-jay-flowers
tier: draft
as_of: "bump-bot@115b7761339f6d46f75fa0c75bf60569c1c8a4bb"
---

A scrub that walks its input with `find -type f` silently skips symlinks, fifos and other node types — those reach the artifact neither rewritten nor flagged. Pairing the scrub with an audit of the complement — `find DIR ! -type f ! -type d -print` — turns everything the scrub would skip into a hard stop before anything is uploaded, naming the path but never the secret. This also catches a symlinked top-level directory (find without -L reports the starting point as type l), which would otherwise make the scrub a silent no-op over an unscrubbed tree.
