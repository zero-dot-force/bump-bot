# Tasks: The reviewer, in shadow mode

## 1. Action

- [x] 1.1 `review/action.yml`: a composite action that installs a pinned opencode and runs `review.sh`.
- [x] 1.2 [P] `review/scripts/select.sh`: Dependabot PRs from the repo the reviewer hasn't reviewed at their head.
- [x] 1.3 [P] `review/scripts/evidence.sh`: budgeted evidence for `github_actions` and `go_modules`, with provenance and usage.
- [x] 1.4 [P] `review/scripts/verdict.sh` with `review/opencode/`: the tool-free agent, the command, and verdict checking with one retry.
- [x] 1.5 [P] `review/scripts/post.sh`: shadow mode only, a COMMENT review with a marker.
- [x] 1.6 `review/scripts/review.sh`: run each PR through the steps, keep going past failures, and fail at the end if any did.

## 2. Tests

- [x] 2.1 `scripts/test-review.sh` against fake `gh`, `git`, `curl`, `go` and `opencode`; CI runs it and shellcheck.
- [x] 2.2 A test that the reviewer and the merge gate parse Dependabot's metadata with the same lines.

## 3. Docs

- [x] 3.1 README: the Reviewer section and a caller example with permissions, timeout and concurrency.
- [ ] 3.2 A tracking issue in unbound-force/website for the reviewer's docs, before merge.

## 4. Verify

- [x] 4.1 A real run on zero-dot-force/bump-bot#2, posting nothing.
- [x] 4.2 Constitution alignment, in proposal.md.
