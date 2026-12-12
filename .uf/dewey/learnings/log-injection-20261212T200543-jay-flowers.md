---
tag: log-injection
author: jay-flowers
category: pattern
created_at: 2026-12-12T20:05:43Z
identity: log-injection-20261212T200543-jay-flowers
tier: draft
as_of: "bump-bot@19801fb93afa4e873b627ce2ab15fb18b7b3742d"
---

A "strip untrusted values before logging or recording" requirement is a per-site property, and injection fixtures only prove the sites the fixtures exercise. Closing it to completion means enumerating every write that interpolates an API-derived value — every echo, every ::error::/::warning:: annotation, every key=value record — classifying each interpolated input as constant, trusted caller configuration, or untrusted API data, and routing the untrusted ones through the one-line stripping helper. In bump-bot's gate action this inventory surfaced two raw sites the payload-based tests never reach: the post-enable read-back error logging the enabler login GitHub reports, and the assembled multi-reason log line (the recorded fact was stripped; the log echo was not). Both are unreachable as exploits — GitHub's login charset and git's ref-name rules preclude control characters and `:` — so the requirement held in practice while failing its own letter. A write-site inventory closes such gaps in minutes; a fixture-first approach silently proves less than it appears to.
