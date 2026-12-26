# Design: Pin RV-FR-001's human-PR scenario to the reviewer's filter

## Context

`reviewer-approval-counts` gave the uf-bump-bot App contents write, so
its APPROVE reviews count as the required approving review. RV-FR-001's
scenario "A human PR" predates that reading (#59).

## Goals / Non-Goals

### Goals

- RV-FR-001's human-PR scenario ends in a THEN that the App's own
  write access can't satisfy.

### Non-Goals

- New tests: the select test already shows the reviewer leaves
  non-Dependabot PRs alone.

## Decisions

**Restate the THEN on the filter.** The reviewer posting no review is
the observable property, and the one RV-FR-002 already requires. The
person's approval follows from the repository's rule, and stays in the
THEN as the outcome.

## Risks / Trade-offs

None beyond those the archived `reviewer-approval-counts` design now
records.

## Coverage strategy

`openspec validate --all --strict`. The behaviour is covered by
`scripts/test-review.sh`'s select test ("Dependabot PRs from this repo
whose head the reviewer hasn't reviewed").
