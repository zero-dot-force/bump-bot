# Proposal: The reviewer refuses incomplete evidence and keeps its text out of the markup

## Why

PR #149 added two reviewer behaviors without an OpenSpec record (#152):

- `evidence.sh` refuses a package whose file names hold control
  characters. Its inventory reads one path per line, so such a name
  could hide a file from the package diff.
- `verdict.sh` turns any such refusal into CHANGES_REQUESTED itself,
  without asking the model.

#149 also escaped the verdict's text before `post.sh` writes it into the
review. Its review found that the escaping still had gaps:

- a backtick in one field could move another field out of its code span
  (#151);
- a summary line could open a code fence (#153);
- the refusal didn't name the package, which matters in a grouped
  update (#155).

This change records #149's behaviors and closes those gaps.

## What Changes

- `review/scripts/evidence.sh`: `pkg_diff` takes the package's name and
  version, and the blocker line names them.
- `review/scripts/post.sh`: every field is HTML-escaped, file names
  included. Backslashes and backticks in table cells are escaped. A
  summary line that would open a code fence is escaped.
- `scripts/test-review.sh`: the refusal test checks the package name. A
  new test puts markup in every field at once.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `reviewer`: two added requirements, for incomplete evidence and for
  the verdict's text in the review.

## Impact

- **Schema-checked verdicts.** `reviewer-live` records schema-checked
  verdicts as an invariant. A refusal's verdict comes from a fixed jq
  template rather than the model, so it skips `check()`. It can only be
  CHANGES_REQUESTED, with HIGH findings, so it can never approve.
- **The evidence requirement.** `reviewer-shadow` requires evidence from
  the old and new packages and their diff. A package that can't be
  diffed reliably is now refused outright, rather than partly shown.
- **Manual overrides.** As the README says, a refusal comes back after a
  rebase, so a maintainer has to override it by hand.
- **Docs.** The refusal and its override are user-facing, so
  unbound-force/website#858 tracks their docs. It was filed on
  2026-12-25, after this change merged (#160).

## Constitution Alignment

Assessed against the Unbound Force org constitution.

### 1. Autonomous Collaboration

**Assessment**: PASS. Refusals still reach the maintainer through the
same posted review, and they now name the package.

### 2. Composability First

**Assessment**: PASS. `evidence.sh` reports blockers through one file,
and `verdict.sh` reads it. `post.sh` changes only how it escapes.

### 3. Observable Quality

**Assessment**: PASS. Each refusal is a HIGH finding in the posted
review, naming the package and the reason.

### 4. Testability

**Assessment**: PASS. `scripts/test-review.sh` covers the refusal, the
verdict without the model, and every field's escaping together. Each
test fails if its fix is reverted.

### 5. Security by Default

**Assessment**: PASS. Evidence that can't be read reliably fails closed,
before the model sees it. Text from untrusted packages can't hide
findings, fake the marker or break the layout. The merge gate never
reads the review's body, only its state.

### Development Workflow: Cross-Repo Documentation

**Assessment**: PASS, deviation recorded (the tracker was filed late)

A refusal is user-facing: in live mode it blocks the merge gate, and
a maintainer has to dismiss it after each rebase. The constitution
requires a tracking issue in `unbound-force/website` before the
implementing PR merges.

Recorded deviation (2026-12-25): the timing was missed.
unbound-force/website#858 was filed after #157 merged. It extends
#589, which covered live mode and override by dismissal. Task 3.1
records it. (Added 2026-12-25, #160 and #162; label conformed
2026-12-27, #262.)
