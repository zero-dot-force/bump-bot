# Tasks: The package diff shows what runs first

## 1. Evidence

- [x] 1.1 `.licenses/` gets line counts only.
- [x] 1.2 `pkg_order` sorts changed files: entry point, source, tests,
  documentation.
- [x] 1.3 The reusable workflow's file is passed in as the entry point.
- [x] 1.4 A cut lists the file it stopped in, and every file it left out
  with its kind, under its own budget (`BUDGET_UNSHOWN`).

## 2. Reviewer

- [x] 2.1 The agent judges a cut by what it left out.

## 3. Tests and docs

- [x] 3.1 Tests: order, cut listing, reusable workflow's file first.
  Breaking the order on purpose makes all three fail.
- [x] 3.2 README describes the order and the list.
- [x] 3.3 Built new evidence for gaze#500, gaze#497, gaze#496 and
  replicator#257 (see the proposal).

## 4. After merge

- [ ] 4.1 Pin dependency-ops' reviewer to the merge commit.
- [ ] 4.2 Read the next shadow verdicts on action bumps cut by the
  budget, and check that a cut leaving out only tests and docs no
  longer causes a rejection by itself.
