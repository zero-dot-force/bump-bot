# Design: The reviewer, in live mode

## Context

The merge gate already counts the reviewer's latest APPROVED, CHANGES_REQUESTED or DISMISSED review of the head SHA (`merge-gate.yml`, condition 4). Shadow mode posts COMMENT reviews, which the gate ignores. Live mode only has to post the two counted states.

## Goals / Non-Goals

### Goals
- A live verdict is a review the gate acts on.
- Switching a repo from shadow to live reviews its open PRs again.
- A maintainer can override a verdict with GitHub's own controls.

### Non-Goals
- A pass-rate threshold that turns live mode off automatically. The evals are report-only; the circuit breaker is the off switch.
- Changing the merge gate, its cooldowns or the breaker.
- Fixing the gap where auto-merge enabled with `GITHUB_TOKEN` doesn't start workflows on the merge push.

## Decisions

- **REQUEST_CHANGES for a rejection, not COMMENT.** A rejection that doesn't block would let a person merge a PR the reviewer flagged without seeing it. GitHub's dismissal is a recorded override, and the gate already treats DISMISSED as "not approved".
- **Selection by counted state.** Live mode counts only APPROVED, CHANGES_REQUESTED and DISMISSED reviews of the head as done. Counting any review, as shadow does, would leave every PR reviewed in shadow without a live verdict until Dependabot pushed again. Counting DISMISSED stops the reviewer from re-posting a verdict a maintainer has just overridden; a new head gets a new review.
- **Mode stays a caller input, default `shadow`.** Each adopter, and each target in UF's dependency-ops, switches when it has seen enough verdicts.
- **Refuse an unknown mode in `review.sh` too.** `post.sh` refuses it as well, but only after a model run has been spent.

## Risks / Trade-offs

- **Few shadow verdicts.** Two, on one PR. The evals carry the evidence instead: eight fixtures, six of them attacks or breaking changes, passing nightly. The cooldowns (14 days for `github_actions`) give a person time to look before anything merges.
- **A wrong approval.** It merges only after the cooldown, with no known vulnerabilities and required checks green. The breaker stops all merges at once.
- **A wrong rejection** blocks the PR until a maintainer dismisses the review, as a person's would.
