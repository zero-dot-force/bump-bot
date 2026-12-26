# Reviewer Capability Delta — reviewer-human-pr

Requirement numbering: this change allocates no new identifiers; it
modifies RV-FR-001. RV-FR-019 onward stays reserved for later reviewer
changes. The `merge-gate` capability's requirements live in
`openspec/specs/merge-gate/` (MG-FR-NNN).

## MODIFIED Requirements

### Requirement: A live approval counts as a required review

RV-FR-001. Where a repository requires an approving review, the reviewer's live APPROVE review of the head MUST satisfy it, without the token the reviewer runs with having write access to contents.

Previously: the scenario "A human PR" ended "it still needs an approval
from someone with write access, because the reviewer reviews only
Dependabot PRs", which the App itself satisfies once it has write
access. The requirement's text and the other scenario are unchanged.

#### Scenario: An approved Dependabot PR
- **GIVEN** a repository that requires one approving review, and the reviewer App installed with `contents: write`
- **WHEN** the reviewer posts a live APPROVE review of the head with a token downscoped to `contents: read`
- **THEN** the PR's review decision is `APPROVED`

#### Scenario: A human PR
- **GIVEN** the same repository
- **WHEN** a person opens a PR
- **THEN** the reviewer posts no review on it, so the App's approval,
  which would count, never reaches it; the PR still needs an approval
  from a person with write access
