## ADDED Requirements

### Requirement: The package diff shows what runs first

The reviewer SHALL order each package's source diff by what runs:
- the entry point (the action's `action.yml`, or the reusable workflow
  file the repo calls);
- then source;
- then tests;
- then documentation.

Generated, vendored and license-metadata files SHALL get line counts
only. When the diff is cut to its budget, the evidence SHALL name the
file the cut stopped in, and list every changed file it left out, with
its kind.

#### Scenario: An action update with docs, tests and license metadata

- **GIVEN** a Dependabot actions PR whose package changes `action.yml`, source, tests, docs and `.licenses/` files
- **WHEN** the reviewer builds the evidence
- **THEN** the diff shows `action.yml` first, then source, then tests, then documentation, and the `.licenses/` files get line counts only

#### Scenario: A package diff over its budget

- **GIVEN** a package whose source diff is larger than its budget
- **WHEN** the reviewer builds the evidence
- **THEN** the evidence names the file the cut stopped in, and lists every file left out with its kind and counts by kind

#### Scenario: A reusable workflow

- **GIVEN** a Dependabot PR that bumps a reusable workflow pin
- **WHEN** the reviewer builds the evidence
- **THEN** the repository's diff starts with the workflow file the repo calls, ahead of files that sort before it
