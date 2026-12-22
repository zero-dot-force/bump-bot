# Tasks: Scrub the eval key from the results (retroactive)

Retroactive record: 1.x documents the repair shipped on `fix/eval-scrub-key`
(PR #172, fixes #32); 2.x documents this change itself. No task here changes
source code.

## 1. Repair

- [x] 1.1 [P] Add `.eval/lib/scrub-key.sh`: replace every copy of
  `$ENMAAS_KEY` under a directory with `***` and fail if any copy is left
  (key from the environment, never argv, never printed, matched as a
  literal).
- [x] 1.2 [P] Wire the scrub into `.github/workflows/eval.yml`: a new
  `Scrub the key from the results` step (`id: scrub`, `if: always()`)
  re-derives the key from the org secret, masks it, and scrubs `$EVAL_OUT`;
  gate `Upload results` on `steps.scrub.outcome == 'success'` so a failed
  scrub uploads nothing.
- [x] 1.3 [P] Add regression checks to `scripts/test-review.sh`: a
  metacharacter-laden key is scrubbed from every result file without
  reaching the test's own output, and the upload step waits on the scrub.

## 2. Record

- [x] 2.1 [P] Write this retroactive change record (proposal, design,
  tasks, and the `reviewer` capability delta under `specs/reviewer/`),
  per the review finding on PR #172.
