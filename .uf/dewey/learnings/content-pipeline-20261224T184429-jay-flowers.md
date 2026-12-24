---
tag: content-pipeline
author: jay-flowers
category: pattern
created_at: 2026-12-24T18:44:29Z
identity: content-pipeline-20261224T184429-jay-flowers
tier: draft
as_of: "bump-bot@115b7761339f6d46f75fa0c75bf60569c1c8a4bb"
---

A CI-only OpenSpec change in bump-bot has a complete, verifiable content-pipeline fix shape, first assembled in eval-scrub-followups (PR #215): (1) the proposal's Constitution Alignment carries a "Development Workflow: Cross-Repo Documentation" entry stating the CI-only exemption, closing the missing-entry recurrence family (content-pipeline-20261209 through 20261218; eighth recurrence on PR #196); (2) interpreter dependencies the runner preinstalls but mise.toml does not pin are declared in the README Development section plus a script-header note and a runtime guard, with the pin-versus-declare rationale recorded in design.md (perl declared, not pinned, because a mise pin builds it from source; extends dependency-management-20261222T233627); (3) a MODIFIED requirement delta ends with a Previously paragraph matching the living main-spec text (openspec/specs/reviewer/spec.md) verbatim, per issue #198's criteria. A documentation-triage review of a CI-only change can verify all three in one pass: exemption entry present, README toolchain note consistent with the script's runtime guard, and the Previously paragraph diffing clean against the main spec.
