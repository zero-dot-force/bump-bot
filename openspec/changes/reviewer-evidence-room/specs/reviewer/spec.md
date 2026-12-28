# Reviewer Capability Delta — reviewer-evidence-room

Requirement numbering: this change allocates RV-FR-019 for the
`reviewer` capability, and modifies RV-FR-015. RV-FR-020 onward is
reserved for later reviewer changes. The `merge-gate` capability's
requirements live in `openspec/specs/merge-gate/` (MG-FR-NNN).

## MODIFIED Requirements

### Requirement: The package diff shows what runs first

RV-FR-015. The reviewer SHALL order each package's source diff by what
runs:
- the entry point (the action's `action.yml`, or the reusable workflow
  file the repo calls);
- then source;
- then other files: dependency lockfiles, and in a Go module every
  file outside its Go build (its `.go` files, cgo and assembly sources,
  and `go.mod`);
- then tests;
- then documentation.

Generated, vendored and license-metadata files SHALL get line counts
only. A package diff larger than its budget SHALL also get the room the
rest of the evidence leaves under the total, shared among the packages
that need it, and the evidence SHALL stay within the total. When the
diff is cut, the evidence SHALL name the file the cut stopped in, with
how much of its diff was shown, and list every changed file it left
out, with its kind. The list SHALL name at least the file the cut
stopped in.

Previously: there was no "other files" group, so lockfiles and a Go
module's non-Go files counted as source; each package diff was cut at
its own budget whatever room the total had left; and a cut that
stopped in the last file listed nothing.

#### Scenario: An action update with docs, tests and license metadata

- **GIVEN** a Dependabot actions PR whose package changes `action.yml`,
  source, lockfiles, tests, docs and `.licenses/` files
- **WHEN** the reviewer builds the evidence
- **THEN** the diff shows `action.yml` first, then source, then the
  lockfiles, then tests, then documentation, and the `.licenses/` files
  get line counts only

#### Scenario: A Go module with files outside its build

- **GIVEN** a Dependabot Go modules PR whose module changes Go source,
  `go.mod`, scripts and editor plugins, and tests
- **WHEN** the reviewer builds the evidence
- **THEN** the diff shows the Go source and `go.mod` first, then the
  other files, then the tests

#### Scenario: A package diff over its budget, with room left

- **GIVEN** a package whose source diff is larger than its budget, but
  fits in the room the rest of the evidence leaves under the total
- **WHEN** the reviewer builds the evidence
- **THEN** the whole diff is shown, with no cut

#### Scenario: A package diff over its budget

- **GIVEN** a package whose source diff is larger than its budget and
  the room under the total
- **WHEN** the reviewer builds the evidence
- **THEN** the evidence names the file the cut stopped in, and lists
  every file left out with its kind and counts by kind, and the
  evidence is within the total

#### Scenario: A cut that stops in the last file

- **GIVEN** a package whose diff is cut inside its last file
- **WHEN** the reviewer builds the evidence
- **THEN** the evidence lists that file as partly shown, and says no
  other file was left out

#### Scenario: A reusable workflow

- **GIVEN** a Dependabot PR that bumps a reusable workflow pin
- **WHEN** the reviewer builds the evidence
- **THEN** the repository's diff starts with the workflow file the repo
  calls, ahead of files that sort before it

## ADDED Requirements

### Requirement: A Go module is downloaded with the Go it needs

RV-FR-019. The reviewer SHALL download a Go module version whose `go`
line needs a newer Go than the runner's, by letting go fetch that
toolchain. The download, and any toolchain it fetches, MUST be checked
against the Go checksum database, whatever the runner's Go environment
says. When a module can't be downloaded, the evidence SHALL say it is
missing and give go's reason, fenced.

#### Scenario: A module that needs a newer Go

- **GIVEN** a Go modules PR whose new version's `go` line names a Go
  newer than the runner's
- **WHEN** the reviewer builds the evidence
- **THEN** the module is downloaded and its diff is shown

#### Scenario: An environment that turns the check off

- **GIVEN** a runner whose environment sets `GOSUMDB=off`, or exempts
  modules with `GONOSUMDB`, `GOPRIVATE` or `GOINSECURE`
- **WHEN** the reviewer downloads a module
- **THEN** the download still uses `sum.golang.org`, with no module
  exempted

#### Scenario: A module that can't be downloaded

- **GIVEN** a Go modules PR whose new version the proxy doesn't have
- **WHEN** the reviewer builds the evidence
- **THEN** the evidence says the module is missing, with go's error
