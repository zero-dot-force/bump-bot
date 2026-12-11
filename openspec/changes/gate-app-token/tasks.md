# Tasks: Merge with a token whose events start workflows

## 1. Verify

- [ ] 1.1 The user picks a probe repo owner, and creates it or approves its creation.
- [ ] 1.2 The probe: a `GITHUB_TOKEN`-enabled auto-merge. Record whether a `push: main` workflow ran on the merge commit.
- [ ] 1.3 The control: the same with an App token.
- [ ] 1.4 If 1.2's push workflow ran, replace this change with a README note and stop.

## 2. Gate action

- [ ] 2.1 `gate/action.yml` and `gate/scripts/`: the gate's selection, facts, repo checks and apply steps, with `repository` and `github-token` inputs.
- [ ] 2.2 Dependency review through the dependency graph compare API.
- [ ] 2.3 `merge-gate.yml`: a wrapper that runs `gate/` with `GITHUB_TOKEN`, with the same inputs and triggers.
- [ ] 2.4 `scripts/test-merge-gate.sh`: cover the scripts, including a vulnerable added dependency and another repository.

## 3. Docs

- [ ] 3.1 README: the two ways to run the gate, the push-workflow gap with `GITHUB_TOKEN`, the App permissions for the central gate, and where the breaker variable must be set.

## 4. Rollout

- [ ] 4.1 unbound-force/dependency-ops: a gate job running `gate/` with the App token, hourly, for each matrix target.
- [ ] 4.2 zero-dot-force/bump-bot: remove `bump-bot.yml` once 4.1 gates bump-bot.
- [ ] 4.3 The first gated merge on bump-bot starts `ci.yml` on main.
