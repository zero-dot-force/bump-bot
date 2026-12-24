# Tasks: Make the eval key scrub fail on files it skipped

## 1. Scrub

- [x] 1.1 `.eval/lib/scrub-key.sh`: fail when a pass writes error output
  or exits non-zero (#217), and run the odd-node check again
  after the verify pass (#218).

## 2. Tests

- [x] 2.1 `scripts/test-review.sh`: a test for each part of 1.1; each
  fails with its fix undone.
