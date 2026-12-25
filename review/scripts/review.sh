#!/usr/bin/env bash
# Review every Dependabot PR in $REPO that needs it: gather the evidence,
# run the reviewer, post the verdict. One PR failing doesn't stop the
# others; the script fails at the end if any did.
#
# Env: REPO, REVIEWER, MODE, GH_TOKEN, OPENCODE_CONFIG_CONTENT;
#      optional PR, MODEL, TIMEOUT.
set -euo pipefail
: "${REPO:?}" "${REVIEWER:?}" "${MODE:?}"
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

# Refuse an unknown mode before any model runs.
case "$MODE" in
  shadow | live) ;;
  *) echo "::error::mode '$MODE' isn't supported; use shadow or live" >&2; exit 1 ;;
esac

prs=$(bash "$here/select.sh")
if [ -z "$prs" ]; then
  echo "No Dependabot PRs in $REPO need a review."
  exit 0
fi

# A fresh work root: RUNNER_TEMP is private to the job; anywhere else, a
# new mktemp directory, never a fixed shared path.
if [ -n "${RUNNER_TEMP:-}" ]; then
  root=$RUNNER_TEMP/bump-bot-review
  rm -rf "$root"
  mkdir -p "$root"
else
  root=$(mktemp -d)
fi
# evidence.sh greps a checkout of the PR's base branch for the
# dependency's uses, so each base branch the PRs target is cloned, once
# (#15). The directory is named by a hash, so no branch name can collide
# or escape the work root.
clone_of() { # <base ref>: print the directory of a checkout of it
  local dir
  dir=$root/clone-$(printf '%s' "$1" | git hash-object --stdin)
  if [ ! -d "$dir" ]; then
    gh repo clone "$REPO" "$dir" -- --depth 1 --quiet --branch "$1" >&2 || {
      rm -rf "$dir"
      return 1
    }
  fi
  echo "$dir"
}

failed=0
for n in $prs; do
  echo "::group::$REPO#$n"
  work=$root/pr-$n
  mkdir -p "$work"
  rc=0
  # A failed read and a failed clone get their own messages, so the
  # annotation names the step that failed (#233).
  base=$(gh api "repos/$REPO/pulls/$n" --jq .base.ref) || base=""
  if [ -z "$base" ]; then
    echo "::error::$REPO#$n: couldn't read its base branch"
    failed=$((failed + 1))
    echo "::endgroup::"
    continue
  fi
  if ! clone=$(clone_of "$base"); then
    echo "::error::$REPO#$n: couldn't clone its base branch ($base)"
    failed=$((failed + 1))
    echo "::endgroup::"
    continue
  fi
  line=$(REPO=$REPO PR=$n WORK=$work CLONE=$clone bash "$here/evidence.sh") || rc=$?
  if [ "$rc" = 3 ]; then
    echo "skipped: $line"
  elif [ "$rc" != 0 ]; then
    echo "::error::$REPO#$n: gathering evidence failed"
    failed=$((failed + 1))
  elif ! WORK=$work bash "$here/verdict.sh"; then
    echo "::error::$REPO#$n: the reviewer gave no verdict"
    failed=$((failed + 1))
  else
    echo "verdict: $(jq -r .verdict "$work/verdict.json")"
    url=$(REPO=$REPO PR=$n WORK=$work bash "$here/post.sh") || { echo "::error::$REPO#$n: posting failed"; failed=$((failed + 1)); }
    [ -z "${url:-}" ] || echo "posted: $url"
    if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
      echo "- $REPO#$n: $(jq -r .verdict "$work/verdict.json")${url:+ ([review]($url))}" >>"$GITHUB_STEP_SUMMARY"
    fi
  fi
  echo "::endgroup::"
done

[ "$failed" = 0 ] || { echo "::error::$failed PR(s) failed"; exit 1; }
