Requirement numbering: this change allocates MG-FR-001 to MG-FR-007
for the `merge-gate` capability. MG-FR-008 onward is reserved for
later merge-gate changes; the next is meant to backfill the gating
conditions this change leaves unchanged (proposal, Capabilities). The
`reviewer` capability's requirements
live in its own deltas (`openspec/changes/reviewer-*/specs/reviewer/`,
and `openspec/specs/reviewer/` once archived).

## ADDED Requirements

### Requirement: The gate runs on any repository with its given token

MG-FR-001. The gate MUST take the target repository and the token from
its inputs, and MUST use that token for every read and for turning
auto-merge on and off. Given a PR number, it MUST gate only that PR,
and MUST refuse one that is not a number; given none, it MUST gate
every open Dependabot PR.

#### Scenario: Gating another repository
- **GIVEN** a token for repository R, and a Dependabot PR in R that
  meets every condition with auto-merge off
- **WHEN** the gate runs from another repository with that token
- **THEN** auto-merge is on for the PR, enabled by the token's
  identity

#### Scenario: Gating one PR
- **GIVEN** a `pr` input naming one PR, and other open Dependabot PRs
- **WHEN** the gate runs
- **THEN** it gates that PR only; a `pr` that is not a number fails
  the run before any PR is read

### Requirement: The gate's claims on auto-merge follow its own login

MG-FR-002. The gate MUST take its token's login as a required input,
and MUST NOT run when it is empty. It MUST turn off auto-merge enabled
by that login when a condition, the breaker included, stops holding,
and MUST leave alone auto-merge by any login it neither is nor adopts
(MG-FR-003). After enabling, it MUST read the PR back: a merged or
closed PR is success; on an open one, another enabler or no answer
MUST turn auto-merge off and fail the run.

#### Scenario: Turning off auto-merge the gate enabled
- **GIVEN** a PR in repository R with auto-merge on, enabled by the
  gate's login, and a condition that has stopped holding
- **WHEN** the gate runs again
- **THEN** auto-merge is off for the PR

#### Scenario: Leaving alone auto-merge someone else enabled
- **GIVEN** a PR in repository R with auto-merge on, enabled by a
  login that is neither the gate's nor adopted
- **WHEN** the gate runs and a condition has stopped holding
- **THEN** auto-merge stays on, and the log names the actual enabler

#### Scenario: Leaving alone someone else's auto-merge on a ready PR
- **GIVEN** a Dependabot PR that meets every condition, with
  auto-merge on, enabled by a login that is neither the gate's nor
  adopted
- **WHEN** the gate runs
- **THEN** auto-merge stays on as that login's, and the log names it

#### Scenario: The enabler read back is not the gate
- **GIVEN** a PR that meets every condition with auto-merge off, and
  a gate whose login input differs from the identity its token acts as
- **WHEN** the gate enables auto-merge and reads the enabler back
- **THEN** auto-merge is off, the run fails, and the log names both
  logins

#### Scenario: The PR merged before the read-back
- **GIVEN** a PR that meets every condition and has nothing left to
  wait for, so GitHub merges it at once instead of enabling
- **WHEN** the gate enables auto-merge and the read-back finds the PR
  merged, with no auto-merge left on it
- **THEN** the run succeeds, and the gate turns nothing off

#### Scenario: The PR cannot be read back
- **GIVEN** a PR that meets every condition
- **WHEN** the gate enables auto-merge and the read-back gets no answer
- **THEN** the gate turns auto-merge off without knowing its state,
  and the run fails, naming the PR

#### Scenario: No login given
- **GIVEN** an empty gate login
- **WHEN** the gate runs
- **THEN** it fails before reading or changing any PR

### Requirement: The gate takes over its predecessors' auto-merge

MG-FR-003. The gate MUST treat auto-merge enabled by a login in its
adopt list as its own: when a condition stops holding it MUST turn
that auto-merge off, and when every condition holds it MUST turn it
off and back on as its own login.

#### Scenario: Taking over a qualifying PR
- **GIVEN** a Dependabot PR that meets every condition, with
  auto-merge on, enabled by a login in the adopt list
- **WHEN** the gate runs
- **THEN** auto-merge is on for the PR, enabled by the gate's login

#### Scenario: Turning off an adopted auto-merge
- **GIVEN** a Dependabot PR with auto-merge on, enabled by a login in
  the adopt list, and the breaker on
- **WHEN** the gate runs
- **THEN** auto-merge is off for the PR

### Requirement: Dependency review fails closed on vulnerabilities

MG-FR-004. Whichever token the gate runs with — `GITHUB_TOKEN` in the
repository or an App token from another — the gate MUST keep
auto-merge off for a PR that adds a runtime dependency with a known
vulnerability of any severity, and for a PR whose dependency review
cannot complete. A dependency with no scope counts as runtime, and an
update counts as its new version added.

#### Scenario: A vulnerable added dependency
- **GIVEN** a Dependabot PR in repository R that adds a dependency
  with a known vulnerability of any severity — low, moderate, high or
  critical
- **WHEN** the gate runs
- **THEN** auto-merge stays off, and the log names the vulnerable
  dependency

#### Scenario: An update to a version that is still vulnerable
- **GIVEN** a Dependabot PR that updates a runtime dependency from one
  vulnerable version to another inside the same advisory's range,
  which the graph reports as the old version removed and the new one
  added
- **WHEN** the gate runs
- **THEN** auto-merge stays off, and the log names the new version

#### Scenario: A vulnerability only in a development dependency
- **GIVEN** a Dependabot PR that meets every condition and adds a
  development-scope dependency with a known vulnerability
- **WHEN** the gate runs
- **THEN** the dependency review passes

#### Scenario: A vulnerability only in a removed dependency
- **GIVEN** a Dependabot PR that meets every condition and removes a
  dependency with a known vulnerability, adding none
- **WHEN** the gate runs
- **THEN** the dependency review passes

#### Scenario: A dependency review that cannot complete
- **GIVEN** a Dependabot PR in repository R that meets every other
  condition, and a dependency review that cannot complete — the graph
  is disabled, the compare call fails (rate limit, 5xx, 403), or the
  response is malformed
- **WHEN** the gate runs
- **THEN** auto-merge stays off, and the log names the error

### Requirement: An App-token merge starts push workflows

MG-FR-005. When the gate runs with a GitHub App installation token,
the push to the base branch from a merge it enabled MUST start the
workflows that run on that push.

#### Scenario: A gated merge on a repo with push CI
- **GIVEN** a repository whose main runs CI on push, gated with an App
  token
- **WHEN** a Dependabot PR whose auto-merge the App enabled merges
- **THEN** CI runs on the merge commit

### Requirement: The token stays out of command lines and logs

MG-FR-006. The gate MUST pass its token to `gh` only through the
`GH_TOKEN` environment variable, and MUST NOT write it into a command
line, a log line or a URL.

#### Scenario: A gate run's log
- **GIVEN** a gate run with any token
- **WHEN** it gates a PR
- **THEN** the token appears in no command's arguments and no log line

### Requirement: What the gate reads is data, never code

MG-FR-007. Every value the gate reads from GitHub — PR fields, commit
messages, logins, dependency names, advisory text, API error text —
MUST reach a command only as a quoted argument or an environment
value, never through `eval` or into a command string. The gate MUST
strip line breaks and other control characters from such a value
before it logs it or records it as a fact, and MUST start every log
line with its own text, so no value can start a workflow command or
override another fact.

#### Scenario: A dependency name built to inject
- **GIVEN** a PR whose dependency name carries `$(...)`, backticks,
  quotes, glob characters and a line break followed by `::error::`
- **WHEN** the gate runs
- **THEN** nothing in the name runs, the name appears in the log on
  one line with its line break removed, and no log line starts with
  `::` from the name

#### Scenario: A value that starts with a workflow command
- **GIVEN** a PR whose dependency name begins `::stop-commands::`,
  with no line break anywhere
- **WHEN** the gate runs
- **THEN** the name appears in the log after the gate's own text, and
  no log line starts with it

## MODIFIED Requirements

None.

## REMOVED Requirements

None.
