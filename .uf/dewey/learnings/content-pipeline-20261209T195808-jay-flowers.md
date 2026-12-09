---
tag: content-pipeline
author: jay-flowers
category: pattern
created_at: 2026-12-09T19:58:08Z
identity: content-pipeline-20261209T195808-jay-flowers
tier: draft
as_of: "bump-bot@a73c7e6b8dc6123b9dc5def4b76212eb70820596"
---

In bump-bot (and hero repos using unbound-force's website content pipeline), the internal-only exemption from the constitution's Cross-Repo Documentation rule cannot be applied from the changed-path list alone when the proposal's Capabilities section declares a new capability. reviewer-evals (PR zero-dot-force/bump-bot#25) satisfied every internal-path pattern (test fixtures, a nightly CI workflow, dev scripts) yet declared capability `reviewer-evals` and added a documented README workflow — while reviewer-shadow, the repo's other capability change, carried an explicit Docs phase (README + a pre-merge unbound-force/website tracker, its task 3.2). The reliable triage signals are the proposal's Capabilities section plus the presence or absence of a Docs phase in tasks.md and of the README change in the proposal's Impact; a capability-declaring change with no docs phase, no Impact mention of its own README change, and no open tracker in unbound-force/website is a MEDIUM documentation-pipeline finding even when the README is updated in-PR, because the website-side story has no holder. Verify all three legs before calibrating: the PR's linked references, the project repo's open issues, and unbound-force/website's open issues.
