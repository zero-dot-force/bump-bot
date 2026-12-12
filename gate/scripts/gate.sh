#!/usr/bin/env bash
# The merge gate for one repository: for each selected PR, gathers facts,
# checks the repo and the dependency review when auto-merge should be on,
# and turns auto-merge on or off. A PR that fails doesn't stop the others;
# the run fails at the end if any did.
# Env: REPO, PR, REVIEWER, COOLDOWNS, BREAKER, METHOD, DEPENDENCY_REVIEW,
# SELF, ADOPT, GH_TOKEN.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
for v in REPO REVIEWER SELF METHOD; do
  [ -n "${!v:-}" ] || { echo "::error::$v is empty"; exit 1; }
done
# These may be empty (no cooldowns: nothing merges; an empty breaker is
# on), but not unset, or facts.sh dies on an unbound variable.
for v in COOLDOWNS BREAKER; do
  [ -n "${!v+set}" ] || { echo "::error::$v is not set"; exit 1; }
done
case ${DEPENDENCY_REVIEW:-true} in true | false) ;; *)
  echo "::error::dependency-review must be true or false, not '$DEPENDENCY_REVIEW'"; exit 1 ;;
esac

# gh and jq ship with GitHub runner images; yq does not, and this action
# installs it. facts.sh needs yq for every PR, and its `|| deps='[]'` fallback
# swallows a missing tool silently, so assert all three up front.
for tool in gh jq yq; do
  command -v "$tool" >/dev/null 2>&1 || { echo "::error::$tool is required by the gate but not on PATH"; exit 1; }
done

t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
get() { sed -n "s/^$1=//p" "$t/facts" | tail -1; }

gate_one() { # <pr>; non-zero if the PR's gate failed
  : >"$t/facts"
  OUT=$t/facts PR=$1 bash "$here/facts.sh" || return 1
  [ "$(get skip)" = false ] || return 0
  local repo_ok=skipped review_ok=success status=0
  if [ "$(get want)" = on ]; then
    if BASE=$(get base_ref) bash "$here/repo.sh"; then repo_ok=success; else repo_ok=failure status=1; fi
    if [ "${DEPENDENCY_REVIEW:-true}" = true ]; then
      if BASE_SHA=$(get base_sha) HEAD_SHA=$(get head_sha) bash "$here/depreview.sh"; then :; else review_ok=failure status=1; fi
    fi
  fi
  PR=$1 URL=$(get url) HEAD_SHA=$(get head_sha) AUTO_BY=$(get auto_by) WANT=$(get want) WHY=$(get why) \
    REPO_OK=$repo_ok REVIEW_OK=$review_ok bash "$here/apply.sh" || return 1
  return "$status"
}

prs=$(PR=${PR:-} bash "$here/select.sh")
echo "Dependabot PRs to gate in $REPO: ${prs//$'\n'/ }"
failed=()
for pr in $prs; do
  echo "::group::#$pr"
  gate_one "$pr" || failed+=("#$pr")
  echo "::endgroup::"
done
if [ "${#failed[@]}" -gt 0 ]; then
  echo "::error::the gate failed for ${failed[*]}"
  exit 1
fi
