# Reviewer Capability Delta — eval-scrub-audit

## MODIFIED Requirements

### Requirement: The nightly scrubs the key from what it uploads

The nightly eval SHALL scrub the EnMaaS provider key from every file
under `$EVAL_OUT` before the results are uploaded or summarized, and
SHALL upload the results, and write the eval summary into the job
summary, only when the scrub has succeeded. The scrub MUST run however
the fixtures run ended. The key MUST be read from the step's
environment, never from argv and never printed, and MUST be matched as a
literal string over each whole file.

Previously: the requirement ended with "The scrub MUST fail when
`$EVAL_OUT` holds anything but regular files and directories." That rule
moved to the added requirement "The key scrub fails on what it can't
check". The scenarios are unchanged.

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

## ADDED Requirements

### Requirement: The key scrub fails on what it can't check

The nightly's key scrub SHALL fail, printing none of the key, when
`$EVAL_OUT` holds anything but regular files and directories, checked
both before and after its passes, and when either pass couldn't read
every file. A failed scrub withholds the results, as the scrub
requirement says.

#### Scenario: A pass can't read a result file

- **GIVEN** a file under `$EVAL_OUT` that the scrub can't open
- **WHEN** the scrub runs
- **THEN** it fails, naming the pass and printing none of the key, and
  no artifact is uploaded

#### Scenario: A file changes type during the scrub

- **GIVEN** a regular file under `$EVAL_OUT` that becomes a symlink
  after the first check
- **WHEN** the passes finish
- **THEN** the scrub fails, naming the path and printing none of the
  key, and no artifact is uploaded
