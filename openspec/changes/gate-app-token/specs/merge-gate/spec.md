## ADDED Requirements

### Requirement: The gate runs on any repository with the token it is given

The gate MUST take the target repository and the token from its inputs, and MUST use that token for every read and for turning auto-merge on and off. Turning auto-merge off MUST key on the login the token authenticates as: the gate turns off the auto-merge enabled by that identity, and leaves alone the auto-merge enabled by anyone else.

#### Scenario: Gating another repository
- **GIVEN** a token for repository R and a Dependabot PR in R that meets every condition
- **WHEN** the gate runs from another repository with that token
- **THEN** auto-merge is on for the PR, enabled by the token's identity

#### Scenario: Dependency review of another repository
- **GIVEN** a Dependabot PR in repository R that adds a dependency with a known vulnerability of any severity — low, moderate, high or critical
- **WHEN** the gate runs from another repository
- **THEN** auto-merge stays off, and the log names the vulnerable dependency

#### Scenario: A dependency review that cannot complete
- **GIVEN** a Dependabot PR in repository R that meets every other condition, and a dependency review that cannot complete — the graph is disabled, the compare call fails (rate limit, 5xx, 403), or the response is malformed
- **WHEN** the gate runs from another repository
- **THEN** auto-merge stays off, and the log names the error

#### Scenario: Turning off auto-merge the gate enabled

- **GIVEN** a PR in repository R with auto-merge on, enabled by the acting token's identity, and a condition that has stopped holding
- **WHEN** the gate runs again from another repository with that token
- **THEN** auto-merge is off for the PR

#### Scenario: Leaving alone auto-merge someone else enabled

- **GIVEN** a PR in repository R with auto-merge on, enabled by an identity other than the acting token's
- **WHEN** the gate runs from another repository and a condition has stopped holding
- **THEN** auto-merge stays on, and the log names the actual enabler

### Requirement: A merge the gate enables with an App token starts push workflows

When the gate runs with a GitHub App installation token, the push to the base branch from a merge it enabled MUST start the workflows that run on that push.

#### Scenario: A gated merge on a repo with push CI
- **GIVEN** a repository whose main runs CI on push, gated with an App token
- **WHEN** a gated Dependabot PR auto-merges
- **THEN** CI runs on the merge commit
