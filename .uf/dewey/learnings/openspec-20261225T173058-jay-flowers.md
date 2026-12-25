---
tag: openspec
author: jay-flowers
category: pattern
created_at: 2026-12-25T17:30:58Z
identity: openspec-20261225T173058-jay-flowers
tier: draft
as_of: "bump-bot@7b1f94b0eab261e62d297a423408f08a3b6ed053"
---

A migration delta that adds FR identifiers to an existing spec should copy each requirement byte-for-byte from the living spec, prepending only its identifier to the first line, and preserve the living spec's line wrapping untouched. The verbatim copy makes the archive diff provable: after stripping the Previously paragraphs, archiving changes exactly one line per requirement, which is the cheapest verification that no requirement text, scenario, or ordering drifted. Rewrapping during the migration (for example, to satisfy a 72-character prose-wrap rule) defeats the property — every rewrapped line shows as changed and the diff no longer distinguishes migration from editing. Defer rewrap decisions to a separate tracked change (bump-bot #214).
