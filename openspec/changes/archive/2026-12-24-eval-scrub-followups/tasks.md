# Tasks: Close the gaps in the eval key scrub

## 1. Scrub

- [x] 1.1 `.eval/lib/scrub-key.sh`: export the key after the guard (#184),
  stop when perl is missing (#185), stop on anything but regular files and
  directories (#188), and read whole files in both passes (#186).
- [x] 1.2 `.github/workflows/eval.yml`: write the job summary after the
  scrub, from its outcome (#183).
- [x] 1.3 `README.md`: name perl as a requirement (#185).

## 2. Tests

- [x] 2.1 `scripts/test-review.sh`: a test for each of 1.1 and 1.2, and
  the upload-gate test anchored to the `Upload results` step (#187); each
  fails with its fix undone.
