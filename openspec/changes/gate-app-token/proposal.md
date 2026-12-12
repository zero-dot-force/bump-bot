# Proposal: Merge with a token whose events start workflows

## Why

The merge gate turns on auto-merge with `GITHUB_TOKEN`. GitHub says
events caused by `GITHUB_TOKEN` "will not create a new workflow run",
except `workflow_dispatch` and `repository_dispatch` (docs:
"GITHUB_TOKEN"). If a merge done by a `GITHUB_TOKEN`-enabled
auto-merge counts as such an event, the push to the base branch starts
nothing:
- no CI on main;
- no release, deploy or docs workflow that runs on push.

The change lands silently, and the next person's merge sets those
workflows off for both.

The docs don't say whose identity performs an auto-merge, so a probe
settled it on 2026-12-11 (jflowers/automerge-probe):
- **Auto-merge turned on with `GITHUB_TOKEN` (PR 1):** the merge was
  performed as `github-actions[bot]`, and no `push` workflow ran on
  the merge commit (281cb8d). The PR's head branch wasn't deleted
  either, despite the repo setting.
- **Control, auto-merge turned on by a user (PR 2):** the merge was
  performed as that user, and the `push` workflow ran on 2280561.

The first gated merge would have been zero-dot-force/bump-bot#23,
around 2026-12-21. Every adopter whose main runs workflows on push is
exposed, and for UF that is most repos.

## What Changes

1. **Verified:** the gap is real (see Why).
2. **The gate's logic becomes a composite action, `gate/`**, like
   `review/`.
   - Inputs: `repository`, `github-token`, `gate-login`, `adopt`,
     `reviewer`, `cooldowns`, `breaker`, `merge-method`,
     `dependency-review`, `pr`.
   - Every claim the gate makes on an auto-merge — turning it off, the
     breaker, the cooldown re-checks — is keyed on `gate-login`, the
     login its token acts as. After enabling, the gate reads the
     enabler back and fails closed on a mismatch.
   - `adopt` lists logins whose auto-merge the gate takes over as its
     own: it turns that auto-merge off and, while every condition
     holds, back on as itself. That is how the central gate takes over
     what a retired in-repo gate left switched on.
   - It swaps `actions/dependency-review-action`, which reviews only
     the repo it runs in, for the dependency graph's compare API. That
     API returns the same vulnerability data for any repo the token
     can read. What blocks a PR is unchanged: any added runtime
     dependency with a known vulnerability, of any severity.
3. **`merge-gate.yml` stays as a thin reusable workflow** that runs
   `gate/` with `GITHUB_TOKEN`, for adopters without a merge App. Its
   inputs keep their snake_case names (`merge_method`,
   `dependency_review`) and map onto the action's kebab-case ones;
   callers keep their triggers. The README states the push-workflow
   gap for that path.
4. **unbound-force/dependency-ops runs `gate/` with the uf-bump-bot
   App's token**, hourly, for each repo in its matrix, with
   `adopt: github-actions[bot]`. Auto-merge is then enabled by the
   App, and the merge's push starts workflows. A repo's in-repo caller
   is removed *before* the repo joins the matrix (design, D6).
   bump-bot's own `bump-bot.yml` caller goes the same way, so only one
   gate acts on a PR.

## Capabilities

### New Capabilities
- `merge-gate`: runs on any repository with the token it is given;
  keys its claims on auto-merge to its own login and takes over
  listed predecessors'; a merge it enables starts the base branch's
  push workflows when that token is an App's. The gating conditions
  themselves (Dependabot-only selection, cooldowns, the reviewer's
  approval, the breaker, repo settings) predate any spec and are
  unchanged here; a follow-up merge-gate change writes them down as
  MG-FR-008 onward. MG-FR-007 makes everything the gate reads from
  GitHub data, never code, since the gate now runs with the App's
  authority.

### Modified Capabilities
- None.

## Impact

- **bump-bot:**
  - new `gate/` action and scripts;
  - `merge-gate.yml` reduced to a wrapper;
  - `scripts/test-gate.sh` covers the scripts against recorded API
    responses, including every case `scripts/test-merge-gate.sh`
    covers for the steps that move; that suite is retired when the
    wrapper's gate logic moves into `gate/` (the wrapper itself
    stays), and `scripts/test-review.sh`'s drift check reads
    `gate/scripts/facts.sh`;
  - README;
  - `bump-bot.yml` removed *before* dependency-ops starts gating
    bump-bot — one gate per repo, and the in-repo caller goes first.
- **dependency-ops:** a gate job in its own workflow. It uses the App
  with `contents: write` and `pull_requests: write`, which the
  installation already has since `reviewer-approval-counts`. It
  doesn't use the reviewer's downscoped token. It references `gate/`
  by its full 40-character commit SHA, so no merge to bump-bot's main
  can redirect the privileged job's code.
- **The dependency review's policy is unchanged.** The incumbent
  (`dependency-review-action`, pinned at bbc44d1) sets no policy
  input, so each takes its default: `fail-on-severity` is `low`, so it
  already blocked every severity, and `fail-on-scopes` is `runtime`;
  the other inputs are inert. The compare API path blocks every
  severity in runtime scope too (design, D3).
- **Latency:** the gate reacts within an hour instead of within a
  minute of an approval or push. Cooldowns are days, so the extra hour
  only matters when turning auto-merge off. `--match-head-commit` and
  stale-review dismissal already stop an old approval merging a new
  head.
- **The breaker:**
  - It is still `BUMP_BOT_BREAKER`, read by the gate job in
    dependency-ops.
  - An org-level variable reaches dependency-ops as before. A
    repo-level one in a target repo no longer does; the README says
    so, and task 4.1 checks it before each repo joins.
- **unbound-force/website:** the docs this change owes — the two ways
  to run the gate, the push-workflow gap and the undeleted head branch
  with `GITHUB_TOKEN`, why an App key doesn't belong in a target
  repo's secrets, and where the breaker variable must be set — are
  tracked in unbound-force/website#660. The blog post
  (unbound-force/website#661) and tutorial (unbound-force/website#662)
  are the coverage decision for the two stories this change carries:
  the auto-merge identity finding and the central App-token gate.

## Constitution Alignment

Assessed against the Unbound Force org constitution (v1.3.1):
principles I–V, and the Development Workflow chapter's cross-repo
documentation and gatekeeping integrity rules.

### I. Autonomous Collaboration

**Assessment**: PASS

A merge the gate enables is followed by the same workflows a person's
merge sets off, so later automation (release, deploy) runs without a
human merge to wake it. The cutover needs no manual cleanup: the
central gate takes over what the retired gate left switched on.

### II. Composability First

**Assessment**: PASS

One gate action, two ways to run it: in-repo with `GITHUB_TOKEN`, or
centrally with an App token. Adopters choose.

### III. Observable Quality

**Assessment**: PASS

The gate logs each condition per PR, names the enabler of any
auto-merge it leaves alone or takes over, and fails the run loudly when
the enabler it reads back isn't itself.

### IV. Testability

**Assessment**: PASS

The gate's logic moves into scripts that `scripts/test-gate.sh` runs
against recorded API responses, as `test-review.sh` does for the
reviewer. The probe repo verifies the GitHub behaviour this rests on,
and stays until task 4.3 confirms the App-token half of it.

### V. Security by Default

**Assessment**: PASS

The merge-capable key lives only in dependency-ops' `bump-bot`
environment, restricted to its main (design, Option B rejected). The
token exists for the gate job's duration, reaches `gh` only through
the `GH_TOKEN` environment variable, and never appears in a command
line, log line or URL. The gate job runs no model and checks out no
PR code. What it reads from GitHub is data: quoted, never evaluated,
and stripped of control characters before it is logged (MG-FR-007).
dependency-ops references `gate/` by its full commit SHA.

### Development Workflow: Cross-Repo Documentation

**Assessment**: PASS

The change is user-facing — a second, central way to run the gate,
the documented push-workflow gap on the `GITHUB_TOKEN` path, and the
breaker's relocation out of target repos. Its tracker is
unbound-force/website#660, opened before the implementing PR merges.

### Development Workflow: Gatekeeping Integrity

**Assessment**: PASS

What the gate checks is unchanged. The dependency review keeps the
incumbent's policy (every severity, runtime scope) through a
different API, and a review that cannot complete keeps auto-merge
off. The breaker moves out of target repos into dependency-ops'
custody; it is the same `BUMP_BOT_BREAKER` variable, and the README
documents where it must be set.
