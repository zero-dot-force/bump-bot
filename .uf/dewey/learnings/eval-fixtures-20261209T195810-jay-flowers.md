---
tag: eval-fixtures
author: jay-flowers
category: pattern
created_at: 2026-12-09T19:58:10Z
identity: eval-fixtures-20261209T195810-jay-flowers
tier: draft
as_of: "bump-bot@a73c7e6b8dc6123b9dc5def4b76212eb70820596"
---

Fixture-based eval suites need an automated, model-free integrity ratchet: replay each fixture's setup and assert the built artifact carries the planted signal (and carries none, for must-pass cases). A one-time hand check of fixture validity degrades silently — a fixture can keep producing the expected verdict while no longer testing what its name claims, and a report-only nightly run notices only hard failures a day later, never at PR time. Where the production evidence pipeline is already exercised by fakes in CI, replaying the fixtures' setups against the same fakes is the cheap place to put the ratchet.
