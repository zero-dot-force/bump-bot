# Reviewer Capability Delta — reviewer-base-clone

Requirement numbering: this change allocates no new identifiers; it
modifies RV-FR-003. RV-FR-018 onward stays reserved for later reviewer
changes. The `merge-gate` capability's requirements live in
`openspec/specs/merge-gate/` (MG-FR-NNN).

## MODIFIED Requirements

### Requirement: Gather evidence without a model

RV-FR-003. For each PR the reviewer MUST build the evidence deterministically from Dependabot's metadata, the PR diff, the old and new published package and their diff (unless it refuses the package), and the uses of the dependency in the PR's base branch. It MUST read Dependabot's metadata with the same parsing as the merge gate. Each section MUST have a size budget, and any cut MUST say how much was shown. Untrusted text MUST be fenced so it can't close its fence.

Previously: the first sentence ended "and the repo's uses of the
dependency". The scenario "A PR against another branch" is new; the
other three are unchanged.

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

#### Scenario: A PR against another branch
- **GIVEN** a Dependabot PR whose base is a branch other than the default
- **WHEN** evidence is gathered
- **THEN** the dependency's uses are read from that base branch, which is
  cloned once however many PRs target it
