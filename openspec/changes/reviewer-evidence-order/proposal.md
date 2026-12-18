# Proposal: The package diff shows what runs first

## Why

In the first wave-2 shadow run (2026-12-17), the reviewer would have
rejected 6 of 8 Dependabot PRs. Every rejection's main finding was
insufficient evidence: the package diff was cut at its 200,000-byte
budget. The cut was an alphabetical prefix, so it spent the budget on
whatever sorted first:

- actions/setup-node 4→7 (gaze#500) and actions/setup-python 5→7
  (gaze#497): the cut fell in `.licenses/npm/*.dep.yml`, the generated
  license metadata, before most of the source.
- fullsend-ai/fullsend reusable workflows (unbound-force#1593,
  replicator#257, dewey#383, gaze#496): the diff of a whole repository,
  2.4–6.3 MB, cut in `docs/` and ADRs.

Also, the cut only said how many bytes were shown. The model couldn't
tell a cut that left out documentation from one that left out code, so
it had to call every cut too thin.

## What Changes

- `review/scripts/evidence.sh`:
  - `.licenses/` joins the generated paths, which get line counts only.
  - The package diff is ordered by what runs: the entry point (the
    action's `action.yml`, or the reusable workflow file the repo calls),
    then source, then tests, then documentation. Within each group, paths
    stay in byte order.
  - A cut package diff is followed by "Left out by the cut". It names the
    file the cut stopped in and lists every changed file it left out,
    with its kind and counts by kind. The list has its own budget,
    `BUDGET_UNSHOWN` (12,000 bytes).
- `review/opencode/agents/bump-bot-reviewer.md`: judge a cut by what it
  left out. Left-out source or an entry point can hide a problem.
  Left-out tests and documentation don't run in the repo, so on their own
  they don't make the evidence too thin.
- `scripts/test-review.sh`: tests for the order, for what a cut leaves
  out, and for the reusable workflow's file leading its diff.
- `README.md`: describes the order and the list.

Nothing is hidden that was shown before. The budgets are unchanged, and
the only change to what's shown is `.licenses/` moving to line counts.

## Measured

New evidence for four of the rejected PRs, built without the model:

| PR | Left out by the cut |
|---|---|
| gaze#500 (setup-node) | 3 tests, 3 documentation; all source shown |
| gaze#497 (setup-python) | 13 tests, 2 documentation; all source shown |
| gaze#496 (fullsend, 2.4 MB) | 143 source, 174 tests, 70 documentation |
| replicator#257 (fullsend, 6 MB) | 282 source, 291 tests, 101 documentation |

The two action bumps now give the model every source change. The
fullsend bumps still don't fit, and a rejection is right for them: their
evidence leaves out source.

## Not in this change

- Reviewing `dist/` bundles. They still get line counts only: they're
  too big to read, and checking that `dist/` was built from `src/` would
  need a build.
- A way to fit a whole-repository reusable-workflow diff, such as
  following what the workflow calls. Measure this change on the fullsend
  bumps first.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `reviewer`: the package diff's order, and what a cut reports.
