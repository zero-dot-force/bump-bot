# Design: Close the gaps in the eval key scrub

## Context

`.eval/lib/scrub-key.sh` replaces every copy of `$ENMAAS_KEY` under
`$EVAL_OUT` with `***`, then fails if any copy is left; the `Upload
results` step runs only when the scrub succeeded (`eval-scrub-key`, PR
#172). That review filed six gaps (#183 to #188). This change closes them.

## Goals / Non-Goals

### Goals

- Make every path out of `$EVAL_OUT` (artifact and job summary) wait on a
  successful scrub.
- Make the scrub fail closed on inputs it can't check: an empty key, a
  missing perl, a node that isn't a regular file.
- Find the key however its bytes fall across lines.

### Non-Goals

- Scrubbing the live job log, which `::add-mask::` covers.
- Following symlinks: the results hold none today, so one is treated as
  unexpected rather than resolved.

## Decisions

**Summary after the scrub, from its outcome.** The summary step moves
below the scrub and reads `steps.scrub.outcome` through `env`. Only on
`success` does it copy `eval-summary.md`; otherwise it says the results
are withheld, instead of pointing at an artifact that wasn't uploaded.
It still runs under `if: always()`, so a failed run still says why.

**Export after the guard.** The guard proves the shell variable is
non-empty; `export ENMAAS_KEY` makes perl see the same value. Without it,
a caller that sources the script with an unexported key hands perl an
empty pattern, which inserts `***` at every position and fails the
verification on every line.

**Fail closed on odd nodes.** `find "$dir" ! -type f ! -type d` lists
anything the passes would skip. Any hit stops the scrub, naming the path,
never its content. Resolving symlinks instead would mean scrubbing files
outside `$EVAL_OUT`, and upload-artifact's symlink handling varies by
version.

**Slurp each file.** Both passes use `perl -0777`, so each file is one
record and a key holding a newline matches across lines. Result files are
small text logs and JSON, so reading each one whole costs little.

**Declare perl.** The README says the scrub and the tests need perl,
which macOS and GitHub's Ubuntu runners ship, and the script stops,
naming perl, when it isn't on PATH. Pinning perl in mise would build it
from source for a tool every runner already has.

## Risks / Trade-offs

**A symlink now withholds the results.** If a future driver writes a
symlink into `$EVAL_OUT`, the nightly uploads nothing until the scrub
learns to handle it. That's the intended failure: visible and keyless.

**perl isn't pinned.** Its version comes from the runner. The scrub uses
only `-0777`, `-pi`, `\Q..\E` and `index`, which have been stable for
decades.

## Coverage strategy

`scripts/test-review.sh`, each failing with its fix undone:

- a key holding a newline is scrubbed, and a line holding only its first
  half is left alone (#186);
- a key set but not exported, with the script sourced, is scrubbed as
  itself (#184);
- a symlink in the results stops the scrub, naming the path and not the
  key (#188);
- with no perl on PATH the scrub stops and names perl (#185);
- the `Upload results` step's `if`, read with yq, is the scrub gate; it
  fails when the gate moves to another step (#187);
- `Write job summary` comes after the scrub and reads its outcome (#183).

`shellcheck` and `actionlint` are clean.
