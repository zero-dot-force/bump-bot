# Reviewer Capability Delta — eval-scrub-followups

## MODIFIED Requirements

### Requirement: The nightly scrubs the key from what it uploads

The nightly eval SHALL scrub the EnMaaS provider key from every file under
`$EVAL_OUT` before the results are uploaded or summarized, and SHALL upload
the results, and write the eval summary into the job summary, only when
the scrub has succeeded. The scrub MUST run however the fixtures run ended.
The key MUST be read from the step's environment — never from argv, never
printed — and MUST be matched as a literal string over each whole file.
The scrub MUST fail when `$EVAL_OUT` holds anything but regular files and
directories.

Previously: the first sentence ended at "before the results are uploaded",
the second said only "SHALL upload the results only when the scrub has
succeeded", and the third ended at "matched as a literal string". The job
summary, a key spanning lines and non-regular files were not covered. The
last three scenarios are new; the first four are unchanged.

#### Scenario: A component prints the key into the results

- **GIVEN** the nightly's fixtures run, whose output is teed into
  `$EVAL_OUT/run.log`
- **WHEN** a component has written the key into any file under `$EVAL_OUT`
- **THEN** every copy is replaced with `***` before the artifact is
  uploaded, and the uploaded artifact holds no raw copy of the key

#### Scenario: The scrub fails

- **GIVEN** the scrub step ran however the fixtures run ended
- **WHEN** the scrub has not succeeded — a copy of the key remains, the
  key helper failed, or a pass errored
- **THEN** the `Upload results` step is skipped and no artifact is created

#### Scenario: The fixtures fail but the scrub succeeds

- **GIVEN** the fixtures run failed and the scrub ran under `if: always()`
- **WHEN** the scrub succeeds
- **THEN** the results are still uploaded for inspection, holding `***` in
  place of every copy of the key

#### Scenario: The key holds metacharacters

- **GIVEN** a key containing regular-expression, shell, or JSON
  metacharacters
- **WHEN** the scrub and verification passes run
- **THEN** the key is matched as a literal string: only the key's exact
  bytes are rewritten, and the verification pass still detects any
  remaining copy

#### Scenario: The scrub fails before the summary

- **GIVEN** a run whose scrub did not succeed
- **WHEN** the job summary is written
- **THEN** it says the results are withheld and holds nothing from
  `$EVAL_OUT`

#### Scenario: The key holds a newline

- **GIVEN** a key whose bytes include a newline
- **WHEN** the scrub and verification passes run
- **THEN** every copy is replaced across the line break, and a line
  holding only part of the key is left alone

#### Scenario: The results hold a symlink

- **GIVEN** `$EVAL_OUT` holding a symlink or another node that isn't a
  regular file or directory
- **WHEN** the scrub runs
- **THEN** it fails, naming the path and printing none of the key, and no
  artifact is uploaded
