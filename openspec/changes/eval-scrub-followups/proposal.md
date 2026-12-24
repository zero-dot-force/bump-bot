# Proposal: Close the gaps in the eval key scrub

## Why

The review of PR #172, which added the nightly eval's key scrub
(`eval-scrub-key`), filed six follow-ups. None leaks the key today, but
each is a case the scrub's "fail if any copy is left" contract doesn't
cover:

- #183: the `Write job summary` step ran before the scrub and copied
  `$EVAL_OUT/eval-summary.md` into the job summary unscrubbed. When the
  scrub failed, its fallback text pointed at an artifact the upload gate
  withholds.
- #184: the `:?` guard checks the shell variable, while perl reads
  `$ENV{ENMAAS_KEY}`. A key set but not exported reached perl empty, and an
  empty pattern matches everywhere.
- #185: perl isn't in `mise.toml` or the README, though the scrub and its
  tests need it.
- #186: both passes read line by line, so a key holding a newline was
  neither rewritten nor detected.
- #187: the upload-gate test matched the gate string anywhere in
  `eval.yml`, not on the `Upload results` step.
- #188: `find -type f` skips symlinks, so a symlink in the results was
  neither scrubbed nor flagged.

## What Changes

- `.eval/lib/scrub-key.sh`:
  - exports `ENMAAS_KEY` right after the guard (#184);
  - stops, naming perl, if perl isn't on PATH (#185);
  - stops, naming the path, if the results hold anything but regular
    files and directories (#188);
  - reads each whole file in both passes (`perl -0777`) (#186).
- `.github/workflows/eval.yml`: `Write job summary` moves after the scrub
  and reads the summary only when the scrub succeeded. Otherwise it says
  the results are withheld (#183).
- `README.md`: Development names perl as a requirement besides
  `mise.toml` (#185).
- `scripts/test-review.sh`: tests for each, and the upload-gate test reads
  the `Upload results` step's `if` with yq (#187).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `reviewer`: the scrub requirement now covers the job summary, a key
  holding a newline, and results holding anything but regular files.

### Removed Capabilities

None.

## Impact

On a run whose scrub succeeds, the nightly uploads and summarizes the same
results as before. A run whose results hold a symlink now uploads nothing,
and a failed scrub now also withholds the job summary.

## Constitution Alignment

Assessed against the Unbound Force org constitution.

### 1. Autonomous Collaboration

**Assessment**: PASS: fixes the six follow-ups PR #172's review filed, in
the repo that owns the scrub.

### 2. Composability First

**Assessment**: PASS: the scrub stays one standalone script; the workflow
change is a step move and an `env` read.

### 3. Observable Quality

**Assessment**: PASS: each gap has a regression test in
`scripts/test-review.sh` that fails when its fix is undone.

### 4. Testability

**Assessment**: PASS: the tests run in the repo's existing review test
script, with no network and no key.

### 5. Security by Default

**Assessment**: PASS: every change fails closed: an unexpected node type,
a missing perl or a failed scrub uploads and summarizes nothing; the key
is still read from the environment only and never printed.

Gatekeeping Integrity: the upload gate only tightens; the summary now has
the same gate.

### Development Workflow: Cross-Repo Documentation

Purely internal: CI-only changes to the nightly eval, so the
website-tracker requirement does not apply.
