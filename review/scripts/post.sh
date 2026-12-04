#!/usr/bin/env bash
# Post $WORK/verdict.json on the PR as a review of its head commit.
#
# shadow (the only mode so far): a COMMENT review. It doesn't approve or
# block anything, and the merge gate ignores it: the gate only counts the
# reviewer's APPROVED, CHANGES_REQUESTED and DISMISSED reviews. The verdict
# rides along as JSON so shadow results can be measured later.
#
# Env: REPO, PR, WORK, MODE, GH_TOKEN.
set -euo pipefail
: "${REPO:?}" "${PR:?}" "${WORK:?}" "${MODE:?}"

[ "$MODE" = shadow ] || { echo "::error::mode '$MODE' isn't supported yet; only shadow is" >&2; exit 1; }

v=$WORK/verdict.json
head_sha=$(cat "$WORK/head_sha")
body=$(jq -r --arg head "$head_sha" '
  "**bump-bot reviewer, shadow mode.** This review is being measured and doesn'"'"'t count: it neither approves nor blocks this PR.\n\n"
  + "**Verdict:** \(.verdict)\n\n\(.summary)\n"
  + (if (.findings | length) == 0 then "\nNo findings.\n"
     else "\n| Severity | Category | Finding |\n|---|---|---|\n"
       + ([.findings[] | "| \(.severity) | \(.category) | \(.description | gsub("\\|"; "\\|") | gsub("\n"; " "))\(if .file then " (`\(.file)\(if .line then ":\(.line)" else "" end)`)" else "" end) |"] | join("\n")) + "\n" end)
  + "\n<details><summary>Verdict JSON</summary>\n\n```json\n\(. | tojson)\n```\n</details>\n\n"
  + "<!-- bump-bot-reviewer mode=shadow head=\($head) -->"' "$v")

jq -n --arg body "$body" --arg sha "$head_sha" '{event: "COMMENT", commit_id: $sha, body: $body}' |
  gh api -X POST "repos/$REPO/pulls/$PR/reviews" --input - --jq .html_url
