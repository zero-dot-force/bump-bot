# Tasks: Read each PR's dependency uses from its own base branch

## 1. Reviewer

- [x] 1.1 `review/scripts/review.sh`: clone each PR's base branch,
  once per branch, and fail a PR whose base can't be checked out (#15).
- [x] 1.2 `review/scripts/evidence.sh` and `README.md`: say "the PR's
  base branch".

## 2. Tests

- [x] 2.1 `scripts/fakes.sh`: a branch-aware fake `gh repo clone`.
- [x] 2.2 `scripts/test-review.sh`: review.sh's loop with stub select
  and evidence scripts; fails with 1.1 undone.

## 3. Docs

- [x] 3.1 A tracking issue in unbound-force/website for the evidence's
  usage section: #860, filed on 2026-12-25, after this change merged
  (#232).
