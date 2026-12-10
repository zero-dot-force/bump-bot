# Proposal: The reviewer, in live mode

## Why

The reviewer has run in shadow mode since 2026-12-07: its verdicts are COMMENT reviews that change nothing. Until its approvals count, no Dependabot PR merges without a person, which is what bump-bot exists to change (unbound-force/unbound-force#1237).

The shadow design set two conditions for live mode. Evals had to cover prompt injection; they do. The eight fixtures in `.eval/`, including `reviewer-injection`, pass nightly on the real model (openspec/changes/reviewer-evals). Shadow verdicts had to be measured; there are few of them: two on one PR (zero-dot-force/bump-bot#23), both APPROVED and both right. Live mode leans on the evals for its evidence, and on the merge gate's cooldowns and circuit breaker for containment.

## What Changes

- `mode: live` on the `review` action.
  - APPROVED is posted as an APPROVE review and CHANGES_REQUESTED as a REQUEST_CHANGES review, on the head commit, with a `mode=live` marker.
  - `shadow` stays the default.
- In live mode, selection counts only the reviewer's APPROVED, CHANGES_REQUESTED and DISMISSED reviews of the head as done:
  - A PR reviewed only in shadow mode gets a live review when its repo switches.
  - A review a maintainer dismissed isn't redone on the same commit.
- An unknown mode is refused before any PR is selected or any model runs.
- README: both modes, how to override a live verdict, and starting a repo in shadow.

## Capabilities

### New Capabilities
- None.

### Modified Capabilities
- `reviewer`: posts verdicts that count, in live mode.

## Impact

- `review/scripts/post.sh`, `select.sh`, `review.sh`, `review/action.yml`, `scripts/test-review.sh`, README.
- Cross-repo docs are tracked in unbound-force/website#589, filed before this change merges (it extends #516, whose scope is shadow mode).
- Callers choose the mode. unbound-force/dependency-ops switches zero-dot-force/bump-bot to live in its own PR. With `BUMP_BOT_REVIEWER` set there, the merge gate starts acting on the approvals.
- A REQUEST_CHANGES review from the App blocks merging wherever approving reviews are required, until a maintainer dismisses it.

## Constitution Alignment

Assessed against the Unbound Force org constitution: principles I–V, and the Development Workflow chapter's cross-repo documentation rule.

### I. Autonomous Collaboration

**Assessment**: PASS

A Dependabot PR can now go from opened to merged with no person involved, through artifacts the gate already reads: the reviewer's review state on the head SHA. The verdict JSON and a `mode=live` marker ride along in each review.

### II. Composability First

**Assessment**: PASS

The mode is a caller input with a safe default, so each adopter chooses when, and per repository. The merge gate is unchanged.

### III. Observable Quality

**Assessment**: PASS

Every live verdict is a review on the PR with its findings and the full verdict JSON. The nightly evals keep measuring the same agent and command.

### IV. Testability

**Assessment**: PASS

`scripts/test-review.sh` covers:
- both live events;
- the live marker;
- live selection with shadow, approved, change-requested and dismissed reviews of the head, and an older approval;
- refusal of an unknown mode.

It all runs against fakes.

### V. Security by Default

**Assessment**: PASS

The reviewer's constraints don't change: no tools, no token, schema-checked verdicts, and no APPROVED verdict with a CRITICAL or HIGH finding. An approval alone merges nothing. The gate still requires:
- Dependabot-only verified commits;
- the update type's cooldown;
- no known vulnerabilities;
- required status checks;
- the circuit breaker off.

Live mode is opt-in per caller.

### Development Workflow: Cross-Repo Documentation

**Assessment**: PASS

Live mode is user-facing — an APPROVE now flips auto-merge on — so the constitution requires a tracking issue in `unbound-force/website` before the implementing PR merges. unbound-force/website#589 is that issue; it extends #516, whose scope stops at shadow mode. Task 3.2 in tasks.md records it.
