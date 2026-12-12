#!/usr/bin/env bash
# Fails if the PR adds a dependency with a known vulnerability, from the
# dependency graph's compare API: what actions/dependency-review-action
# calls, but for any repository the token can read. Fails too if the
# dependency graph can't answer, so a PR never merges unreviewed. Like the
# action's defaults, only runtime scope counts (no scope is runtime), at
# any severity. An update is its old version removed and its new one added.
# Text from the API is logged with control characters, line breaks
# included, turned into spaces, so it can't start a workflow command.
# Env: REPO, BASE_SHA, HEAD_SHA, GH_TOKEN.
set -euo pipefail
err=$(mktemp)
trap 'rm -f "$err"' EXIT
if ! raw=$(gh api "repos/$REPO/dependency-graph/compare/$BASE_SHA...$HEAD_SHA" --paginate 2>"$err"); then
  echo "::error::dependency review: the dependency graph didn't answer for $REPO (is it on?): $(tr '\000-\037\177' ' ' <"$err")"
  exit 1
fi
if ! changes=$(jq -se 'add // [] | if type == "array" and all(.[]; type == "object") then . else error("not a list of changes") end' \
  <<<"$raw" 2>"$err"); then
  echo "::error::dependency review: the dependency graph's answer for $REPO didn't parse: $(tr '\000-\037\177' ' ' <"$err")"
  exit 1
fi
bad=$(jq -r 'def one: tostring | gsub("[[:cntrl:]]"; " ");
  .[] | select(.change_type == "added" and (.scope // "runtime") == "runtime") | . as $c | .vulnerabilities[]? |
  "\($c.name | one)@\($c.version | one) (\($c.ecosystem | one)): \(.severity | one) \(.advisory_ghsa_id | one) \(.advisory_summary | one)"' <<<"$changes")
if [ -n "$bad" ]; then
  while IFS= read -r line; do echo "::error::dependency review: $line"; done <<<"$bad"
  exit 1
fi
echo "dependency review: $(jq '[.[] | select(.change_type == "added")] | length' <<<"$changes") added, no known vulnerabilities"
