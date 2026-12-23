---
tag: secret-scrubbing
author: jay-flowers
category: pattern
created_at: 2026-12-23T20:14:01Z
identity: secret-scrubbing-20261223T201401-jay-flowers
tier: draft
as_of: "bump-bot@544f677eb9c95b8a0ddb94a8e0ba36cabe53348f"
---

To pin that a scrubber treats a hostile value as a literal, plant the value itself (e.g. `Bearer <key>`), a near-miss control line that a live-regex interpretation would rewrite (a line sharing the key's literal prefix but diverging exactly where the key's metacharacters would widen the match), and gate on both the scrub's exit status and an exact-content assertion of the whole file. A "the key is gone" check alone cannot distinguish a literal scrub from an over-scrub, and the scrubber's own leftover-verification (index() for the exact key bytes) is structurally blind to over-scrubbing: after a live rewrite nothing of the key remains, so it reports success while unrelated text was destroyed. The exact-content assertion is the only witness to over-scrubbing.
