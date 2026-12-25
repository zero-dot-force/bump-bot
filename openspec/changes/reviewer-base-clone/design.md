# Design: Read each PR's dependency uses from its own base branch

## Context

`evidence.sh` greps `CLONE` for the dependency's name and shows the
matching lines as the PR's usage. `review.sh` made `CLONE` one shallow
clone of the default branch, shared by every selected PR (#15).

## Goals / Non-Goals

### Goals

- Each PR's usage comes from the branch it merges into.
- No more clones than distinct base branches.

### Non-Goals

- Changing `evidence.sh`'s interface. It and the eval fixtures still
  pass one checkout in `CLONE`.
- Reading usage at the base commit the PR was opened from; the tip of
  the base branch is what the merge lands on.

## Decisions

**Clone in review.sh, per base.** review.sh reads
`repos/$REPO/pulls/$n`'s `.base.ref` before it calls `evidence.sh`,
and clones that branch with `--depth 1 --branch` the first time it
sees it. Cloning in `evidence.sh` instead would change the interface
the eval fixtures use, and couldn't share a clone between PRs.

**Name clones by hash.** A clone lives at
`$root/clone-<git hash-object of the branch name>`. Branch names hold
slashes and other characters, and a hash maps each to one safe path.

**Fail the PR, not the run.** A PR whose base can't be read or cloned
counts as failed, the loop goes on, and the run fails at the end, as
for every other per-PR failure. A failed clone's directory is removed,
so a later PR on the same base tries again rather than reading a
partial clone.

## Risks / Trade-offs

**More API calls and clones.** One `pulls/N` read per PR, and one
shallow clone per distinct base. Most repos have one base, so the
clone count is usually unchanged.

## Coverage strategy

`scripts/test-review.sh` runs a copy of `review/scripts` with stub
`select.sh` (PRs 7 to 10) and `evidence.sh` (logs each PR and its
clone's branch). PRs 7 and 9 target `main`, 8 targets `maint/1.x`, and
10's base can't be read. The test checks each PR got its own base, two
clones were made, and only #10 failed. It fails with the fix undone.
