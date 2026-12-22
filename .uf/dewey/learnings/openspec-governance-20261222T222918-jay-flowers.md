---
tag: openspec-governance
author: jay-flowers
category: gotcha
created_at: 2026-12-22T22:29:18Z
identity: openspec-governance-20261222T222918-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

In bump-bot, a CI change that touches how the EnMaaS org secret is handled — extraction, masking, scrubbing, or transport between steps — needs an openspec/changes/ record even when it is small, tested, and driven by a review-born issue. PR #41 (eval-jsonc-key) set the precedent: its review flagged the missing record for a secret-handling CI change and accepted a retroactive record (proposal, design, tasks, reviewer-capability delta) as the remedy. The same gap recurred on PR #172 (eval-scrub-key) because the fix went straight from issue to branch without tier routing. At review time, check any diff that touches ENMAAS_KEY or OPENCODE_CONFIG_CONTENT for its openspec record first; the remedy is the retroactive record, not re-implementation.
