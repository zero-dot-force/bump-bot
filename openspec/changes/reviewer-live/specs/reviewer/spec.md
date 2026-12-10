## ADDED Requirements

### Requirement: Live mode approves or requests changes

In `live` mode the reviewer MUST post an APPROVED verdict as an APPROVE review and a CHANGES_REQUESTED verdict as a REQUEST_CHANGES review, on the head commit, with a marker naming the mode and head. A mode other than `shadow` or `live` MUST be refused before any PR is selected.

#### Scenario: An approved PR in live mode
- **GIVEN** a verdict of APPROVED
- **WHEN** it is posted in live mode
- **THEN** the review's event is APPROVE on the head commit, and the merge gate counts it

#### Scenario: A rejected PR in live mode
- **GIVEN** a verdict of CHANGES_REQUESTED
- **WHEN** it is posted in live mode
- **THEN** the review's event is REQUEST_CHANGES, and the PR doesn't merge on its own

#### Scenario: An unknown mode
- **GIVEN** a mode other than `shadow` or `live`
- **WHEN** the reviewer runs
- **THEN** it fails before selecting a PR or running a model

### Requirement: Live selection counts only verdicts that count

In `live` mode the reviewer MUST treat a PR as reviewed at its head only when its identity has an APPROVED, CHANGES_REQUESTED or DISMISSED review of that head.

#### Scenario: A PR reviewed in shadow mode
- **GIVEN** a PR whose head has only a shadow COMMENT review from the reviewer
- **WHEN** the reviewer runs in live mode
- **THEN** it reviews the PR

#### Scenario: A verdict a maintainer dismissed
- **GIVEN** a PR whose head has a review from the reviewer that a maintainer dismissed
- **WHEN** the reviewer runs in live mode
- **THEN** it doesn't review the PR again until its head changes
