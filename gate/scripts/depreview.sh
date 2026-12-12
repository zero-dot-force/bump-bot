#!/usr/bin/env bash
# Fails if the PR adds a dependency with a known vulnerability, from the
# dependency graph's compare API: what actions/dependency-review-action
# calls, but for any repository the token can read. Fails too if the
# dependency graph can't answer, so a PR never merges unreviewed.
# Env: REPO, BASE_SHA, HEAD_SHA, GH_TOKEN.
set -euo pipefail
err=$(mktemp)
trap 'rm -f "$err"' EXIT
if ! raw=$(gh api "repos/$REPO/dependency-graph/compare/$BASE_SHA...$HEAD_SHA" --paginate 2>"$err"); then
  echo "::error::dependency review: the dependency graph didn't answer for $REPO (is it on?): $(tr '\n' ' ' <"$err")"
  exit 1
fi
if ! changes=$(jq -se 'add // [] | if type == "array" and all(.[]; type == "object") then . else error("not a list of changes") end' \
  <<<"$raw" 2>"$err"); then
  echo "::error::dependency review: the dependency graph's answer for $REPO didn't parse: $(tr '\n' ' ' <"$err")"
  exit 1
fi
bad=$(jq -r '.[] | select(.change_type == "added") | . as $c | .vulnerabilities[]? |
  "\($c.name)@\($c.version) (\($c.ecosystem)): \(.severity) \(.advisory_ghsa_id) \(.advisory_summary)"' <<<"$changes")
if [ -n "$bad" ]; then
  while IFS= read -r line; do echo "::error::dependency review: $line"; done <<<"$bad"
  exit 1
fi
echo "dependency review: $(jq '[.[] | select(.change_type == "added")] | length' <<<"$changes") added, no known vulnerabilities"
