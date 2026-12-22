# Design: The package diff shows what runs first

## Context

`review/scripts/evidence.sh` builds each package's source diff and cuts
it to `BUDGET_PACKAGE` (200,000 bytes). Before this change the diff was in
byte order, so the cut spent the budget on whatever sorted first, and the
cut only said how many bytes were shown. In the first wave-2 shadow run,
6 of 8 PRs were rejected mainly for that reason (see the proposal).

## Decisions

### Order by what runs, not by name

`pkg_order` puts each changed path in one of four tiers and sorts by tier,
then by path in byte order:

1. the entry point: the reusable workflow file the repo calls, or
   `action.yml` / `action.yaml` at the package's root;
2. source: anything not in another tier;
3. tests: `test/`, `tests/`, `__tests__/`, `spec/`, `e2e/`, `*_test.*`,
   `*.test.*` and `*.spec.*` for JavaScript and TypeScript;
4. documentation: `doc/`, `docs/`, `adr/`, `adrs/`, and the usual
   top-level files (README, CHANGELOG, LICENSE, SECURITY and so on).

Source is the default tier, so a file the rules don't recognize is shown
early rather than late. A wrong guess costs budget, never coverage of
code.

### `.licenses/` gets line counts only

License metadata is generated, like `dist/` and lock files, and in the
setup-node and setup-python bumps it filled the budget before the source.
It joins the bulky paths, which the reviewer sees as line counts.

### A cut says what it left out

After a cut, the evidence names the file the cut stopped in and lists
every file it left out, with its tier and counts by tier. The list has
its own budget, `BUDGET_UNSHOWN` (12,000 bytes), so a very large package
can't push the rest of the evidence out.

The reviewer's prompt judges a cut by that list. Left-out source or an
entry point can hide a problem, so the evidence is too thin. Left-out
tests and documentation don't run in the repo, so on their own they
aren't.

### Nothing that was shown is hidden

The budgets are unchanged. The only path that moved from shown to counted
is `.licenses/`.

## Result

After dependency-ops#14 (and later #15) moved the reviewer's pin, gaze#500
and gaze#497 were updated with main to get new heads. On 2026-12-22 both
were approved in shadow mode. All of their source was shown, and each
review says the cut left out only tests and documentation. Both had been
rejected on 2026-12-17 for a cut inside `.licenses/npm`.

Whole-repository reusable-workflow diffs (fullsend, 2.4–6 MB) still leave
out source and are still rejected. Fitting them needs a separate design.
