# reviewer Specification

## Purpose
The reviewer reads a Dependabot PR's evidence and posts a verdict as
its GitHub App. In live mode its approval counts as the branch's
required approving review, so the merge gate can act on it.

## Requirements

### Requirement: A live approval counts as a required review

Where a repository requires an approving review, the reviewer's live APPROVE review of the head MUST satisfy it, without the token the reviewer runs with having write access to contents.

#### Scenario: An approved Dependabot PR
- **GIVEN** a repository that requires one approving review, and the reviewer App installed with `contents: write`
- **WHEN** the reviewer posts a live APPROVE review of the head with a token downscoped to `contents: read`
- **THEN** the PR's review decision is `APPROVED`

#### Scenario: A human PR
- **GIVEN** the same repository
- **WHEN** a person opens a PR
- **THEN** it still needs an approval from someone with write access, because the reviewer reviews only Dependabot PRs
