# Proposal: Make the eval key scrub fail on files it skipped

## Why

The review of PR #215 (`eval-scrub-followups`) filed two LOW follow-ups.
Neither can happen in the nightly today, where nothing writes to the
results while the scrub runs, but each lets a file leave the scrub
unchecked while it reports success:

- #217: perl skips a file it can't open, warns and still exits 0. Both
  passes would miss that file, and the scrub would succeed.
- #218: the odd-node check, the scrub pass and the verify pass are
  separate `find` traversals. A regular file that turns into a symlink
  after the check is skipped by both passes' `-type f`, and the scrub
  would succeed.

## What Changes

- `.eval/lib/scrub-key.sh`:
  - captures each pass's error output, and fails, printing it, when a
    pass wrote any or exited non-zero (#217);
  - runs the odd-node check again after the verify pass (#218).
- `scripts/test-review.sh`: a test for each.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `reviewer`: the scrub requirement now fails on a file a pass couldn't
  read, and checks for odd nodes after its passes as well as before.

### Removed Capabilities

None.

## Impact

A run whose scrub succeeds uploads and summarizes the same results as
before. A run where perl can't read a result file, or where a file turns
into a symlink during the scrub, now withholds the results.

## Constitution Alignment

Assessed against the Unbound Force org constitution.

### 1. Autonomous Collaboration

**Assessment**: PASS: fixes the two follow-ups PR #215's review filed,
in the repo that owns the scrub.

### 2. Composability First

**Assessment**: PASS: the scrub stays one standalone script with the
same interface.

### 3. Observable Quality

**Assessment**: PASS: each gap has a regression test in
`scripts/test-review.sh` that fails when its fix is undone.

### 4. Testability

**Assessment**: PASS: the tests run in the repo's existing review test
script, with no network and no key.

### 5. Security by Default

**Assessment**: PASS: both changes fail closed; the key is still read
from the environment only and never printed.

Gatekeeping Integrity: the upload gate only tightens.

### Development Workflow: Cross-Repo Documentation

Purely internal: CI-only changes to the nightly eval, so the
website-tracker requirement does not apply.
