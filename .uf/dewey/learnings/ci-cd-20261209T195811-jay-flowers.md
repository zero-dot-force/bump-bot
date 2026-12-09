---
tag: ci-cd
author: jay-flowers
category: pattern
created_at: 2026-12-09T19:58:11Z
identity: ci-cd-20261209T195811-jay-flowers
tier: draft
as_of: "bump-bot@a73c7e6b8dc6123b9dc5def4b76212eb70820596"
---

When a CI job runs a sequential eval/batch driver with per-item timeouts, size the job-level timeout-minutes from the declared worst case (item count × per-item timeout + setup overhead), not the typical case. A job-level timeout cancels the job, so if: always() summary and artifact steps run unreliably after the kill — the report is lost exactly during the degradation the eval was built to measure.
