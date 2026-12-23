# Design: Scrub the eval key from the results (retroactive hotfix record)

## Context

The nightly eval runs with the EnMaaS provider key in its environment. The
workflow's `::add-mask::` covers the live job log only; the fixtures run is
piped through `tee` into `$EVAL_OUT/run.log`, and the whole directory is
uploaded as a 30-day artifact. Nothing first-party prints the key, but the
mask is a log formatter, not a control — the artifact path had no control
at all (#32). The repair shipped on `fix/eval-scrub-key` (PR #172) adds
one: a scrub pass, a verification pass, and a fail-closed upload gate.
This change is its retroactive record.

## Goals / Non-Goals

### Goals

- Record the hotfix's decisions — which the PR description carried
  implicitly — as the repo's decision record.
- Record why the artifact path needed its own control despite the mask.
- Amend the `reviewer` capability's eval requirements so the hygiene
  contract (what the nightly uploads) is stated, not assumed.
- Document the repair's validation: the regression checks and the green CI
  runs on the head being merged.

### Non-Goals

- Changing what the evals run or assert — the fixtures and the driver are
  untouched.
- Changing the reviewer's live behaviour — this concerns the nightly's
  artifacts only.
- Hardening the scrub against defects the review filed as follow-ups
  (below); those are tracked, not fixed here.

## Decisions

**Scrub the whole artifact directory.** The scrub pass walks
`$EVAL_OUT` with `find -type f` and rewrites every regular file, rather
than enumerating known outputs (`run.log`, `eval-summary.md`). The leak
scenario is a component printing the key somewhere new — a nested result
file, a crash dump — so an enumeration would re-create the gap the control
exists to close. The directory is workflow-created and bounded
(`$RUNNER_TEMP/eval-out`), so the walk is not a denial-of-service surface.
Rollback: revert the workflow step; the artifact reverts to unmasked (the
pre-existing state). Validated by the regression check that plants the key
in two files, `run.log` and the nested `sub/result.json` (twice), requires
both scrubbed, and requires a third file holding only a near-miss prefix,
`clean.txt`, to stay byte-identical.

**Upload nothing when any copy remains.** The upload step's condition
became `if: always() && steps.scrub.outcome == 'success'`. The previous
`if: always()` existed so a failed run still uploads its results for
inspection; the gate preserves that intent for every failure except a
failed or skipped scrub, where the artifact's diagnostic value is
outweighed by a possibly key-bearing upload. The scrub itself runs
`if: always()`, so a fixtures failure still scrubs and still uploads.
Rollback: drop the `steps.scrub.outcome` clause; uploads return to
unconditional. Validated by the regression check asserting the gate string
in the workflow.

**Match the key as a literal.** Both passes use perl's `\Q…\E` quotemeta
around the key, not a regex built from it. The key is an org credential
whose content the repo does not control: compiled as a regex, a
metacharacter-bearing key could match far more than itself (rewriting
unrelated text) or fail to match itself (verification reports false
confidence). Treated as a literal, `index()` and `s///` see exactly the
key bytes. Validated by the regression check's key
`k3y.+*?[x]$(y)/\1` — metacharacters in regex, shell, and JSON —
which must be scrubbed as-is and leave `***` in its place, with the
substitution count exact.

**Re-derive the key inside the step.** The scrub step re-runs the JSONC
helper against `OPENCODE_CONFIG_CONTENT` (passed through the step's `env`)
rather than accepting the key from a previous step's output. Workflow
steps exchange data through `$GITHUB_OUTPUT` and the step summary —
written surfaces that would re-create the leak the scrub closes. The
org secret is readable by the nightly's job, so the re-derivation costs
one helper invocation and keeps the key inside a single step's
environment, where it is masked and never echoed. Rollback: none needed;
nothing is removed, only re-derived.

## Risks / Trade-offs

**The job summary can read ahead of the scrub.** The `Write job summary`
step runs before the scrub and cats `$EVAL_OUT/eval-summary.md` when
present; its fallback text points at the artifact the gate withholds. The
summary is first-party text today (the eval driver writes it, and the key
never enters it), so nothing leaks now, but the ordering is recorded as a
follow-up: scrub first and gate the summary read on the same
`steps.scrub.outcome` condition. Recorded as PR-review follow-up.

**perl is a new, undeclared entry in the toolchain.** No other script in
the repo uses perl; `mise.toml` pins actionlint, bun, shellcheck, and yq,
and the README states "Tools are pinned in `mise.toml`", yet both the CI
step and the new regression check hard-require perl. ubuntu-latest ships
it, so nothing breaks today; a contributor provisioning exactly the
documented toolchain hits an undeclared prerequisite. The perl choice
itself is sound — quotemeta is the correct primitive for literal
matching. Declaring it (script header note plus the README Development
section, or a mise pin) is recorded as PR-review follow-up.

**Line-by-line passes are blind to a newline-bearing key; the file-type
filter is blind to symlinks.** Both perl passes split records on newline,
so a key containing a newline is neither rewritten nor detected — the
script exits 0 and the upload gate opens. Both passes use `-type f`,
which excludes symlinks, so a link inside the tree is neither rewritten
nor flagged. The eval tree holds only regular files and the key cannot
practically contain a newline (it would break the Bearer header before
the scrub runs), so both are theoretical — but they are the control's own
residual blind spots, not the mask's. Rejecting newline keys at
derivation or slurping whole files (`perl -0777`), and failing closed on
unexpected node types, are recorded as PR-review follow-ups.

**The guard validates the shell variable, not the exported environment.**
`:?` checks the current shell's variable table while the perl passes read
`$ENV{ENMAAS_KEY}`; a caller that sets the variable without exporting it
passes the guard and hands perl `undef`. Both current callers export
correctly, so no live path hits this. An `export` after the guard is
recorded as PR-review follow-up.

## Coverage strategy

The record documents validation already run on the head being merged:

- **Scrub regression** (`scripts/test-review.sh`): a metacharacter-laden
  key planted in `run.log`, a nested `sub/result.json`, and `clean.txt`;
  the scrub must succeed, remove every copy, leave exact `***`
  substitutions, leave the clean file untouched, and keep the key out of
  the test's own output.
- **Gate regression** (`scripts/test-review.sh`): the workflow's upload
  step must carry `if: always() && steps.scrub.outcome == 'success'`.
- **Static checks**: `shellcheck` over `.eval/lib/` (the scrub included),
  `actionlint` over the workflow.
- **CI on the documented head**: run 51183336444 (`test`) and run
  51183336554 (`Name guard`), both green.

Delta format note: the capability delta follows the repo's established
`### Requirement` / `#### Scenario:` shape — the same shape the JSONC
delta used, which was synced verbatim into `openspec/specs/reviewer/`.
The review's remedy-precision point (FR id lines and MP-014 allocation
headers are absent) is a conscious choice for consistency with the main
spec, not an oversight.
