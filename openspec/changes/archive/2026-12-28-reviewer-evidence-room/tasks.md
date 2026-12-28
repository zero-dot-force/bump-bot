# Tasks: Give a big package diff the room the evidence leaves

## 1. Evidence

- [x] 1.1 `pkg_order` adds the "other" tier: lockfiles, and a Go
  module's files outside its Go build.
- [x] 1.2 Packages are prepared, then joined once their budgets are
  known; cut packages share the room under the total, falling back to
  `BUDGET_PACKAGE` if the result is over it.
- [x] 1.3 A cut lists the file it stopped in as partly shown, with how
  much was shown, and says when nothing else was left out.
- [x] 1.4 `go mod download` runs with `GOTOOLCHAIN=auto` and a pinned
  checksum database, and a failure gives go's reason.

## 2. Reviewer

- [x] 2.1 The agent names the other tier and how to judge it.

## 3. Tests and docs

- [x] 3.1 Tests for the shared room, the last-file cut, both orders,
  the newer-Go download, the checksum environment and the reason. Run
  against the old script, all nine fail.
- [x] 3.2 `reviewer-cut` lowers `BUDGET_TOTAL` too; its signals hold.
- [x] 3.3 README describes the order, the room and the download.
- [x] 3.4 Built evidence for the four packages in #284 (see the
  proposal).

## 4. After merge

- [x] 4.1 Pin the reviewer's caller to the merge commit
  (unbound-force/dependency-ops#17, `2803690`).
- [x] 4.2 Read the next live verdicts on big bumps, and check that a
  cut leaving out only other files, tests and docs no longer causes a
  rejection by itself. #169 (jdx/mise-action 5.6.0 to 5.7.1) was
  rejected on `22e4c08` for 19 unshown source files; on its rebased
  head `258e263` all source was shown, the cut left out only tests,
  docs and dist line counts, and it was approved.
