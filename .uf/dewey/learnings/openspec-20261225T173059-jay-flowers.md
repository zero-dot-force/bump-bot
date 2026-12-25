---
tag: openspec
author: jay-flowers
category: gotcha
created_at: 2026-12-25T17:30:59Z
identity: openspec-20261225T173059-jay-flowers
tier: draft
as_of: "bump-bot@7b1f94b0eab261e62d297a423408f08a3b6ed053"
---

openspec validate --strict enforces a 500-character requirement limit, so a MODIFIED-heavy migration delta's Previously paragraphs must be stripped from the living spec at archive time or four requirements exceed it. Generating such a delta by script from the living spec (prefixing each requirement's first line with its id) makes the archive diff exactly one changed line per requirement, verifiable by a scratch-archive run before merge — the check that proves a "rename-only" migration changed no contract text.
