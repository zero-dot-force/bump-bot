# Tasks: Merge with a token whose events start workflows

## 1. Verify

- [x] 1.1 The user picks a probe repo owner, and creates it or approves its creation. (jflowers/automerge-probe, public)
- [x] 1.2 The probe: a `GITHUB_TOKEN`-enabled auto-merge. Record whether a `push: main` workflow ran on the merge commit. (No: merged as `github-actions[bot]`, no run on 281cb8d.)
- [x] 1.3 The control: the same with a user token. (Ran on 2280561.) An App token is confirmed by 4.3.
- [x] 1.4 If 1.2's push workflow ran, replace this change with a README note and stop. (It didn't; go on.)
- [ ] 1.5 Delete jflowers/automerge-probe.

## 2. Gate action

- [ ] 2.1 `gate/action.yml` and `gate/scripts/`: the gate's selection, facts, repo checks and apply steps, with `repository` and `github-token` inputs.
- [ ] 2.2 Dependency review through the dependency graph compare API.
- [ ] 2.3 `merge-gate.yml`: a wrapper that runs `gate/` with `GITHUB_TOKEN`, with the same inputs and triggers.
- [ ] 2.4 `scripts/test-merge-gate.sh`: cover the scripts, including a vulnerable added dependency, another repository, and the disable path — auto-merge the acting identity enabled turns off when a condition stops holding, and auto-merge someone else enabled stays untouched.

## 3. Docs

- [ ] 3.1 README: the two ways to run the gate, the push-workflow gap with `GITHUB_TOKEN`, the App permissions for the central gate, and where the breaker variable must be set.
- [ ] 3.2 Open the cross-repo documentation tracker in unbound-force/website before the implementing PR merges, house title: "docs: bump-bot merge gate — central App-token gate, push-workflow gap on GITHUB_TOKEN, breaker relocation (gate-app-token)".

## 4. Rollout

- [ ] 4.1 unbound-force/dependency-ops: a gate job running `gate/` with the App token, hourly, for each matrix target.
- [ ] 4.2 zero-dot-force/bump-bot: remove `bump-bot.yml` once 4.1 gates bump-bot.
- [ ] 4.3 The first gated merge on bump-bot starts `ci.yml` on main.
