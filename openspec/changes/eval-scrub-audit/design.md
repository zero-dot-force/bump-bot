# Design: Make the eval key scrub fail on files it skipped

## Context

`.eval/lib/scrub-key.sh` checks that `$EVAL_OUT` holds only regular
files and directories, rewrites every copy of `$ENMAAS_KEY` with `***`,
then fails if any copy is left (`eval-scrub-key`,
`eval-scrub-followups`). The review of PR #215 found two ways a file
could leave both passes unchecked while the scrub succeeds (#217, #218).

## Goals / Non-Goals

### Goals

- Fail when either pass didn't read every regular file.
- Fail when a file changed type while the passes ran.

### Non-Goals

- Closing the window between the scrub and the upload step. The results
  come from an earlier, finished step, and nothing writes to them after.
- Locking or snapshotting `$EVAL_OUT`.

## Decisions

**Fail on any error output from a pass.** perl's `@ARGV` loop warns
`Can't open` and moves on, exiting 0; `-pi` likewise warns and skips a
file it can't replace. Each pass sends its stderr to a temp file, and
the scrub fails, printing it, when the file is non-empty or the pass
exited non-zero. That covers `find`'s own errors too, such as an
unreadable directory. Comparing a processed-file count against `find`'s
listing was the other option, but it needs perl to report each file and
still misses a file perl opened and couldn't rewrite. perl's and find's
messages name paths, never file contents, so printing them can't print
the key.

**Check for odd nodes again after the passes.** The same `find "$dir" !
-type f ! -type d` check runs before the scrub pass and after the verify
pass. A file that turned into a symlink, or anything else, while the
passes ran is caught, as long as it is still there when the scrub ends,
which is when the upload step reads it.

## Risks / Trade-offs

**A harmless warning now fails the scrub.** Any stderr from perl fails
the run, not only `Can't open`. The passes run one-line programs with no
warnings enabled, so a new message would be unexpected and worth seeing.
The failure is visible and keyless.

## Coverage strategy

`scripts/test-review.sh`, each failing with its fix undone:

- a result file holding the key with mode 000 stops the scrub, naming
  the pass and not printing the key (#217); skipped when run as root,
  which reads the file anyway;
- a perl wrapper on PATH that swaps a result file for a symlink to a
  clean file when the verify pass starts: the scrub stops, naming the
  path and not printing the key (#218).

`shellcheck` is clean.
