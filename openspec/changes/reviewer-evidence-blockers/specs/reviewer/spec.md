## ADDED Requirements

### Requirement: Evidence that can't be read reliably is refused

When a package's files can't be listed reliably (a file name holds a
control character), the reviewer SHALL post CHANGES_REQUESTED without
asking the model. The review SHALL name the package and say why.

#### Scenario: A file name with a newline in it

- **GIVEN** a Dependabot PR whose new package has a file name containing a newline
- **WHEN** the reviewer builds the evidence
- **THEN** the package's diff is not shown, and the reviewer posts CHANGES_REQUESTED with a HIGH finding naming the package, without running the model

#### Scenario: An ordinary package

- **GIVEN** a Dependabot PR whose packages have ordinary file names
- **WHEN** the reviewer builds the evidence
- **THEN** there are no blockers, and the model gives the verdict

### Requirement: The verdict's text can't change the review's markup

The reviewer SHALL escape the summary, categories, descriptions and file
names before it posts them, so that no field can hide the findings, fake
the reviewer's marker, break the findings table, open a code fence, or
move another field out of its code span.

#### Scenario: Markup in every field at once

- **GIVEN** a verdict whose description has an unpaired backtick, whose file name is `</details><!--`, and whose summary has a line starting with three backticks
- **WHEN** the reviewer posts it
- **THEN** the review has exactly one marker, the file name is escaped and stays in its code span, and no code fence opens outside the template's own
