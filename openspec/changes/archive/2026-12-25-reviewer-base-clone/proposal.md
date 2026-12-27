# Proposal: Read each PR's dependency uses from its own base branch

## Why

`review/scripts/review.sh` cloned the repository's default branch once
and gave that clone to every PR, while the evidence calls what it greps
"Lines in the repo's base branch". For a PR against a maintenance
branch, the model judged the dependency's uses in code the PR never
merges into (#15). The merge gate already reads each PR's `.base.ref`
for the same reason.

## What Changes

- `review/scripts/review.sh`: reads each PR's base branch and gives
  `evidence.sh` a shallow clone of it, cloning each branch once. A PR
  whose base can't be read or cloned fails alone, like any other
  per-PR failure.
- `review/scripts/evidence.sh`: its header and the line under the
  usage heading say "the PR's base branch". The heading itself, "How
  this repo uses it", is unchanged (#234).
- `scripts/fakes.sh`: the fake `gh repo clone` serves
  `$FAKE/clone@<branch>` for `--branch`, and logs each clone.
- `scripts/test-review.sh`: a test of review.sh's loop with stub
  select and evidence scripts.
- `README.md`: the evidence step says it reads the PR's base branch.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `reviewer`: RV-FR-003 reads the dependency's uses from the PR's base
  branch.

### Removed Capabilities

None.

## Impact

For PRs against the default branch, the evidence is the same as
before. Each run makes one more API call per PR, for its base branch,
and one shallow clone per distinct base instead of one in all.

Adopters see the change in posted reviews: PRs against another branch
get that branch's usage, and the usage line now names the PR's base
branch. unbound-force/website#860 tracks the docs, filed on 2026-12-25,
after this change merged (#232).

## Constitution Alignment

Assessed against the Unbound Force org constitution.

### 1. Autonomous Collaboration

**Assessment**: PASS: fixes a review finding in the repo that owns the
reviewer.

### 2. Composability First

**Assessment**: PASS: `evidence.sh`'s interface is unchanged; it still
takes one checkout in `CLONE`.

### 3. Observable Quality

**Assessment**: PASS: a PR whose base branch can't be checked out
fails with an error naming the PR and the branch.

### 4. Testability

**Assessment**: PASS: `scripts/test-review.sh` runs review.sh's loop
against the fake `gh`, and fails with the fix undone.

### 5. Security by Default

**Assessment**: PASS: each clone's directory is named by a hash of the
branch name, so no branch name can choose a path. A failed clone is
removed, so no later PR reads a partial one.

### Development Workflow: Cross-Repo Documentation

**Assessment**: PASS, deviation recorded (the tracker was filed late)

The change alters the evidence adopters see in posted reviews, so
the constitution requires a tracking issue in `unbound-force/website`
before the implementing PR merges.

Recorded deviation (2026-12-25): the timing was missed.
unbound-force/website#860 was filed after #228 merged. It refines
#516, which covered the evidence step. Task 3.1 records it. (Added
2026-12-25, #232; label conformed 2026-12-27, #262.)
