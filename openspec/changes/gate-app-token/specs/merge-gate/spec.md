## ADDED Requirements

### Requirement: The gate runs on any repository with the token it is given

The gate MUST take the target repository and the token from its inputs, and MUST use that token for every read and for turning auto-merge on and off.

#### Scenario: Gating another repository
- **GIVEN** a token for repository R and a Dependabot PR in R that meets every condition
- **WHEN** the gate runs from another repository with that token
- **THEN** auto-merge is on for the PR, enabled by the token's identity

#### Scenario: Dependency review of another repository
- **GIVEN** a Dependabot PR in repository R that adds a dependency with a known vulnerability
- **WHEN** the gate runs from another repository
- **THEN** auto-merge stays off, and the log names the vulnerable dependency

### Requirement: A merge the gate enables with an App token starts push workflows

When the gate runs with a GitHub App installation token, the push to the base branch from a merge it enabled MUST start the workflows that run on that push.

#### Scenario: A gated merge on a repo with push CI
- **GIVEN** a repository whose main runs CI on push, gated with an App token
- **WHEN** a gated Dependabot PR auto-merges
- **THEN** CI runs on the merge commit
