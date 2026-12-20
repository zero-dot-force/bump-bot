## ADDED Requirements

### Requirement: Select PRs that need a review

The reviewer MUST review only open PRs opened by `dependabot[bot]` from a branch in the target repository. It MUST skip a PR its own identity has already reviewed at the current head SHA.

#### Scenario: A PR reviewed at an older head
- **GIVEN** a Dependabot PR the reviewer reviewed at an earlier commit
- **WHEN** the reviewer runs
- **THEN** it reviews the PR again at the new head

#### Scenario: A PR that isn't Dependabot's
- **GIVEN** an open PR opened by anyone else, or from a fork
- **WHEN** the reviewer runs
- **THEN** it doesn't review it

### Requirement: Gather evidence without a model

For each PR the reviewer MUST build the evidence deterministically from Dependabot's metadata, the PR diff, the old and new published package and their diff (unless it refuses the package), and the repo's uses of the dependency. It MUST read Dependabot's metadata with the same parsing as the merge gate. Each section MUST have a size budget, and any cut MUST say how much was shown. Untrusted text MUST be fenced so it can't close its fence.

#### Scenario: An action pin that doesn't match its tag
- **GIVEN** a GitHub Actions update whose new pin is not the commit of the tag in its comment
- **WHEN** evidence is gathered
- **THEN** the evidence states provenance FAILED, with the tag's actual commit

#### Scenario: A package whose files can't be listed reliably
- **GIVEN** a package with a control character in a file name
- **WHEN** evidence is gathered
- **THEN** no diff is shown for it, and the reviewer refuses it, as `reviewer-evidence-blockers` specifies

#### Scenario: An unsupported ecosystem
- **GIVEN** a Dependabot PR for an ecosystem other than `github_actions` or `go_modules`
- **WHEN** the reviewer runs
- **THEN** it skips the PR and says why

### Requirement: Decide with no tools and no credentials

The model run MUST use an agent that denies every tool, in a directory holding only the agent, the command and the evidence. GitHub and Actions tokens MUST NOT reach it. A run MUST fail when its event stream has an error, any tool ran, or there's no answer, whatever its exit code.

#### Scenario: A tool runs
- **GIVEN** an opencode event stream with a `tool_use` event
- **WHEN** the verdict is checked
- **THEN** the run fails with no verdict and no retry

### Requirement: Answer with a valid Divisor verdict

The answer MUST be a `personaVerdict` (`.uf/schemas/review-verdict/v2.0.0`) with persona `bump-bot-reviewer`. A verdict with a CRITICAL or HIGH finding MUST NOT be APPROVED. An invalid answer SHALL get one retry in the same session, told why it was refused; a second invalid answer MUST fail.

#### Scenario: An approval with a HIGH finding
- **GIVEN** an answer with verdict APPROVED and a HIGH finding
- **WHEN** the verdict is checked
- **THEN** it is refused and retried once

### Requirement: Shadow mode approves nothing

In `shadow` mode the reviewer MUST post its verdict as a COMMENT review on the head commit, with a marker naming the mode and head. Any other mode MUST be refused until it is specified.

#### Scenario: A CHANGES_REQUESTED verdict in shadow mode
- **GIVEN** a verdict of CHANGES_REQUESTED
- **WHEN** it is posted in shadow mode
- **THEN** the review's event is COMMENT, and the merge gate's decision doesn't change
