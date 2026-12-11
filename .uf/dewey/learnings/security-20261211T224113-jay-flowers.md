---
tag: security
author: jay-flowers
category: pattern
created_at: 2026-12-11T22:41:13Z
identity: security-20261211T224113-jay-flowers
tier: draft
as_of: "bump-bot@ab35f71dbbbd23d064d5f3ddbf8440a645e04996"
---

A Constitution Alignment entry for V. Security by Default on a token-custody change is complete only when it covers all three trust legs of the privileged job: custody (where the key lives and which branch can use it), runtime scope (token lifetime, no model, no PR checkout), and code provenance (every action the job executes pinned by commit SHA, per CI-001 and constitution V). Design docs routinely cover the first two in Options/Risks and miss the third: on the gate-app-token change (zero-dot-force/bump-bot PR #66), design.md:85 records custody and runtime scope but no rollout task (4.1) carries SHA pinning for the `gate/` composite action that dependency-ops will run with the uf-bump-bot App's merge-capable installation token. Reviewers validating a proposed V entry should grep the change for the pinning requirement before calling the substance complete: a mutable cross-repo action reference lets any merge to the source repo's main redirect a merge-capable job's code.
