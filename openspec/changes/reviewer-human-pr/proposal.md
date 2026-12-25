# Proposal: Pin RV-FR-001's human-PR scenario to the reviewer's filter

## Why

RV-FR-001's scenario "A human PR" says a person's PR "still needs an
approval from someone with write access". Since
`reviewer-approval-counts` gave the App write access, the App itself is
someone with write access, so the scenario no longer says what keeps
its approval off human PRs: the reviewer never reviews them (#59).

## What Changes

- `specs/reviewer/spec.md` (delta): the scenario's THEN says the
  reviewer posts no review on a human PR, so the App's approval never
  reaches it, and the PR still needs a person's approval.
- The archived `reviewer-approval-counts` design records the shift in
  its Risks, dated, in the same PR.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `reviewer`: RV-FR-001's human-PR scenario.

### Removed Capabilities

None.

## Impact

No behaviour, script or test changes. RV-FR-002's scenario "A PR that
isn't Dependabot's" and the select test in `scripts/test-review.sh`
already pin the filter this scenario now rests on.

## Constitution Alignment

Assessed against the Unbound Force org constitution.

### 1. Autonomous Collaboration

**Assessment**: PASS: closes a review finding in the repo that owns the
spec.

### 2. Composability First

**Assessment**: PASS: no interfaces change.

### 3. Observable Quality

**Assessment**: PASS: the scenario now names the property that
protects human PRs.

### 4. Testability

**Assessment**: PASS: the select test already checks the property the
scenario states.

### 5. Security by Default

**Assessment**: PASS: the spec now says plainly that human PRs depend
on the Dependabot-only filter, so a change to that filter reads as the
security change it is.

### Development Workflow: Cross-Repo Documentation

Purely internal: a scenario's wording in this repo's spec, with no
behaviour change, so the website-tracker requirement does not apply.
