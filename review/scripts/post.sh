#!/usr/bin/env bash
# Post $WORK/verdict.json on the PR as a review of its head commit.
#
# shadow: a COMMENT review. It doesn't approve or block anything, and the
# merge gate ignores it: the gate only counts the reviewer's APPROVED,
# CHANGES_REQUESTED and DISMISSED reviews. The verdict rides along as JSON
# so shadow results can be measured.
#
# live: APPROVED is posted as an APPROVE review, which the merge gate
# counts once the PR's cooldown has passed and its other checks hold.
# CHANGES_REQUESTED is posted as a REQUEST_CHANGES review, which keeps the
# PR from merging on its own. A maintainer overrides it by dismissing it.
#
# The marker ends the body: mode, head commit, and $WORK/producer from
# verdict.sh (#14), which only verdict.sh writes.
#
# Env: REPO, PR, WORK, MODE, GH_TOKEN.
set -euo pipefail
: "${REPO:?}" "${PR:?}" "${WORK:?}" "${MODE:?}"

v=$WORK/verdict.json
verdict=$(jq -r .verdict "$v")

case "$MODE/$verdict" in
  shadow/*)
    event=COMMENT
    lead="**bump-bot reviewer, shadow mode.** This review is being measured and doesn't count: it neither approves nor blocks this PR."
    ;;
  live/APPROVED)
    event=APPROVE
    lead="**bump-bot reviewer.** Approved. The merge gate turns on auto-merge once this PR's cooldown has passed and its other checks hold."
    ;;
  live/CHANGES_REQUESTED)
    event=REQUEST_CHANGES
    lead="**bump-bot reviewer.** Changes requested: this PR won't merge on its own. A maintainer who disagrees can dismiss this review; the reviewer won't review this commit again."
    ;;
  live/*)
    echo "::error::verdict '$verdict' can't be posted" >&2
    exit 1
    ;;
  *)
    echo "::error::mode '$MODE' isn't supported; use shadow or live" >&2
    exit 1
    ;;
esac

head_sha=$(cat "$WORK/head_sha")

# The producer is checked against the shape verdict.sh writes, here where
# it enters the marker, so nothing in it can close the marker however
# verdict.sh changes (#236). A mismatch posts nothing.
producer=""
if [ -f "$WORK/producer" ]; then
  p=$(head -n 1 "$WORK/producer")
  if ! [[ $p =~ ^prompt=(none|[0-9a-f]{12})(\ model=[A-Za-z0-9._/:-]+)?$ ]]; then
    echo "::error::\$WORK/producer isn't shaped as verdict.sh writes it; not posting" >&2
    exit 1
  fi
  producer=" $p"
fi

# The verdict's text comes from a model that read untrusted package
# content, so it can't be allowed to change the review's markup. Each
# field is escaped on its own terms, and no field may rely on another's
# escaping, since they share one line of markdown:
# - html: an HTML tag or comment start (<details>, </details>, <!--) is
#   escaped, so it can't hide the findings or fake the marker. Every field
#   gets it, file names too.
# - md: backslashes and backticks are escaped, so a backtick in one field
#   can't pair with the template's own and move another field out of its
#   code span.
# - fences: a summary line can't open a code fence (``` or ~~~) that would
#   swallow the findings. A lone carriage return ends a line in markdown
#   too, so CR and CRLF become LF first.
# - cell: a table cell also can't break the row.
# - code: a file name can't close its code span.
# The JSON in <details> is safe as is: tojson writes one line, and a fence
# closes only on a line of its own.
body=$(jq -r --arg head "$head_sha" --arg lead "$lead" --arg mode "$MODE" --arg producer "$producer" '
  def html: gsub("<(?<c>[A-Za-z/!?])"; "&lt;\(.c)");
  def md: gsub("\\\\"; "\\\\") | gsub("`"; "\\`");
  def fences: gsub("\r\n?"; "\n") | gsub("(?<a>(^|\n)[ \t]*)(?<f>[`~]{3})"; "\(.a)\\\(.f)");
  def cell: html | md | gsub("\\|"; "\\|") | gsub("[\r\n]+"; " ");
  def code: html | gsub("[`\r\n]"; "'"'"'") | gsub("\\|"; "\\|");
  "\($lead)\n\n"
  + "**Verdict:** \(.verdict)\n\n\(.summary | html | fences)\n"
  + (if (.findings | length) == 0 then "\nNo findings.\n"
     else "\n| Severity | Category | Finding |\n|---|---|---|\n"
       + ([.findings[] | "| \(.severity) | \(.category | cell) | \(.description | cell)\(if .file then " (`\(.file | code)\(if .line then ":\(.line)" else "" end)`)" else "" end) |"] | join("\n")) + "\n" end)
  + "\n<details><summary>Verdict JSON</summary>\n\n```json\n\(. | tojson)\n```\n</details>\n\n"
  + "<!-- bump-bot-reviewer mode=\($mode) head=\($head)\($producer) -->"' "$v")

jq -n --arg body "$body" --arg sha "$head_sha" --arg event "$event" '{event: $event, commit_id: $sha, body: $body}' |
  gh api -X POST "repos/$REPO/pulls/$PR/reviews" --input - --jq .html_url
