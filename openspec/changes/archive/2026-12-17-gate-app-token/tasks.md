# Tasks: Merge with a token whose events start workflows

## 1. Verify

- [x] 1.1 The user picks a probe repo owner, and creates it or
  approves its creation. (jflowers/automerge-probe, public)
- [x] 1.2 The probe: a `GITHUB_TOKEN`-enabled auto-merge. Record
  whether a `push: main` workflow ran on the merge commit. (No: merged
  as `github-actions[bot]`, no run on 281cb8d.)
- [x] 1.3 The control: the same with a user token. (Ran on 2280561.)
  An App token is confirmed by 4.3.
- [x] 1.4 If 1.2's push workflow ran, replace this change with a
  README note and stop. (It didn't; go on.)

## 2. Gate action

- [x] 2.1 `gate/action.yml` and `gate/scripts/`: the gate's selection,
  facts, repo checks and apply steps, with `repository`,
  `github-token`, `gate-login` (required) and `adopt` inputs. Apply
  keys every turn-off on `gate-login` (MG-FR-002), takes over adopted
  logins' auto-merge (MG-FR-003), and reads the enabler back after
  enabling, failing closed (design, D4). The token reaches `gh` only
  as `GH_TOKEN` (MG-FR-006), and values read from GitHub are data,
  stripped of control characters before they are logged or recorded
  (MG-FR-007). `scripts/test-review.sh`'s drift check
  reads its parse lines from `gate/scripts/facts.sh`.
- [x] 2.2 Dependency review through the dependency graph compare API:
  any added runtime dependency with a known vulnerability blocks (no
  scope counts as runtime); a review that cannot complete fails
  closed (MG-FR-004).
- [x] 2.3 `merge-gate.yml`: a wrapper that runs `gate/` with
  `GITHUB_TOKEN`, `gate-login: github-actions[bot]` and no `adopt`,
  mapping its snake_case inputs onto the action's; callers keep their
  triggers. It checks `gate/` out at its own commit
  (`job.workflow_repository`, `job.workflow_sha`) rather than a fixed
  SHA, so pinning the workflow pins the gate and the two never drift.
  Retire `scripts/test-merge-gate.sh`, keeping its two event-selection
  cases (a review on Dependabot's PR; a person's PR never touched),
  which test the wrapper, not `gate/`; run `scripts/test-gate.sh` in
  its place in `ci.yml`; and narrow `scripts/test-review.sh`'s drift
  check to `gate/scripts/facts.sh`.
- [x] 2.4 `scripts/test-gate.sh`: cover the scripts against recorded
  API responses — every case `scripts/test-merge-gate.sh` covers for
  the steps that move (selection, facts and cooldowns, the reviewer's
  approval, repo settings for each merge method, apply), a vulnerable
  added dependency at low, moderate and high severity, an update to a
  version that is still vulnerable, a vulnerability only in a removed
  dependency or a development-scope one, a review that cannot
  complete (graph disabled, rate limit, 5xx, 403, malformed
  response), another repository, the gate's own auto-merge turned
  off, someone else's left alone, an adopted one taken over and
  turned off, a read-back mismatch, a read-back with no answer
  (turned off blind, the run fails), a PR merged or closed before the
  read-back, a `pr` naming one PR and one that isn't a number,
  an empty `gate-login`, a dependency name and an API error built to
  inject (nothing runs; each stays on one log line), and no script
  echoing the token, passing it as an argument or running with
  `set -x`.

## 3. Docs

- [x] 3.1 README: the two ways to run the gate; the push-workflow gap
  and the undeleted head branch with `GITHUB_TOKEN`; why an App key
  doesn't belong in a target repo's secrets (design, option B); the
  App permissions for the central gate; `gate-login` and `adopt`; the
  dependency graph and a Linux runner as prerequisites (#92, #99), and
  what it blocks (every severity, runtime scope); where the breaker
  variable must be set, in the circuit breaker section too, and that
  during a gate outage armed PRs need auto-merge turned off by hand,
  and that a PR stays armed for up to an hour after a condition stops
  holding (#97); a warning that running both gates on one repo lets
  the in-repo gate merge as `github-actions[bot]` first; and the
  Development block's test command and test description, once
  `scripts/test-gate.sh` replaces `scripts/test-merge-gate.sh`.
- [x] 3.2 Keep unbound-force/website#660 (docs), #661 (blog) and #662
  (tutorial) current with what this change ships, and link the
  implementing PRs from #660 before they merge. (#66 and #67 were
  linked only after they merged.)

## 4. Rollout

- [x] 4.1 Per repo, before it joins the central matrix: check the
  breaker its maintainers rely on is set where dependency-ops reads it
  (org level or dependency-ops) and turn off by hand any auto-merge
  on its open Dependabot PRs, then remove the in-repo caller — for
  bump-bot, `bump-bot.yml`, and the README sentence saying bump-bot
  runs its own gate with it. Do 4.2 right after, so the window where
  nothing gates the repo stays short (design, Risks).
- [x] 4.2 unbound-force/dependency-ops: a gate job running `gate/`
  with the App token hourly, `gate-login` from the token step's
  `app-slug` output plus `[bot]`, `adopt: github-actions[bot]`, adding
  a repo to its matrix only after 4.1. The job references `gate/` by
  its full 40-character commit SHA, verified against bump-bot at
  authoring time.
- [x] 4.3 The first Dependabot PR on bump-bot whose auto-merge the App
  enabled (its enabler reads `uf-bump-bot[bot]`) merges and starts
  `ci.yml` on main. If it doesn't, iterate in the probe repo with an
  App token; if the App path can't work, restore the in-repo caller
  and fall back to design option D. (Shown on zero-dot-force/
  vibe-check first, which runs the same gate with the same App
  token: #121 merged as `app/uf-bump-bot` on 2026-12-16 and its
  merge commit af2c113 started `ci.yml` on push, which passed; #122
  did the same on 2026-12-17, commit 1b17053. bump-bot's #23 is
  still in its cooldown. Along the way, #122 showed the App also
  needs workflows write: without it GitHub refused to turn auto-merge
  on for a workflow-changing PR whose branch was behind main.
  unbound-force/dependency-ops#9 added it to the gate's token, and
  the README now lists it.)
- [x] 4.4 Archive jflowers/automerge-probe rather than delete it, so
  the evidence this change cites stays readable. Archived 2026-12-12
  at the user's request; unarchive it if 4.3 needs the probe again.
  No token was minted for the probe, so there is nothing to revoke.
