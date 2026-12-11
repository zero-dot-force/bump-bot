# Tasks: Merge with a token whose events start workflows

## 1. Verify

- [x] 1.1 The user picks a probe repo owner, and creates it or approves its creation. (jflowers/automerge-probe, public)
- [x] 1.2 The probe: a `GITHUB_TOKEN`-enabled auto-merge. Record whether a `push: main` workflow ran on the merge commit. (No: merged as `github-actions[bot]`, no run on 281cb8d.)
- [x] 1.3 The control: the same with a user token. (Ran on 2280561.) An App token is confirmed by 4.3.
- [x] 1.4 If 1.2's push workflow ran, replace this change with a README note and stop. (It didn't; go on.)
- [ ] 1.5 Delete jflowers/automerge-probe.

## 2. Gate action

- [x] 2.1 `gate/action.yml` and `gate/scripts/`: the gate's selection, facts, repo checks and apply steps, with `repository` and `github-token` inputs.
- [x] 2.2 Dependency review through the dependency graph compare API.
- [ ] 2.3 `merge-gate.yml`: a wrapper that runs `gate/` with `GITHUB_TOKEN`, with the same inputs and triggers. It pins `gate/` by SHA, so it follows in a second PR once `gate/` is on main.
- [ ] 2.4 `scripts/test-gate.sh`: cover the scripts, including a vulnerable added dependency, a moderate-severity advisory (the declared floor blocks every severity), an API-error fixture — graph disabled, rate limit, 5xx, 403, malformed response: auto-merge stays off and the log names the error — another repository, and the disable path — auto-merge the acting identity enabled turns off when a condition stops holding, and auto-merge someone else enabled stays untouched. `scripts/test-merge-gate.sh` keeps covering the workflow until 2.3.

## 3. Docs

- [ ] 3.1 README: the two ways to run the gate, the push-workflow gap with `GITHUB_TOKEN`, the App permissions for the central gate, where the breaker variable must be set, the severities the dependency review blocks (every severity — design, Decisions), and a warning that running both gates on one repo silently negates the App path: the in-repo `GITHUB_TOKEN` enable wins, and its merges start no push workflows.
- [ ] 3.2 Open the cross-repo documentation tracker in unbound-force/website before the implementing PR merges, house title: "docs: bump-bot merge gate — central App-token gate, push-workflow gap on GITHUB_TOKEN, breaker relocation (gate-app-token)".

## 4. Rollout

- [ ] 4.1 Remove the in-repo caller per repo *before* that repo joins the central matrix: for bump-bot, remove `bump-bot.yml`. The gate-less interim fails closed — a gated merge waits at most one hourly cycle.
- [ ] 4.2 unbound-force/dependency-ops: a gate job running `gate/` with the App token, hourly, adding a repo to its matrix only after that repo's in-repo caller is gone (4.1). The job references `gate/` by its full 40-character commit SHA, verified against the upstream tag at authoring time — a mutable ref would let any merge to bump-bot's main redirect the privileged job's code.
- [ ] 4.3 The first gated merge on bump-bot starts `ci.yml` on main. If it doesn't, restore the in-repo caller (4.1 reversed) and fall back to design option D: document the gap.
