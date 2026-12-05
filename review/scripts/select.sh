#!/usr/bin/env bash
# Print the numbers of the open Dependabot PRs in $REPO that need a review:
# ones whose head commit has no review from $REVIEWER yet. With $PR set,
# consider only that PR.
#
# Env: REPO, REVIEWER, GH_TOKEN; optional PR.
set -euo pipefail
: "${REPO:?}" "${REVIEWER:?}"

if [ -n "${PR:-}" ]; then
  prs=$(gh api "repos/$REPO/pulls/$PR" | jq -c '[.]')
else
  prs=$(gh api "repos/$REPO/pulls?state=open&per_page=100" --paginate --jq '.[]' | jq -cs .)
fi

jq -c --arg repo "$REPO" '.[]
  | select(.user.login == "dependabot[bot]" and .state == "open" and .head.repo.full_name == $repo)
  | {number, head: .head.sha}' <<<"$prs" |
  while IFS= read -r p; do
    n=$(jq -r .number <<<"$p")
    head=$(jq -r .head <<<"$p")
    reviewed=$(gh api "repos/$REPO/pulls/$n/reviews?per_page=100" --paginate \
      --jq "[.[] | select(.user.login == \"$REVIEWER\" and .commit_id == \"$head\")] | length" | awk '{s += $1} END {print s + 0}')
    [ "$reviewed" -gt 0 ] || echo "$n"
  done
