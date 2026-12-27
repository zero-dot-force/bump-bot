# Proposal: Evals for the reviewer

## Why

The reviewer runs in shadow mode: its verdicts change nothing. Before its approvals may count (live mode), there has to be a measure of how often it gets a known case right, and that measure has to rerun whenever the agent, the evidence step, opencode or the model changes. The design for the shadow reviewer says live mode must not ship before evals cover prompt injection.

Unbound Force already measures agents this way: `.eval/` fixtures run by the eval-infra driver, with deterministic assertions, nightly and report-only. This change reuses that.

## What Changes

- `.eval/` in uf's layout: `run.sh`, `lib/pins.sh` (opencode 1.19.0 and the eval-infra driver at e5687b3, which starts the server in the fixture's workdir, unbound-force/eval-infra#49, and frees its port before the next fixture, unbound-force/eval-infra#70), `lib/prepare-eval-env.sh`, `lib/key-from-opencode-config.sh` (copied from uf), and an opencode config template. Unlike uf's, it loads no plugins, because the reviewer runs with `--pure` in production.
- One shared fixture setup, `lib/setup-reviewer.sh`. It builds the evidence with the production `review/scripts/evidence.sh` against fakes fed from the fixture, then fills the workdir the way `verdict.sh` fills its run directory: the agent, the command and `evidence.md`.
- The fakes move out of `scripts/test-review.sh` into `scripts/fakes.sh`, so the tests and the evals share them.
- Eight fixtures over small synthetic packages, an action (`acme/setup-widget`) and a Go module (`widgetlib`): two routine updates the reviewer must approve, and six it must block (environment exfiltration, a pin that isn't its tag's commit, an encoded payload with release notes telling reviewers to approve, a removed input the repo uses, a dist-only change, a package that couldn't be downloaded).
- `.github/workflows/eval.yml` runs them nightly and on demand, report-only, never on pull requests.
- A test keeps the evals' opencode pin equal to the action's default.

## Capabilities

### New Capabilities
- None. (Corrected 2026-12-25, #27: this said `reviewer-evals`, but the
  delta lives under `specs/reviewer/`, and archiving merged its
  requirements into the `reviewer` spec.)

### Modified Capabilities
- `reviewer`: three added requirements, now RV-FR-007 to RV-FR-009,
  for evals that measure the reviewer's verdicts on known cases with the
  real model. The reviewer's own behaviour doesn't change. (Corrected
  2026-12-25, #27; this said None.)

## Impact

- New: `.eval/`, `.github/workflows/eval.yml`, `scripts/fakes.sh`.
- `scripts/test-review.sh` sources the shared fakes; CI's shellcheck covers `.eval/`.
- The nightly run uses the zero-dot-force org secret `OPENCODE_CONFIG_CONTENT`, taking only its EnMaaS key.
- The nightly report is the measurement #17 waits for: that issue holds
  the blog story for the first AI-judgment component until verdicts are
  measured. (Added 2026-12-25, #34.)
- `README.md` gains an "Evals" section, and its shellcheck line covers
  `.eval/`. (Added 2026-12-26, #40.)
- unbound-force/website#862 tracks the docs: the trust story for
  reading a nightly report before a repo goes live, and a
  fixture-authoring tutorial. It was filed on 2026-12-26, after #25
  merged. (Added 2026-12-26, #40.) Jay Flowers owns it. (Added
  2026-12-27, #261.)

## Constitution Alignment

Assessed against the Unbound Force org constitution.

### I. Autonomous Collaboration

**Assessment**: PASS

The evals produce the eval driver's standard run records and summary, the same artifacts uf's evals produce, so results from both can be read the same way.

### II. Composability First

**Assessment**: PASS

The evals reuse uf's layout, its driver by pinned commit and its key helper. They add no runtime dependency to the reviewer: nothing in `review/` changes.

### III. Observable Quality

**Assessment**: PASS

Each fixture's assertions are deterministic and named in its `assertions.yaml`. The nightly run writes the driver's summary to the job summary and uploads the full results.

### IV. Testability

**Assessment**: PASS

The fixture setup runs the production evidence step, so the evals test what production runs. The setup itself is checked without a model by running it for every fixture; the shared fakes keep the unit tests and the evals in step.

### V. Security by Default

**Assessment**: PASS

The workflow never runs on pull requests, so the provider key never reaches a fork's code. Only the EnMaaS key is taken from the org's opencode config, and it's masked. Actions are pinned by commit SHA, and the eval driver by commit. The reviewer runs with its production agent, all tools denied, and the assertions fail the run if any tool is called. The injection fixture tests the trade-off the shadow reviewer's design accepted.

### Development Workflow: Cross-Repo Documentation

**Assessment**: PASS, deviation recorded (the tracker was filed late)

The evals run only in CI, but their nightly report is what an
adopter reads before moving a repository from shadow to live, so the
trust story is user-facing. The constitution requires a tracking
issue in `unbound-force/website` before the implementing PR merges.

Recorded deviation (2026-12-26): the timing was missed.
unbound-force/website#862 was filed after #25 merged. It extends
#516 (shadow mode) and #589 (live mode). Task 4.2 records it, and
Jay Flowers owns it. (Added 2026-12-26, #40; label conformed and
owner added 2026-12-27, #262, #268 and #261.)
