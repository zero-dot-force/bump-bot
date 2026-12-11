# Proposal: Merge with a token whose events start workflows

## Why

The merge gate turns on auto-merge with `GITHUB_TOKEN`. GitHub says events caused by `GITHUB_TOKEN` "will not create a new workflow run", except `workflow_dispatch` and `repository_dispatch` (docs: "GITHUB_TOKEN"). If a merge done by a `GITHUB_TOKEN`-enabled auto-merge counts as such an event, the push to the base branch starts nothing:
- no CI on main;
- no release, deploy or docs workflow that runs on push.

The change lands silently, and the next person's merge sets those workflows off for both.

The docs don't say whose identity performs an auto-merge, so a probe settled it on 2026-12-11 (jflowers/automerge-probe):
- **Auto-merge turned on with `GITHUB_TOKEN` (PR 1):** the merge was performed as `github-actions[bot]`, and no `push` workflow ran on the merge commit (281cb8d). The PR's head branch wasn't deleted either, despite the repo setting.
- **Control, auto-merge turned on by a user (PR 2):** the merge was performed as that user, and the `push` workflow ran on 2280561.

The first gated merge would have been zero-dot-force/bump-bot#23, around 2026-12-21. Every adopter whose main runs workflows on push is exposed, and for UF that is most repos.

## What Changes

1. **Verified:** the gap is real (see Why).
2. **The gate's logic becomes a composite action, `gate/`**, like `review/`.
   - Inputs:
     - `repository`
     - `github-token`
     - `reviewer`
     - `cooldowns`
     - `breaker`
     - `merge-method`
     - `dependency-review`
   - It swaps `actions/dependency-review-action`, which reviews only the repo it runs in, for the dependency graph's compare API. That API returns the same vulnerability data for any repo the token can read.
3. **`merge-gate.yml` stays as a thin reusable workflow** that runs `gate/` with `GITHUB_TOKEN`, for adopters without a merge App. It keeps its event triggers. The README states the push-workflow gap for that path.
4. **unbound-force/dependency-ops runs `gate/` with the uf-bump-bot App's token**, hourly, for each repo in its matrix. Auto-merge is then enabled by the App, and the merge's push starts workflows. bump-bot's own `bump-bot.yml` caller is removed, so only one gate acts on a PR.

## Capabilities

### New Capabilities
- None.

### Modified Capabilities
- `merge-gate`: runs from any repository with a token it is given; a merge it enables starts the base branch's push workflows when that token is an App's.

## Impact

- **bump-bot:**
  - new `gate/` action and scripts;
  - `merge-gate.yml` reduced to a wrapper;
  - `scripts/test-merge-gate.sh` moved to the scripts;
  - README;
  - `bump-bot.yml` removed once dependency-ops gates bump-bot.
- **dependency-ops:** a gate job in its own workflow. It uses the App with `contents: write` and `pull_requests: write`, which the installation already has since `reviewer-approval-counts`. It doesn't use the reviewer's downscoped token.
- **Latency:** the gate reacts within an hour instead of within a minute of an approval or push. Cooldowns are days, so the extra hour only matters when turning auto-merge off. `--match-head-commit` and stale-review dismissal already stop an old approval merging a new head.
- **The breaker:**
  - It is still `BUMP_BOT_BREAKER`, read by the gate job in dependency-ops.
  - An org-level variable reaches dependency-ops as before. A repo-level one in a target repo no longer does; the README says so.
- **unbound-force/website:** the docs this change owes — the two ways to run the gate, the push-workflow gap with `GITHUB_TOKEN`, and where the breaker variable must be set — live there under a per-change tracker opened before the implementing PR merges (task 3.2).

## Constitution Alignment

### I. Autonomous Collaboration

**Assessment**: PASS

A merge the gate enables is followed by the same workflows a person's merge sets off, so later automation (release, deploy) runs without a human merge to wake it.

### II. Composability First

**Assessment**: PASS

One gate action, two ways to run it: in-repo with `GITHUB_TOKEN`, or centrally with an App token. Adopters choose.

### III. Observable Quality

**Assessment**: PASS

The gate keeps logging each condition per PR. Auto-merge shows the App as the actor that enabled it.

### IV. Testability

**Assessment**: PASS

The gate's logic moves into scripts that `scripts/test-merge-gate.sh` runs against recorded API responses, as `test-review.sh` does for the reviewer. The probe repo verifies the GitHub behaviour this rests on.

### Development Workflow: Cross-Repo Documentation

**Assessment**: PASS

The change is user-facing — a second, central way to run the gate, the documented push-workflow gap on the `GITHUB_TOKEN` path, and the breaker's relocation out of target repos — so task 3.2 opens the per-change tracker in `unbound-force/website` before the implementing PR merges.
