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
4. **unbound-force/dependency-ops runs `gate/` with the uf-bump-bot App's token**, hourly, for each repo in its matrix. Auto-merge is then enabled by the App, and the merge's push starts workflows. A repo's in-repo caller is removed *before* the repo joins the matrix — the event-driven `GITHUB_TOKEN` gate would otherwise reach each enable first as `github-actions[bot]`, and its merges start no push workflows. bump-bot's own `bump-bot.yml` caller goes the same way, so only one gate acts on a PR.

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
  - `bump-bot.yml` removed *before* dependency-ops starts gating bump-bot — one gate per repo, and the in-repo caller goes first.
- **dependency-ops:** a gate job in its own workflow. It uses the App with `contents: write` and `pull_requests: write`, which the installation already has since `reviewer-approval-counts`. It doesn't use the reviewer's downscoped token. It references `gate/` by its full 40-character commit SHA, so no merge to bump-bot's main can redirect the privileged job's code.
- **The dependency review's severity floor:** the incumbent failed only the high and critical (`dependency-review-action` v5.0.1, no `fail-on-severity` input); the compare API fails every severity — a declared diff (design, Decisions), not a silent one. Dependabot bumps carrying only a moderate advisory stay off auto-merge; a person can still merge them by hand.
- **Latency:** the gate reacts within an hour instead of within a minute of an approval or push. Cooldowns are days, so the extra hour only matters when turning auto-merge off. `--match-head-commit` and stale-review dismissal already stop an old approval merging a new head.
- **The breaker:**
  - It is still `BUMP_BOT_BREAKER`, read by the gate job in dependency-ops.
  - An org-level variable reaches dependency-ops as before. A repo-level one in a target repo no longer does; the README says so.
- **unbound-force/website:** the docs this change owes — the two ways to run the gate, the push-workflow gap with `GITHUB_TOKEN`, and where the breaker variable must be set — live there under a per-change tracker opened before the implementing PR merges (task 3.2).

## Constitution Alignment

Assessed against the Unbound Force org constitution (v1.3.1): principles I–V, and the Development Workflow chapter's cross-repo documentation and gatekeeping integrity rules.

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

### V. Security by Default

**Assessment**: PASS

The merge-capable key lives only in dependency-ops' `bump-bot` environment, restricted to its main (design, Option A; Option B rejected because any workflow in a target repo could read a repo secret, and a collaborator with write access could exfiltrate a key that writes contents across every installed repo). The token exists for the gate job's duration; the gate job runs no model and checks out no PR code. dependency-ops references `gate/` by its full 40-character commit SHA, so no merge to bump-bot's main can redirect the privileged job's code.

### Development Workflow: Cross-Repo Documentation

**Assessment**: PASS

The change is user-facing — a second, central way to run the gate, the documented push-workflow gap on the `GITHUB_TOKEN` path, and the breaker's relocation out of target repos — so task 3.2 opens the per-change tracker in `unbound-force/website` before the implementing PR merges.

### Development Workflow: Gatekeeping Integrity

**Assessment**: PASS

What the gate checks is unchanged apart from one declared diff: the dependency review's severity floor rises from the incumbent's effective default (high and critical) to every severity — stated in the design's Decisions and the Impact above, not made in passing. The breaker moves out of target repos into dependency-ops' custody; it is the same `BUMP_BOT_BREAKER` variable, and the README documents where it must be set.
