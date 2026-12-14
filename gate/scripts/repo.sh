#!/usr/bin/env bash
# Checks that the repo can auto-merge safely: auto-merge and the merge method
# are allowed, and the base branch requires at least one status check.
# Env: REPO, BASE, METHOD, GH_TOKEN.
set -euo pipefail
case $METHOD in
  rebase | squash | merge) ;;
  *) echo "::error::merge_method must be rebase, squash or merge, not '$METHOD'"; exit 1 ;;
esac
case $METHOD in # the field names don't follow one pattern
  rebase) field=allow_rebase_merge ;;
  squash) field=allow_squash_merge ;;
  merge) field=allow_merge_commit ;;
esac
# GitHub's text is logged as data (MG-FR-007), like facts.sh does.
oneline() { printf '%s' "$1" | tr '\000-\037\177' ' '; }
# read_api <what> <path> <jq>: prints the answer, or names what couldn't be
# read and why, so an unreadable setting isn't mistaken for an absent one.
read_api() {
  local out err
  err=$(mktemp)
  if out=$(gh api "$2" --jq "$3" 2>"$err"); then rm -f "$err"; printf '%s\n' "$out"; return; fi
  echo "::error::couldn't read $1 for $REPO: $(oneline "$(cat "$err")")" >&2
  rm -f "$err"
  return 1
}
missing=()
settings=$(read_api "the merge settings" "repos/$REPO" "[.allow_auto_merge, .$field] | @tsv")
read -r auto allowed <<<"$settings"
[ "$auto" = true ] || missing+=("auto-merge is off for $REPO")
[ "$allowed" = true ] || missing+=("$METHOD merges are off for $REPO")
# Required checks, from rulesets and from classic branch protection.
ruleset=$(read_api "$BASE's rulesets" "repos/$REPO/rules/branches/$BASE" \
  '[.[] | select(.type == "required_status_checks") | .parameters.required_status_checks[]] | length')
classic=$(read_api "$BASE's branch protection" "repos/$REPO/branches/$BASE" \
  '[.protection.required_status_checks.contexts // [] | .[]] | length')
if [ "$((ruleset + classic))" -eq 0 ]; then
  missing+=("$BASE requires no status checks, so auto-merge would merge before CI")
fi
if [ "${#missing[@]}" -gt 0 ]; then
  for m in "${missing[@]}"; do echo "::error::$m"; done
  exit 1
fi
echo "$BASE requires $((ruleset + classic)) check(s); $METHOD auto-merge is allowed"

