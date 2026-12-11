#!/usr/bin/env bash
# Prints the PR numbers to gate, one per line: PR if set, otherwise every
# open Dependabot PR in REPO. facts.sh skips a PR that isn't Dependabot's.
# Env: REPO, PR, GH_TOKEN.
set -euo pipefail
if [ -n "${PR:-}" ]; then
  [[ $PR =~ ^[0-9]+$ ]] || { echo "::error::pr must be a number, not '$PR'"; exit 1; }
  echo "$PR"
else
  gh api "repos/$REPO/pulls?state=open&per_page=100" --paginate \
    --jq '.[] | select(.user.login == "dependabot[bot]") | .number'
fi
