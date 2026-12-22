#!/usr/bin/env bash
# Print the numbers of the open Dependabot PRs in $REPO that need a review:
# ones whose head commit has no review from $REVIEWER yet that counts in
# $MODE. With $PR set, consider only that PR.
#
# shadow: any review of the head counts.
# live: only an approval, a change request, or one of those a person
# dismissed. A shadow COMMENT doesn't, so a PR reviewed in shadow mode
# gets a live review when the mode changes. A dismissed review does, so a
# person's override isn't undone by reviewing the same commit again.
#
# Env: REPO, REVIEWER, GH_TOKEN; optional PR, MODE (default shadow).
set -euo pipefail
: "${REPO:?}" "${REVIEWER:?}"

case "${MODE:-shadow}" in
  shadow) counts='true' ;;
  # The merge gate's condition 4 (gate/scripts/facts.sh) reads the
  # reviewer's latest review among these same states; keep them identical
  # (scripts/test-review.sh checks).
  live) counts='(.state | IN("APPROVED", "CHANGES_REQUESTED", "DISMISSED"))' ;;
  *) echo "::error::mode '$MODE' isn't supported; use shadow or live" >&2; exit 1 ;;
esac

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
      --jq "[.[] | select(.user.login == \"$REVIEWER\" and .commit_id == \"$head\" and $counts)] | length" | awk '{s += $1} END {print s + 0}')
    [ "$reviewed" -gt 0 ] || echo "$n"
  done
