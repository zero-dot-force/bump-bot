---
tag: constitution-alignment
author: jay-flowers
category: gotcha
created_at: 2026-12-05T15:15:52Z
identity: constitution-alignment-20261205T151552-jay-flowers
tier: draft
as_of: "bump-bot@b69429ba4069c67e9873d1969f14fc32119b8fe7"
---

Constitution-alignment sections drift silently when the principle list comes from a scaffolded template instead of the current constitution document. Observed on PR zero-dot-force/bump-bot#10 (openspec/changes/reviewer-shadow): proposal.md recorded PASS for principles I-IV against an org constitution with five active principles, with the constitution-check task (4.2) already checked, so the gate read passed at 4-of-5 — and the dropped principle (V, Security by Default) was the one the change exercised most (deny-all tools, token stripping, fenced untrusted evidence, accepted injection risk). When writing or reviewing a constitution check, derive the principle enumeration from the constitution text itself (verify heading count and version), not from a template, and confirm principle-count parity before marking the check task complete. The scaffold's own metadata can lag the constitution (the template reportedly still said 'all three' while the constitution had five).
