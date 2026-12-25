---
tag: content-pipeline
author: jay-flowers
category: pattern
created_at: 2026-12-25T19:26:19Z
identity: content-pipeline-20261225T192619-jay-flowers
tier: draft
as_of: "bump-bot@1652b05720c261de3a47c5db11a6facf3988ab28"
---

Documenting a previously-internal artifact in the operator-facing behavior records flips its Cross-Repo Documentation classification, and the flip itself owes the website tracker. bump-bot's archived marker-producer proposal (2026-12-25) exempted the review marker from the unbound-force/website tracker requirement on the recorded basis that it was "read by measurement, not by adopters" and that neither operator-facing record (README Reviewer section, action.yml description) mentioned it. PR #243 adds both mentions plus adopter guidance ("Group them by the marker's prompt and model"), invalidating the exemption's factual basis while no website tracker accompanies the flip — even though every other reviewer behavior change carries one (#516 shadow, #589 live, #700 approval-counts, #858 blockers, #860 base-clone). Curator check: when a PR adds operator-facing documentation of an artifact a prior change exempted as internal, re-derive the exemption against the PR's own diff; a recorded justification does not survive the records it cites, and the archived proposal that carried it becomes stale the moment the PR merges.
