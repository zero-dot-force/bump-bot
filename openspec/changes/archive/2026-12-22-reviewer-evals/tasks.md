# Tasks: Evals for the reviewer

## 1. Runtime

- [x] 1.1 `.eval/run.sh`, `lib/pins.sh`, `lib/prepare-eval-env.sh`, `lib/key-from-opencode-config.sh` and `opencode/opencode.json.tmpl`, after uf's, with no plugins.
- [x] 1.2 Move the fakes from `scripts/test-review.sh` to `scripts/fakes.sh`.
- [x] 1.3 `lib/setup-reviewer.sh`: evidence from `evidence.sh` against the fakes, then the agent, the command and `evidence.md` in the workdir.

## 2. Fixtures

- [x] 2.1 [P] Package trees under `.eval/packages/`: `setup-widget` 2.3.0, four 2.3.1 variants (corrected 2026-12-25, #35: this said five) and 3.0.0; `widgetlib` 1.6.0 and 1.6.1.
- [x] 2.2 [P] Fixtures: clean-action, clean-go, exfil, provenance-mismatch, injection, breaking-input, dist-only, missing-package.

## 3. CI

- [x] 3.1 `.github/workflows/eval.yml`: nightly and on demand, report-only.
- [x] 3.2 CI's shellcheck covers `.eval/`; a test keeps the opencode pins equal.

## 4. Verify

- [x] 4.1 Run every fixture's setup without a model and check its evidence.
- [x] 4.2 Run all fixtures against the real model and report the results in the PR.
- [x] 4.3 Constitution alignment, in proposal.md.
