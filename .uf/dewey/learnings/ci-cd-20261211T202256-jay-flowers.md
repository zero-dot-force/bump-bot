---
tag: ci-cd
author: jay-flowers
category: decision
created_at: 2026-12-11T20:22:56Z
identity: ci-cd-20261211T202256-jay-flowers
tier: draft
as_of: "bump-bot@4ac4569dbbc96f3d5b1323d5cea4ef715c2c7620"
---

Extracting a GitHub reusable workflow's inline bash into a composite action (owner/repo/path@sha) under a SHA-pinning rule (CI-001) forces a two-PR staging: the scripts land first, the workflow re-points at them in the follow-up, because the follow-up needs a main-branch SHA to pin. That staging window inherently holds two live copies of the logic. When proposing such an extraction: (1) make the copy verbatim and document every delta in the PR body; (2) put the drift guards and the retirement of the old copy's tests INTO the follow-up task when writing it, so the window is bounded and the removal is tracked, not remembered; (3) the old workflow's caller-side guarantees the old caller got from the workflow manifest (concurrency groups, permissions, timeout) move to the consumer's workflow definition — the new action's usage docs must carry them explicitly. (bump-bot gate/ extraction, PR #67 review)
