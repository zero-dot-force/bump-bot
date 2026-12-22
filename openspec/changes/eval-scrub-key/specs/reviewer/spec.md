# Reviewer Capability Delta — eval-scrub-key

## ADDED Requirements

### Requirement: The nightly scrubs the key from what it uploads

The nightly eval SHALL scrub the EnMaaS provider key from every file under
`$EVAL_OUT` before the results are uploaded, and SHALL upload the results
only when the scrub has succeeded. The scrub MUST run however the fixtures
run ended. The key MUST be read from the step's environment — never from
argv, never printed — and MUST be matched as a literal string.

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
