# Design: The reviewer refuses incomplete evidence and keeps its text out of the markup

## Context

The reviewer's evidence is built by `review/scripts/evidence.sh` and read
by a model. The model's verdict is checked by `verdict.sh` and posted by
`post.sh`. PR #149 added a path that skips the model when the evidence is
known to be incomplete, and escaped the verdict's text before posting it.
Its review, and #157's, found gaps that this change closes.

## Decisions

### Refuse, don't show part of a package

`pkg_diff` lists a package's files one path per line. A file name holding
a newline or another control character would be misread, and that file
would never be diffed, so a package could hide code from the reviewer.
Showing what can be listed would look complete while it isn't. The
package is refused instead: `evidence.sh` writes a line to
`$WORK/blockers` naming the package and its new version, and shows no
diff for it.

### A refusal skips the model and `check()`

When `$WORK/blockers` isn't empty, `verdict.sh` writes the verdict itself
from a fixed jq template: CHANGES_REQUESTED, one HIGH
`insufficient-evidence` finding per blocker. It doesn't run the model or
`check()`.

`reviewer-live` records schema-checked verdicts as an invariant. This
path is outside it, but it can't produce anything `check()` would reject
in a way that matters: its verdict can only be CHANGES_REQUESTED, its
severities only HIGH, and its text is a fixed sentence plus a package
name from Dependabot's own metadata. It can never approve.

Only control characters in file names are blockers today. A missing
download is still disclosed to the model rather than blocked (#154).

### Escape each field on its own terms

The summary, categories, descriptions and file names come from a model
that read untrusted package content. They share one review body, and the
categories, descriptions and file names share one line of a table, so no
field may rely on another's escaping:

- every field is HTML-escaped, so none can hide the findings or fake the
  reviewer's marker;
- table cells escape backslashes and backticks, so one field can't move
  another out of its code span, and a `\|` can't break the row;
- a file name has its backticks replaced and sits in its own code span;
- a summary line can't open a code fence. CR and CRLF become LF first,
  since a lone CR ends a line in markdown too (#159).

The JSON in `<details>` needs nothing: `tojson` writes one line, and a
fence closes only on a line of its own. The merge gate reads only the
review's state, never its body, so none of this affects merging.

## Spec reconciliation and archive order

`reviewer-shadow`'s evidence requirement says the reviewer MUST build the
package diff. A refused package has none. This change amends that
requirement in `reviewer-shadow`'s own delta, while it's still
unarchived, so that it names the refusal as the exception (#161).

Archive `reviewer-shadow` before this change. The refusal requirement
then lands next to an evidence requirement that already allows for it.
