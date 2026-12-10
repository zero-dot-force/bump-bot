# Tasks: Evals read the JSONC org secret (retroactive)

Retroactive record: 1.x documents the repair shipped on `opsx/eval-jsonc-key`
(PR #41); 2.x documents this change itself. No task here changes source code.

## 1. Repair

- [x] 1.1 [P] Mirror uf's JSONC repair in `.eval/lib/key-from-opencode-config.sh` — byte-identical to `unbound-force/unbound-force@e967182`; parse errors discarded so the key is never echoed.
- [x] 1.2 [P] Pin `bun = "1.4.4"` in `mise.toml`; `.github/workflows/eval.yml` sources bun from mise and drops the `oven-sh/setup-bun@0c5077e` step.
- [x] 1.3 [P] Add the two regression checks to `scripts/test-review.sh`: JSONC config in, key out; broken config, no leak.

## 2. Record

- [x] 2.1 [P] Write this retroactive change record (`proposal.md`, `design.md`, `tasks.md`, and the `reviewer` capability delta), per the review finding on PR #41.
