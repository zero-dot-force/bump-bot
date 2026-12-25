# Design: Make the reviewer's live approvals count

## Context

bump-bot's main branch is protected by the `safe-settings: code repos` ruleset (managed from zero-dot-force/.github). Its `pull_request` rule sets:
- `required_approving_review_count: 1`
- `require_last_push_approval: true`
- `dismiss_stale_reviews_on_push: true`
- `require_code_owner_review: true`, with no CODEOWNERS file, so it has no effect
- no bypass actors

The repo's Actions settings have `can_approve_pull_request_reviews: false`.

GitHub's docs say required approvals come "from people with write permissions in the repository or from a designated code owner" (About protected branches). They don't say what an App needs for its approval to count. #23 shows that `contents: read` isn't enough.

## Goals / Non-Goals

### Goals
- The reviewer's APPROVE review satisfies the required approving review, so a gated PR merges unattended.
- Human PRs keep requiring a reviewer with write access.

### Non-Goals
- Changing the ruleset or the merge gate.
- Fixing the gap where auto-merge enabled with `GITHUB_TOKEN` doesn't start workflows on the merge push.

## Options

### A. Grant the reviewer App `contents: write` (recommended)

The App becomes an actor with write access, the kind whose approval counts.

- **For:**
  - No ruleset or workflow change.
  - The counted approval is the reviewer's own review.
  - The token each run uses can be downscoped back to read.
- **Against:** the key can mint a token that pushes to any branch of every installed repo. The key sits in one environment that only dependency-ops' main can use. The model run gets no token.
  (Verified 2026-12-25, #60: in unbound-force/dependency-ops,
  `BUMP_BOT_APP_KEY` is a secret of the `bump-bot` environment only, not
  of the repo or the org; that environment's one deployment branch
  policy is the branch `main`; and `reviewer.yml` reads the key from
  that environment.)
- **Unverified:**
  - The docs don't say App approvals count with write access; #23 will show it.
  - It's also unknown whether counting depends on the installation's permission or on the token that posted the review. The downscoped token tests that.

### B. The gate mirrors the approval with `GITHUB_TOKEN`

The gate posts its own approval, as `github-actions[bot]`, once the reviewer has approved the head. This is GitHub's documented Dependabot pattern (`gh pr review --approve` with `GITHUB_TOKEN`).

- **Needs:** "Allow GitHub Actions to create and approve pull requests" turned on in each adopting repo. The org's policy may also need changing.
- **Against:**
  - The setting lets any workflow with a write token approve PRs, in any adopting repo. A collaborator with write access can push a branch whose workflow approves their own PR, which defeats the required review for human PRs.
  - The counted approval is from `github-actions[bot]`, not the reviewer.
  - The docs don't say a `GITHUB_TOKEN` approval satisfies the count.

### C. Put the App on the ruleset's bypass list and have it merge

Use "For pull requests only" mode for the App on the `pull_request` ruleset, and have the App perform the merge.

- **Against:**
  - Merging needs `contents: write` anyway, so this is A plus more.
  - Bypass also skips the ruleset's other pull request rules.
  - Merging would move out of the gate, which runs with `GITHUB_TOKEN` in the target repo, into dependency-ops, which holds the App token.

### D. Keep a person's approval

Live mode stays as it is. The reviewer filters, a person approves with one click, and the gate merges after the cooldown.

- **For:** no new permissions.
- **Against:** not the unattended merge #1237 is for. This is the fallback if A is declined.

### E. Exempt Dependabot PRs from the review count

The docs offer no rule that exempts pull requests by author. "Required reviewers" by file pattern takes teams with write access only, not Apps. Lowering the count to 0 removes review from human PRs too. Rejected.

## Decisions

- **A, chosen by the maintainer on 2026-12-10.** It keeps the counted approval with the reviewer and changes nothing for human PRs. It also contains the key's extra power to one environment that only dependency-ops' main can use.
- **Downscope each run's token.** The reviewer needs to read and review only, so its token says so.

## Risks / Trade-offs

- **A stolen key can push to non-protected branches.**
  - That includes Dependabot branches, but `require_last_push_approval` stops the App approving its own push.
  - Main stays protected. A pushed branch still needs an approval and the required checks.
- **Human PRs rest on the reviewer's filter.** (Added 2026-12-25,
  #59.) Before this change the App's approval counted nowhere, so human
  PRs were protected by structure. After it, the App has write access,
  and the only thing keeping a counting approval off a human PR is the
  reviewer's Dependabot-only selection (`review/scripts/select.sh`). A
  regression there would let the App's approval satisfy the required
  review on any PR. RV-FR-002's scenario "A PR that isn't Dependabot's"
  and the select test in `scripts/test-review.sh` pin that filter, and
  `reviewer-human-pr` restates RV-FR-001's human-PR scenario on it.
- **A wrong approval now merges unattended.** The merge gate's cooldown, its vulnerability check, required checks and `BUMP_BOT_BREAKER` still apply. The cooldown is 14 days for `github_actions`, but for other ecosystems it follows the update type: 3 days for a patch, 7 for a minor and 14 for a major, so a wrong approval of a Go patch has 3 days to be caught (#62).
