# Design: Merge with a token whose events start workflows

## Context

`merge-gate.yml` turns auto-merge on and off with `gh pr merge --auto --match-head-commit` using `GITHUB_TOKEN`. GitHub's "GITHUB_TOKEN" docs say its events "will not create a new workflow run", with exceptions for `workflow_dispatch`, `repository_dispatch` and approval-gated `pull_request` runs. The auto-merge docs don't say whose identity performs the merge. The Dependabot automation docs show a `GITHUB_TOKEN` auto-merge without mentioning downstream workflows.

The uf-bump-bot App's installation has `contents: write` and `pull_requests: write`. Its key is only in dependency-ops' `bump-bot` environment, which only dependency-ops' main can use. GitHub's docs recommend an App installation token or a PAT "to trigger events that require a token".

## Goals / Non-Goals

### Goals
- A merge the gate enables starts the base branch's `push` workflows, as a person's merge would.
- The App key stays in dependency-ops.
- One gate implementation for adopters with and without an App.

### Non-Goals
- Merge queues. `GITHUB_TOKEN` can't enqueue at all; an App can. Merge queues are out of scope until an adopter needs them.
- Changing what the gate checks, apart from one declared diff: the dependency review's severity floor rises from the incumbent's effective default — high and critical only — to every severity (see Decisions).

## Verification (done 2026-12-11)

The probe ran in jflowers/automerge-probe, made public because a free account's private repos can't require checks or use auto-merge. Result:
- **`GITHUB_TOKEN` PR:** merged as `github-actions[bot]`, no `push` run, head branch not deleted.
- **User-token control:** merged as the user, `push` ran.

GitHub performs an auto-merge as the identity that enabled it. The setup, for the record:

Setup:
- One required status check.
- Auto-merge allowed.
- A `push: main` workflow that only logs.
- A `workflow_dispatch` workflow that runs `gh pr merge --auto --rebase` on a given PR with `GITHUB_TOKEN`.

The test is a PR whose required check takes a minute. Dispatch the workflow, let the check pass, and see whether the push workflow ran on the merge commit. Running the same flow with an App token gives the control.

The control used a user token rather than an App token. App installation tokens are what GitHub's docs recommend for starting workflows. Task 4.3 confirms it on bump-bot's first gated merge.

## Options

### A. Run the gate centrally with the App's token (recommended)

dependency-ops runs a `gate/` composite action hourly for each repo in its matrix, with an App token, the same way it runs `review/`.

- **For:**
  - The key doesn't spread.
  - Auto-merge is enabled by the App, whose events start workflows.
  - It mirrors the reviewer, so it adds one more job rather than a new pattern.
- **Against:**
  - Hourly rather than event-driven.
  - The dependency review step has to change.
  - The gate code has to move out of the reusable workflow into scripts.

### B. Keep the gate in each repo, with an App token from a secret

The reusable workflow takes an optional token secret. For UF that means the App key, or a token minted from it, as an org or repo secret.

- **Against:** any workflow in a target repo can read the secret. A collaborator with write access could exfiltrate a key that writes contents across every installed repo. Rejected for UF; acceptable for an adopter with one repo who accepts the risk.

### C. Dispatch the push workflows after the merge

The gate notices the merge on its next run and calls `workflow_dispatch` on the base branch's push workflows; `workflow_dispatch` is allowed from `GITHUB_TOKEN`.

- **Against:**
  - Every push workflow needs a `workflow_dispatch` trigger.
  - The gate has to know which workflows those are.
  - Tools that read the push event (release-please, changelog generators) see a different event.

  Rejected.

### D. Accept the gap and document it

- **For:** no work.
- **Against:** releases and deploys silently wait for the next human merge. Fallback if A is declined.

## Decisions

- **Probe before building.** The fix is a sizeable refactor, resting on behaviour the docs don't state. The probe confirmed it.
- **A.** It is the only option that keeps the key in one environment and needs nothing from the target repo's workflows.
- **The compare API replaces `dependency-review-action`, and the severity threshold rises with it — declared.** The incumbent's effective configuration: `actions/dependency-review-action` v5.0.1 (pinned at bbc44d14a204704ccc493733616cd1e93a0321ec) run with only `base-ref`, `head-ref` and `comment-summary-in-pr` set — no `fail-on-severity` input, so its documented default failed the high and critical only. The replacement uses `GET /repos/{owner}/{repo}/dependency-graph/compare/{base}...{head}`, failing on any added dependency with a vulnerability of any severity. The action can't review another repository, and the API is what it calls. The stricter floor is deliberate: it matches the README's existing "no known vulnerabilities" claim, and the Non-Goal scopes it as this declared diff. Consequence: a Dependabot bump carrying only a moderate advisory now stays off auto-merge where the incumbent's default let it through; a person can still merge it by hand.
- **The disable path keys on the acting identity.** The gate resolves the token's authenticated login at run time, and that identity owns every claim the gate makes on a merge: turning auto-merge off, the breaker, the cooldown re-checks. One predicate serves the `GITHUB_TOKEN` wrapper, the App central gate and an adopter's own App; a literal `github-actions[bot]` match silently stops applying once the App does the enabling. After enabling, the gate reads auto-merge back and asserts the enabler is the acting identity; a mismatch logs loudly and disables, so the breaker cannot fail open.
- **One gate per repo — the in-repo caller goes first.** When dependency-ops adopts a repo, that repo's in-repo caller is removed *before* the repo joins the central matrix. A second gate is not harmless: in any window where both run, the event-driven in-repo `GITHUB_TOKEN` gate (`bump-bot.yml`'s pull_request_review, synchronize/reopened and hourly cron) reaches the enable first, the central gate then leaves that enablement alone under the leave-alone rule, and every gated merge in the window performs as `github-actions[bot]` — starting no push workflows, the gap this change exists to close — while the logs read as designed behaviour. Removing the caller first fails closed: the repo is briefly ungated, and a merge waits at most one hourly cycle. Task 3.1's README warns that running both paths silently negates the App path.

## Risks / Trade-offs

- **A token that can merge** exists for the gate job's duration, in dependency-ops only. The gate job runs no model and checks out no PR code.
- **A gate outage stops merges, not reviews.** If dependency-ops' gate job fails, nothing merges until it's fixed. That fails closed.
- **An hour to turn auto-merge off** after a condition stops holding. A new head can't merge on an old approval anyway (`--match-head-commit`, stale-review dismissal). The breaker takes up to an hour to bite instead of minutes. A person can still turn auto-merge off by hand at once.
