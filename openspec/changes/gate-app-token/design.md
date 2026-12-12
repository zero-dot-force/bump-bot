# Design: Merge with a token whose events start workflows

## Context

`merge-gate.yml` turns auto-merge on and off with
`gh pr merge --auto --match-head-commit` using `GITHUB_TOKEN`.
GitHub's "GITHUB_TOKEN" docs say its events "will not create a new
workflow run", with exceptions for `workflow_dispatch`,
`repository_dispatch` and approval-gated `pull_request` runs. The
auto-merge docs don't say whose identity performs the merge. The
Dependabot automation docs show a `GITHUB_TOKEN` auto-merge without
mentioning downstream workflows.

The uf-bump-bot App's installation has `contents: write` and
`pull_requests: write`. Its key is only in dependency-ops' `bump-bot`
environment, which only dependency-ops' main can use. GitHub's docs
recommend an App installation token or a PAT "to trigger events that
require a token".

## Goals / Non-Goals

### Goals
- A merge the gate enables starts the base branch's `push` workflows,
  as a person's merge would.
- The App key stays in dependency-ops.
- One gate implementation for adopters with and without an App.

### Non-Goals
- Merge queues. `GITHUB_TOKEN` can't enqueue at all; an App can.
  Merge queues are out of scope until an adopter needs them.
- Changing what the gate checks. The dependency review moves to
  another API with the same every-severity floor (D3).
- Reading a target repo's own `BUMP_BOT_BREAKER`. It would need the
  App to hold `actions_variables: read`, a new permission (Risks).

## Verification (done 2026-12-11)

The probe ran in jflowers/automerge-probe, made public because a free
account's private repos can't require checks or use auto-merge.

Setup:
- One required status check that takes about a minute.
- Auto-merge allowed.
- A `push: main` workflow that only logs.
- A `workflow_dispatch` workflow that runs
  `gh pr merge --auto --rebase` on a given PR with `GITHUB_TOKEN`.

Result:
- **`GITHUB_TOKEN` PR:** merged as `github-actions[bot]`, no `push`
  run, head branch not deleted.
- **User-token control:** merged as the user, `push` ran.

GitHub performs an auto-merge as the identity that enabled it.

**Unverified:** the control used a user token, not an App installation
token. App installation tokens are what GitHub's docs recommend for
starting workflows, but no run here has shown it. Task 4.3 confirms it
on bump-bot's first merge the App enabled, and the probe repo stays
until then (task 4.4), so a failure can be iterated on cheaply.

## Options

### A. Run the gate centrally with the App's token (chosen)

dependency-ops runs a `gate/` composite action hourly for each repo in
its matrix, with an App token, the same way it runs `review/`.

- **For:**
  - The key doesn't spread.
  - Auto-merge is enabled by the App, whose events start workflows.
  - It mirrors the reviewer, so it adds one more job rather than a new
    pattern.
- **Against:**
  - Hourly rather than event-driven.
  - The dependency review step has to change.
  - The gate code has to move out of the reusable workflow into
    scripts.

### B. Keep the gate in each repo, with an App token from a secret

The reusable workflow takes an optional token secret. For UF that
means the App key, or a token minted from it, as an org or repo
secret.

- **Against:** any workflow in a target repo can read the secret. A
  collaborator with write access could exfiltrate a key that writes
  contents across every installed repo. Rejected for UF; acceptable
  for an adopter with one repo who accepts the risk. The README warns
  against it, since `gate/`'s `github-token` input makes it one line
  away.

### C. Dispatch the push workflows after the merge

The gate notices the merge on its next run and calls
`workflow_dispatch` on the base branch's push workflows;
`workflow_dispatch` is allowed from `GITHUB_TOKEN`.

- **Against:**
  - Every push workflow needs a `workflow_dispatch` trigger.
  - The gate has to know which workflows those are.
  - Tools that read the push event (release-please, changelog
    generators) see a different event.

  Rejected.

### D. Accept the gap and document it

- **For:** no work.
- **Against:** releases and deploys silently wait for the next human
  merge. Fallback if A fails task 4.3.

## Decisions

- **D1. Probe before building.** The fix is a sizeable refactor,
  resting on behaviour the docs don't state. The probe confirmed it.

- **D2. Option A, chosen by the maintainer on 2026-12-11.** It is the
  only option that keeps the key in one environment and needs nothing
  from the target repo's workflows.

- **D3. The compare API replaces `dependency-review-action`; the
  floor is unchanged.** The incumbent runs
  `actions/dependency-review-action` v5.0.1 (the tag resolves to
  bbc44d14a204704ccc493733616cd1e93a0321ec) with only `base-ref`,
  `head-ref` and `comment-summary-in-pr` set. Its effective
  `fail-on-severity`, derived at that SHA on 2026-12-12:
  - `action.yml` declares the input `required: false` with no
    `default:`, so the runner passes an empty value;
  - `src/config.ts` reads it with `getOptionalInput`, which returns
    `undefined` for an empty value;
  - `src/schemas.ts` parses it with `SeveritySchema`, which is
    `z.enum(SEVERITIES).default('low')`;
  - the README's input table gives the default as `low`.

  So the incumbent fails on any vulnerability. Four review-stream
  learnings recorded it as high and critical only; they are marked
  superseded by `gatekeeping-20261212T163000-jay-flowers`, which
  records this derivation. The replacement calls
  `GET /repos/{owner}/{repo}/dependency-graph/compare/{base}...{head}`
  — the API the action itself calls, which works for any repository
  the token can read — and blocks any added dependency with a
  vulnerability of any severity. A vulnerability only in a removed
  dependency doesn't block.

  The review fails closed. The compare API needs the dependency graph
  on in the target repo; when it is off, or the call fails (rate
  limit, 5xx, 403), or the response doesn't parse, the review fails,
  auto-merge stays off, and the log names the error. The README lists
  the dependency graph as a prerequisite.

- **D4. The gate's identity is an input, checked by a read-back.**
  Every claim the gate makes on an auto-merge — turning it off, the
  breaker, the cooldown re-checks — is keyed on `gate-login`, the
  login its token acts as. A literal `github-actions[bot]` match
  silently stops applying once the App does the enabling. The caller
  knows the login (`create-github-app-token`'s `app-slug` output plus
  `[bot]`, or `github-actions[bot]` for `GITHUB_TOKEN`), so the gate
  takes it as a required input rather than inferring it; an empty
  value stops the run before it touches a PR.

  After enabling, the gate reads the PR's
  `auto_merge.enabled_by.login` back. If it isn't `gate-login`, or
  can't be read, the gate turns auto-merge off and fails the run,
  naming both logins. A wrong `gate-login` therefore fails on the
  first enable instead of leaving the breaker without a way to turn
  that auto-merge off.

- **D5. The gate takes over its predecessors' auto-merge.** Auto-merge
  is persistent PR state. Removing the in-repo caller doesn't turn off
  what it enabled, and under D4 the central gate would leave that
  alone: such a PR would merge as `github-actions[bot]`, start no
  push workflows, and stay out of the breaker's reach — the gap this
  change closes. #23 can be in that state at cutover.

  So `gate/` takes `adopt`, a list of logins whose auto-merge it
  treats as its own. For such a PR it turns auto-merge off; if every
  condition holds, it then turns it back on as itself and reads it
  back (D4). The breaker and cooldown re-checks therefore reach those
  PRs too. dependency-ops sets `adopt: github-actions[bot]` and keeps
  it: every repo that joins later is cleaned up on the gate's first
  pass, with no one-off step to forget. The `GITHUB_TOKEN` wrapper
  adopts nobody.

  This was preferred to a rollout task that turns off the old gate's
  auto-merge by hand: that only covers the PRs open at that moment,
  and is a step per repo.

- **D6. One gate per repo — the in-repo caller goes first.** When
  dependency-ops adopts a repo, that repo's in-repo caller is removed
  *before* the repo joins the central matrix. While both run, the
  event-driven in-repo gate reaches each enable first, and a PR whose
  required checks have passed merges at once, as
  `github-actions[bot]`, before the hourly central gate can take it
  over. Removing the caller first fails closed for PRs without
  auto-merge: they wait until the repo joins the matrix (task 4.2)
  and the next hourly run. PRs the old gate already switched on are
  not covered in that window (Risks); the central gate's first pass
  takes them over (D5).

- **D7. The token reaches `gh` only through `GH_TOKEN`.** A freshly
  minted installation token isn't a registered secret.
  `create-github-app-token` masks the token it outputs, and the gate
  keeps it that way: the action passes it only as the `GH_TOKEN`
  environment variable, and no script echoes it, puts it in a command
  line or URL, or runs with `set -x`. `scripts/test-gate.sh` checks
  the scripts for all three.

- **D8. The breaker is read where the gate runs.** dependency-ops
  passes its `BUMP_BOT_BREAKER` (an org-level variable, or its own)
  to the gate. A target repo's own variable isn't read (Non-Goals).
  Before a repo joins the matrix, task 4.1 checks the breaker its
  maintainers rely on is set where dependency-ops reads it.

- **D9. Input names.** The action uses kebab-case inputs, the
  convention for actions (`review/` does too). The reusable wrapper
  keeps its existing snake_case inputs (`merge_method`,
  `dependency_review`), so callers don't change, and maps them onto
  the action's.

## Risks / Trade-offs

- **A token that can merge** exists for the gate job's duration, in
  dependency-ops only. The gate job runs no model and checks out no PR
  code.
- **The gate's code runs with the App's authority.** A change merged
  to `gate/` executes with `contents: write` across every installed
  repo. The controls are bump-bot's main-branch protection and
  dependency-ops' full-SHA pin of `gate/`, which a person bumps on
  purpose.
- **A gate outage stops merges, not reviews.** If dependency-ops' gate
  job fails, nothing merges until it's fixed. That fails closed.
- **An hour to turn auto-merge off** after a condition stops holding.
  A new head can't merge on an old approval anyway
  (`--match-head-commit`, stale-review dismissal). The breaker takes
  up to an hour to bite instead of minutes. A person can still turn
  auto-merge off by hand at once.
- **A repo's own maintainers lose their breaker.** A repo-level
  `BUMP_BOT_BREAKER` stops binding once the repo moves to the central
  gate; stopping the bot then needs access to the org variable or to
  dependency-ops. Reading the target's variable would need a new App
  permission; that is a separate decision.
- **Auto-merge the old gate switched on stays live between 4.1 and
  the central gate's first pass.** A PR whose checks pass in that
  window merges as `github-actions[bot]` with no push workflows, and
  no breaker reaches it, since no gate runs for the repo. Keep the
  window short — join the matrix (4.2) right after removing the
  caller (4.1) — and check the repo's open Dependabot PRs for
  auto-merge first; a person can turn any of it off by hand.
- **Adopting `github-actions[bot]` also takes over auto-merge that a
  person switched on through some other `GITHUB_TOKEN` workflow.** The
  two are indistinguishable by login. The gate only takes over
  Dependabot PRs, where the in-repo gate was that workflow.
- **Unverified premise** (Verification): an App-enabled auto-merge
  starting push workflows. Task 4.3 checks it; option D is the
  fallback.
