# Proposal: Make the reviewer's live approvals count

## Why

In live mode the reviewer posts APPROVE reviews, but on bump-bot they don't satisfy the required review, so no Dependabot PR merges without a person (unbound-force/unbound-force#1237).

The evidence is from 2026-12-10:
- The first live run approved zero-dot-force/bump-bot#23 at its head, 2a4c7dc.
- The PR's review decision stayed `REVIEW_REQUIRED`.
- bump-bot's `safe-settings: code repos` ruleset on main requires one approving review. GitHub counts approvals only from accounts with write access to the repository.
- The uf-bump-bot App is installed with `contents: read`, `pull_requests: write` and `checks: read`.

The merge gate would turn auto-merge on after #23's cooldown, and GitHub would then wait for a person's approval. A REQUEST_CHANGES review from the App does block; only the approving half of live mode is missing.

## What Changes

Option A, chosen by the maintainer on 2026-12-10. It widens what the App's key can do. Options B to E are compared in `design.md`.

- **The reviewer App gets `contents: write`.**
  - Its approvals then count toward the required review.
  - The ruleset and the merge gate don't change.
- **The reviewer's token is downscoped.** The caller mints it with `permission-contents: read`, `permission-pull-requests: write` and `permission-checks: read`. A run of the reviewer can't push, even though the key could mint a token that can.
- **README:**
  - The reviewer's App permissions: `contents: write` where approvals must count, read otherwise.
  - The downscoped token in the caller example.
  - Shadow mode needs only read.

## Capabilities

### New Capabilities
- None.

### Modified Capabilities
- `reviewer`: a live approval satisfies a required approving review.

## Impact

- **Changes outside this repo (the user's clicks):**
  - The uf-bump-bot App's permission settings.
  - Accepting the new permission on each installation, starting with zero-dot-force.
- **This repo:** README only. The action already takes any token.
- **unbound-force/dependency-ops:** add the `permission-*` inputs to `reviewer.yml`.
- **unbound-force/website:** a fresh per-change tracker for this
  change naming the approval-counting scope (house title style:
  'docs: bump-bot reviewer — ... (reviewer-approval-counts)'),
  due before the implementing PR merges. Task 4.2 records it,
  including that it was filed late (see Cross-Repo Documentation).
- **Larger blast radius for the key.** The App key, in dependency-ops' `bump-bot` environment, can mint a token that pushes to any branch of every repo the App is installed on.
  - Rulesets still block direct pushes to main; the ruleset has no bypass actors.
  - A push by the App to a Dependabot branch makes it the last pusher. `require_last_push_approval` then refuses its own approval.

## Constitution Alignment

Assessed against the Unbound Force org constitution (v1.3.1):
principles I–V, and the Development Workflow chapter's cross-repo
documentation and gatekeeping integrity rules.

### I. Autonomous Collaboration

**Assessment**: PASS

This closes the last step between the reviewer's verdict and an unattended merge.

### II. Composability First

**Assessment**: PASS

Adopters choose the App's permissions. Shadow-only adopters keep read access.

### III. Observable Quality

**Assessment**: PASS

The approval that counts is the reviewer's own review, with its verdict JSON. It is not a mirror posted by another identity.

### IV. Testability

**Assessment**: PASS

The change is verifiable on a live PR. Once the permission is granted, #23's existing approval should move its review decision to `APPROVED`.

### V. Security by Default

**Assessment**: PASS

Granting `contents: write` widens the key's reach: this is the
least-privilege cost of option A, priced in Design's risks and
trade-offs. The control is the downscoped run token (`contents: read`,
`pull_requests: write`, `checks: read`): a reviewer run never holds the
push power the key could mint. Rulesets still block direct pushes to
main, the ruleset has no bypass actors, and
`require_last_push_approval` refuses the App's approval of its own
push.

### Development Workflow: Cross-Repo Documentation

**Assessment**: PASS, deviation recorded (the tracker was filed late)

A live APPROVE now satisfies a required review, so this change is
user-facing: a tracker in unbound-force/website is required before the
implementing PR merges. Task 4.2 opens a fresh one; #516's scope is
shadow mode and #589's is the live verdicts, so neither tracks
approval counting.

Recorded deviation (2026-12-14): the timing was missed.
unbound-force/website#700 was filed after the implementing PRs (#56,
#65 and unbound-force/dependency-ops#5) had merged. The tracker now
exists, but it didn't precede the merges this entry assumed.

### Development Workflow: Gatekeeping Integrity

**Assessment**: PASS

No gate moves: changing the ruleset or the merge gate is a Design
non-goal. Thresholds, rules and bypass actors are untouched, and a
wrong approval still meets the merge gate's cooldowns, vulnerability
check, required checks and circuit breaker.
